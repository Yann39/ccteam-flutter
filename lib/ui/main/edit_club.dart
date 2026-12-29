/*
 * Copyright (c) 2024 by Yann39.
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

import 'package:ccteam/models/club.dart';
import 'package:ccteam/providers/club_provider.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:ccteam/widgets/form_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Form to edit the club, for the administrators: its founding year, its website and its description, all optional.
class EditClub extends StatefulWidget {
  const EditClub({Key? key}) : super(key: key);

  @override
  State<EditClub> createState() => _EditClubState();
}

class _EditClubState extends State<EditClub> {
  /// Maximum length of the description, the size of the backend column.
  static const int _maxDescriptionLength = 5000;

  /// Earliest founding year accepted, as on the backend.
  static const int _minFoundedYear = 1900;

  /// Maximum length of the website address, the size of the backend column.
  static const int _maxWebsiteLength = 2048;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String? _description;
  int? _foundedYear;
  String? _website;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final Club? club = Provider.of<ClubProvider>(context, listen: false).club;
    _description = club?.description;
    _foundedYear = club?.foundedYear;
    _website = club?.website;
  }

  Widget _buildFoundedYearField() {
    final int currentYear = DateTime.now().year;
    return TextFormField(
      initialValue: _foundedYear?.toString(),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
      decoration: const InputDecoration(
        icon: Icon(Icons.calendar_today),
        labelText: AppString.clubFoundedYear,
        hintText: AppString.clubFoundedYearHint,
      ),
      onSaved: (value) => _foundedYear = value == null || value.trim().isEmpty ? null : int.parse(value.trim()),
      validator: (value) {
        if (value == null || value.trim().isEmpty) return null;
        final int? year = int.tryParse(value.trim());
        return year == null || year < _minFoundedYear || year > currentYear
            ? AppString.format(AppString.clubFoundedYearInvalid, [_minFoundedYear, currentYear])
            : null;
      },
    );
  }

  /// The address typed, trimmed, with `https://` in front when it has no scheme (`www.club.ch`), `null` when empty.
  static String? _normalizeWebsite(String? value) {
    final String url = value?.trim() ?? '';
    if (url.isEmpty) return null;
    return url.contains('://') ? url : 'https://$url';
  }

  /// Whether [url] is an http or https address with a host, as the backend requires.
  static bool _isWebsite(String url) {
    if (url.length > _maxWebsiteLength || url.contains(RegExp(r'\s'))) return false;
    final Uri? uri = Uri.tryParse(url);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
  }

  Widget _buildWebsiteField() {
    return TextFormField(
      initialValue: _website,
      keyboardType: TextInputType.url,
      autocorrect: false,
      inputFormatters: [LengthLimitingTextInputFormatter(_maxWebsiteLength)],
      decoration: const InputDecoration(
        icon: Icon(Icons.public),
        labelText: AppString.clubWebsite,
        hintText: AppString.clubWebsiteHint,
      ),
      onSaved: (value) => _website = _normalizeWebsite(value),
      validator: (value) {
        final String? url = _normalizeWebsite(value);
        return url == null || _isWebsite(url) ? null : AppString.clubWebsiteInvalid;
      },
    );
  }

  /// The description, in Markdown.
  Widget _buildDescriptionField() {
    return TextFormField(
      initialValue: _description,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      minLines: 6,
      maxLines: 20,
      maxLength: _maxDescriptionLength,
      decoration: const InputDecoration(
        icon: Icon(Icons.history_edu),
        labelText: AppString.clubDescription,
        hintText: AppString.clubDescriptionHint,
        helperText: AppString.clubDescriptionHelper,
        helperMaxLines: 3,
        alignLabelWithHint: true,
      ),
      onSaved: (value) => _description = value == null || value.trim().isEmpty ? null : value.trim(),
    );
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    _saving = true;
    final bool ok = await Provider.of<ClubProvider>(
      context,
      listen: false,
    ).saveClub(_description, _foundedYear, _website);
    _saving = false;
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FormScaffold(
      title: AppString.clubEdit,
      formKey: _formKey,
      onSave: _submit,
      fields: <Widget>[_buildFoundedYearField(), _buildWebsiteField(), _buildDescriptionField()],
    );
  }
}
