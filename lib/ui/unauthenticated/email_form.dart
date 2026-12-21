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

import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/utils/app_environment.dart';
import 'package:ccteam/utils/enums.dart';
import 'package:ccteam/utils/string_utils.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:ccteam/widgets/loading_button_text.dart';
import 'package:ccteam/widgets/unauthenticated_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:provider/provider.dart';

class EmailForm extends StatefulWidget {
  @override
  _EmailFormState createState() => _EmailFormState();
}

class _EmailFormState extends State<EmailForm> {
  final Logger _log = new Logger('EmailForm');

  final GlobalKey<FormState> _emailFormKey = new GlobalKey<FormState>();

  String? _email;

  /// Method that check the account associated to the e-mail address specified in the related form.
  /// It updates the login step status according to the result.
  _doCheckAccount(BuildContext context) async {
    final FormState _form = _emailFormKey.currentState!;

    // validate the form
    if (_form.validate()) {
      // this invokes each onSaved event
      _form.save();

      // check account, this will update login status and change page
      Provider.of<LoginProvider>(context, listen: false).checkAccountEmail(_email!);
    }
  }

  Widget build(BuildContext context) {
    final LoginProvider _loginProvider = Provider.of<LoginProvider>(context, listen: false);

    _log.info("Building EmailForm...");

    final _emailField = TextFormField(
      key: Key('loginEmailField'),
      keyboardType: TextInputType.emailAddress,
      keyboardAppearance: Brightness.dark,
      autofocus: false,
      // add extra padding to ensure the field is not hidden by the keyboard when it appears, especially on smaller screens
      scrollPadding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 2 * 80),
      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(),
        focusedBorder: OutlineInputBorder(),
        errorBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.red[700]!)),
        focusedErrorBorder: OutlineInputBorder(),
        disabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black26)),
        prefixIcon: Icon(Icons.mail, color: Colors.black87),
        hintText: AppString.loginEmailHint,
        hintStyle: TextStyle(color: Colors.black54),
        contentPadding: EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 12.0),
      ),
      maxLines: 1,
      inputFormatters: [LengthLimitingTextInputFormatter(128)],
      validator: (val) {
        if (val == null || val.isEmpty) {
          return AppString.memberEmailMandatory;
        } else if (!StringUtils.isValidEmail(val)) {
          return AppString.memberEmailNotValid;
        }
        return null;
      },
      onSaved: (val) => _email = val!,
      initialValue: _email,
    );

    final _emailContinueButton = ElevatedButton(
      key: Key('emailContinueButton'),
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        padding: EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 12.0),
        backgroundColor: Colors.blue[700],
      ),
      onPressed: () {
        _doCheckAccount(context);
      },
      child: LoadingButtonText(
        loaderCondition: _loginProvider.loginStatus == LoginStatus.Loading,
        text: Text(AppString.continue1, style: TextStyle(color: Colors.white)),
      ),
    );

    final _createAccountButton = TextButton(
      key: Key('createAccountButton'),
      onPressed: () {
        _loginProvider.goToRegister();
      },
      child: Text(AppString.createAccount, style: TextStyle(color: Colors.blue[900])),
    );

    // "ou" separator, keeps the demo apart from the login of the members
    final _orSeparator = Row(
      children: <Widget>[
        const Expanded(child: Divider(color: Colors.black26)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(AppString.or, style: TextStyle(color: Colors.black54)),
        ),
        const Expanded(child: Divider(color: Colors.black26)),
      ],
    );

    // public read-only demo, straight in without e-mail nor passcode (only when this build knows a demo instance), in
    // red but not filled, so that "Continuer" stays the main action
    final _tryDemoButton = OutlinedButton.icon(
      key: Key('tryDemoButton'),
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: BorderSide(color: Colors.black26),
        padding: EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 12.0),
        backgroundColor: Colors.black12,
      ),
      onPressed: () {
        FocusScope.of(context).unfocus();
        _loginProvider.loginDemo();
      },
      label: Text(AppString.tryDemo, style: TextStyle(color: Colors.white)),
    );

    return Form(
      autovalidateMode: AutovalidateMode.disabled,
      key: _emailFormKey,
      child: UnauthenticatedLayout(
        title: AppString.identification,
        description: Text(
          AppString.infoLoginEmail,
          style: TextStyle(fontSize: 15.0, fontStyle: FontStyle.italic, color: Colors.black87),
          textAlign: TextAlign.center,
        ),
        body: _emailField,
        actions: <Widget>[
          _emailContinueButton,
          _createAccountButton,
          if (AppEnvironment.isDemoAvailable) ...<Widget>[_orSeparator, const SizedBox(height: 8.0), _tryDemoButton],
        ],
      ),
    );
  }
}
