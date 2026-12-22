/*
 * Copyright (c) 2019 by Yann39.
 *
 * This file is part of CCTeam application.
 *
 * CCTeam is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * CCTeam is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with CCTeam. If not, see <http://www.gnu.org/licenses/>.
 */

import 'dart:convert';
import 'dart:io';

import 'package:ccteam/models/member.dart';
import 'package:ccteam/providers/avatar_provider.dart';
import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/providers/member_creation_provider.dart';
import 'package:ccteam/providers/member_detail_provider.dart';
import 'package:ccteam/providers/member_list_provider.dart';
import 'package:ccteam/providers/message_provider.dart';
import 'package:ccteam/utils/constants.dart';
import 'package:ccteam/utils/custom_icons.dart';
import 'package:ccteam/utils/enums.dart';
import 'package:ccteam/utils/string_utils.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:ccteam/widgets/avatar_image.dart';
import 'package:ccteam/widgets/form_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Input formatter class for E.164 phone number
class NumberTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final int _newTextLength = newValue.text.length;
    int _selectionIndex = newValue.selection.end;
    int _usedSubstringIndex = 0;
    final StringBuffer _newText = new StringBuffer();
    // add a "+" in front of the text
    if (_newTextLength >= 1) {
      _newText.write('+');
      if (newValue.selection.end >= 1) _selectionIndex++;
    }
    // add a space after the 3rd character
    if (_newTextLength >= 3) {
      _newText.write(newValue.text.substring(0, _usedSubstringIndex = 2) + ' ');
      if (newValue.selection.end >= 2) _selectionIndex += 1;
    }
    // then write following characters
    if (_newTextLength >= _usedSubstringIndex) _newText.write(newValue.text.substring(_usedSubstringIndex));
    return TextEditingValue(
      text: _newText.toString(),
      selection: TextSelection.collapsed(offset: _selectionIndex),
    );
  }
}

class AddEditMember extends StatefulWidget {
  const AddEditMember({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _AddEditMemberState();
  }
}

class _AddEditMemberState extends State<AddEditMember> {
  final GlobalKey<FormState> _formKey = new GlobalKey<FormState>();

  BoardRole? _initialBoardRole;
  BoardRole? _selectedBoardRole;

  // set while the form is being sent, so a double tap on Save doesn't send it twice
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final MemberCreationProvider provider = Provider.of<MemberCreationProvider>(context, listen: false);
    _initialBoardRole = provider.currentMember.boardRole;
    _selectedBoardRole = _initialBoardRole;
  }

  /// Save button handler: ignore the tap while the form is already being sent.
  Future<void> _onSave(MemberCreationProvider memberCreationProvider) async {
    if (_saving) return;
    _saving = true;
    try {
      await submitForm(memberCreationProvider);
    } finally {
      _saving = false;
    }
  }

  /// Validate the form then submit data to backend.
  Future<void> submitForm(MemberCreationProvider memberCreationProvider) async {
    final FormState form = _formKey.currentState!;

    if (!form.validate()) {
      Provider.of<MessageProvider>(context, listen: false).setMessage(AppString.formNotValid, MessageType.ERROR);
      return;
    }

    // this invokes each onSaved event
    form.save();

    final MemberListProvider _memberListProvider = Provider.of<MemberListProvider>(context, listen: false);
    final MemberDetailProvider _memberDetailProvider = Provider.of<MemberDetailProvider>(context, listen: false);
    final LoginProvider _loginProvider = Provider.of<LoginProvider>(context, listen: false);

    final bool boardRoleChanged = _selectedBoardRole != _initialBoardRole;

    // submit data to backend, if id is set this is an update, else a creation.
    // On failure stay on the form, the error is already displayed.
    if (memberCreationProvider.currentMember.id != null) {
      if (!await memberCreationProvider.updateMember()) return;
      // board role is persisted via a dedicated mutation, only call it if the value actually changed
      if (boardRoleChanged) {
        await memberCreationProvider.setBoardRole(_selectedBoardRole);
      }
      // drop any cached avatar bytes BEFORE notifying listeners.
      final int? editedId = memberCreationProvider.currentMember.id;
      if (editedId != null) {
        await AvatarImage.evictCache(editedId);
      }
      _memberListProvider.updateMemberInList(memberCreationProvider.currentMember);
      _memberDetailProvider.setCurrentMember(memberCreationProvider.currentMember);
      // keep LoginProvider in sync when the user edits their own profile so the drawer header (and anything else bound to loggedMember) reflects the new avatar / fields immediately
      _loginProvider.updateLoggedMember(memberCreationProvider.currentMember);
    } else {
      if (!await memberCreationProvider.createMember()) return;
      // when creating a new member, optionally apply the chosen board role right after creation
      if (_selectedBoardRole != null) {
        await memberCreationProvider.setBoardRole(_selectedBoardRole);
      }
      _memberListProvider.addMemberInList(memberCreationProvider.currentMember);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  /// Opens the avatar edit page.
  void _openAvatarEditor(MemberCreationProvider mcp, AvatarProvider ap) {
    if (mcp.currentMember.avatar != null) {
      ap.setPickedImage(File.fromRawPath(base64Decode(mcp.currentMember.avatar!)));
      ap.setCroppedImage(base64Decode(mcp.currentMember.avatar!));
    }
    Navigator.of(context).pushNamed('/editAvatar');
  }

  @override
  Widget build(BuildContext context) {
    final MemberCreationProvider _memberCreationProvider = Provider.of<MemberCreationProvider>(context, listen: true);
    final AvatarProvider _avatarProvider = Provider.of<AvatarProvider>(context, listen: false);
    final LoginProvider _loginProvider = Provider.of<LoginProvider>(context, listen: false);

    // preview priority order: 1. pending upload, 2. server avatar, 3. placeholder pilot glyph
    final Member _currentMember = _memberCreationProvider.currentMember;
    final bool _hasPending = _currentMember.avatar != null;
    final Widget _avatarPreview;
    if (_hasPending) {
      _avatarPreview = CircleAvatar(
        radius: 60,
        backgroundImage: MemoryImage(base64Decode(_currentMember.avatar!)),
      );
    } else if (_currentMember.hasAvatar == true && _currentMember.id != null) {
      _avatarPreview = AvatarImage(
        memberId: _currentMember.id,
        hasAvatar: true,
        radius: 60.0,
      );
    } else {
      _avatarPreview = CircleAvatar(
        radius: 60,
        backgroundColor: Colors.blue[200],
        child: ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: const FractionalOffset(0.0, 0.0),
            end: const FractionalOffset(0.0, 1.0),
            stops: const [0.0, 1.0],
            colors: [Colors.red[700]!, Colors.blue[700]!],
          ).createShader(bounds),
          child: const Icon(CustomIcons.pilot, size: 75, color: Colors.white),
        ),
      );
    }

    final _editableAvatar = Stack(
      children: <Widget>[
        InkWell(
          onTap: () => _openAvatarEditor(_memberCreationProvider, _avatarProvider),
          child: _avatarPreview,
        ),
        Positioned(
          height: 30,
          width: 30,
          top: 75,
          left: 75,
          child: FloatingActionButton(
            backgroundColor: Colors.red[700],
            child: const Icon(Icons.edit, size: 12, color: Colors.white),
            onPressed: () => _openAvatarEditor(_memberCreationProvider, _avatarProvider),
          ),
        ),
      ],
    );

    final _avatarHeader = Stack(
      alignment: Alignment.topCenter,
      children: <Widget>[
        Column(
          children: <Widget>[
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: Colors.red[700],
                boxShadow: const [BoxShadow(color: Colors.black26, spreadRadius: 0.5, blurRadius: 2)],
              ),
            ),
            Container(height: 60, color: Colors.transparent),
          ],
        ),
        Container(
          height: 120,
          width: 120,
          decoration: ShapeDecoration(shape: const CircleBorder(), color: Colors.blue[100]),
          child: Padding(padding: const EdgeInsets.all(6.0), child: _editableAvatar),
        ),
      ],
    );

    final _firstNameField = TextFormField(
      decoration: const InputDecoration(
        icon: Icon(Icons.person),
        hintText: AppString.memberFirstNameHint,
        labelText: AppString.memberFirstName,
      ),
      maxLines: 1,
      inputFormatters: [LengthLimitingTextInputFormatter(64)],
      validator: (val) => (val == null || val.isEmpty) ? AppString.memberFirstNameMandatory : null,
      onSaved: (val) => _memberCreationProvider.currentMember.firstName = val,
      initialValue: _memberCreationProvider.currentMember.firstName,
    );

    final _lastNameField = TextFormField(
      decoration: const InputDecoration(
        icon: Icon(Icons.person),
        hintText: AppString.memberLastNameHint,
        labelText: AppString.memberLastName,
      ),
      maxLines: 1,
      inputFormatters: [LengthLimitingTextInputFormatter(64)],
      validator: (val) => (val == null || val.isEmpty) ? AppString.memberLastNameMandatory : null,
      onSaved: (val) => _memberCreationProvider.currentMember.lastName = val,
      initialValue: _memberCreationProvider.currentMember.lastName,
    );

    final _emailField = TextFormField(
      decoration: const InputDecoration(
        icon: Icon(Icons.mail),
        hintText: AppString.memberEmailHint,
        labelText: AppString.memberEmail,
      ),
      keyboardType: TextInputType.emailAddress,
      maxLines: 1,
      inputFormatters: [LengthLimitingTextInputFormatter(128)],
      validator: (val) {
        if (val == null || val.isEmpty) return AppString.memberEmailMandatory;
        if (!StringUtils.isValidEmail(val)) return AppString.memberEmailNotValid;
        return null;
      },
      onSaved: (val) => _memberCreationProvider.currentMember.email = val,
      initialValue: _memberCreationProvider.currentMember.email,
    );

    final _phoneField = TextFormField(
      decoration: const InputDecoration(
        icon: Icon(Icons.phone),
        hintText: AppString.memberPhoneHint,
        labelText: AppString.memberPhone,
      ),
      keyboardType: TextInputType.phone,
      maxLines: 1,
      inputFormatters: <TextInputFormatter>[
        LengthLimitingTextInputFormatter(13),
        FilteringTextInputFormatter.digitsOnly,
        NumberTextInputFormatter(),
      ],
      validator: (val) {
        // phone is optional, only validate the format
        if (val == null || val.isEmpty) return null;
        if (!StringUtils.isValidPhoneNumber(val)) {
          return AppString.memberPhoneNotValid;
        }
        return null;
      },
      // persist an explicit null when the field is left empty
      onSaved: (val) => _memberCreationProvider.currentMember.phone = (val != null && val.isNotEmpty) ? val : null,
      initialValue: _memberCreationProvider.currentMember.phone,
    );

    final _riderNumberField = TextFormField(
      decoration: const InputDecoration(
        icon: Icon(Icons.tag),
        hintText: AppString.memberRiderNumberHint,
        labelText: AppString.memberRiderNumber,
      ),
      keyboardType: TextInputType.number,
      maxLines: 1,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      onSaved: (val) =>
          _memberCreationProvider.currentMember.riderNumber = (val != null && val.isNotEmpty) ? int.parse(val) : null,
      initialValue: _memberCreationProvider.currentMember.riderNumber?.toString(),
    );

    // the demo role is not given from the app, it is only shown on the demo account itself
    final List<MemberRole> _roles = MemberRole.values
        .where((MemberRole role) => role != MemberRole.ROLE_DEMO || role == _memberCreationProvider.currentMember.role)
        .toList();

    final _roleField = DropdownButtonFormField<MemberRole>(
      decoration: const InputDecoration(icon: Icon(Icons.enhanced_encryption), labelText: AppString.memberRole),
      initialValue: _memberCreationProvider.currentMember.role,
      items: _roles.map((MemberRole role) {
        String label = "";
        switch (role) {
          case MemberRole.ROLE_USER:
            label = AppString.memberRoleUser;
            break;
          case MemberRole.ROLE_GUEST:
            label = AppString.memberRoleGuest;
            break;
          case MemberRole.ROLE_MEMBER:
            label = AppString.memberRoleMember;
            break;
          case MemberRole.ROLE_ADMIN:
            label = AppString.memberRoleAdmin;
            break;
          case MemberRole.ROLE_DEMO:
            // the demo account acts as an admin, shown as such on the screenshots of the documentation
            label = SCREENSHOTS ? AppString.memberRoleAdmin : AppString.memberRoleDemo;
            break;
        }
        return DropdownMenuItem<MemberRole>(
          value: role,
          child: Text(
            label,
            style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.normal),
          ),
        );
      }).toList(),
      onChanged: (MemberRole? newValue) => setState(() => _memberCreationProvider.currentMember.role = newValue),
    );

    final String _languageCode = Localizations.localeOf(context).languageCode;
    final _boardRoleField = DropdownButtonFormField<BoardRole?>(
      decoration: const InputDecoration(icon: Icon(Icons.workspace_premium), labelText: "Rôle au bureau"),
      initialValue: _selectedBoardRole,
      items: <DropdownMenuItem<BoardRole?>>[
        const DropdownMenuItem<BoardRole?>(
          value: null,
          child: Text(
            "— Aucun —",
            style: TextStyle(color: Colors.black54, fontStyle: FontStyle.italic),
          ),
        ),
        ...BoardRole.values.map(
          (BoardRole role) => DropdownMenuItem<BoardRole?>(
            value: role,
            child: Text(role.localizedLabel(_languageCode), style: const TextStyle(color: Colors.black87)),
          ),
        ),
      ],
      onChanged: (BoardRole? newValue) => setState(() => _selectedBoardRole = newValue),
    );

    final bool isAdmin = _loginProvider.isAdmin;

    return FormScaffold(
      title: AppString.profileEdit,
      formKey: _formKey,
      onSave: () => _onSave(_memberCreationProvider),
      header: _avatarHeader,
      fields: <Widget>[
        _firstNameField,
        _lastNameField,
        _emailField,
        _phoneField,
        _riderNumberField,
        if (isAdmin) _roleField,
        if (isAdmin) _boardRoleField,
      ],
    );
  }
}
