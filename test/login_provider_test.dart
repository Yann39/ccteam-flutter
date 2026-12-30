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

import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/providers/message_provider.dart';
import 'package:ccteam/utils/enums.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // requests received by the fake backend (path and body), and the status it answers for each endpoint
  late List<String> calls;
  late Map<String, dynamic> lastBody;
  late Map<String, int> statuses;
  late MessageProvider messages;
  late LoginProvider provider;

  Future<void> withBackend(Future<void> Function() body) {
    return http.runWithClient(
      body,
      () => MockClient((request) async {
        final String endpoint = request.url.path.split('/').last;
        calls.add(endpoint);
        lastBody = json.decode(request.body);
        return http.Response('', statuses[endpoint]!);
      }),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'otp_timer': 1});
    calls = [];
    statuses = {};
    messages = MessageProvider();
    provider = LoginProvider()..updateMessageProvider(messages);
    // let the session check started by the constructor finish
    await pumpEventQueue();
    provider.email = 'jane@example.com';
  });

  tearDown(() => provider.dispose());

  test('the code confirming the e-mail is sent again with the passcode', () async {
    statuses = {'confirmEmail': 202, 'completeRegistration': 200};
    provider.otp = '000042';

    await withBackend(() async {
      await provider.submitOtp();
      expect(provider.loginStatus, LoginStatus.CreatePasscodeStep);
      await provider.completeRegistration('123456');
    });

    expect(lastBody, {'email': 'jane@example.com', 'password': '123456', 'otp': '000042'});
    expect(provider.loginStatus, LoginStatus.PasscodeStep);
    expect(provider.otp, isNull);
  });

  test('a new code is sent when resuming a registration without passcode', () async {
    statuses = {'checkAccount': 403, 'resendOtp': 200};

    await withBackend(() => provider.checkAccountEmail('jane@example.com'));

    expect(calls, ['checkAccount', 'resendOtp']);
    expect(provider.loginStatus, LoginStatus.OtpStep);
    // the countdown of the previous code is forgotten
    expect((await SharedPreferences.getInstance()).containsKey('otp_timer'), isFalse);
  });

  final Map<int, String> refusals = {
    401: AppString.confirmEmailWrongOtp,
    406: AppString.completeRegistrationOtpExpired,
    429: AppString.confirmEmailTooManyAttempts,
  };
  refusals.forEach((status, message) {
    test('back to the code screen when the passcode is refused with $status', () async {
      statuses = {'completeRegistration': status};
      provider.otp = '000042';

      await withBackend(() => provider.completeRegistration('123456'));

      expect(provider.loginStatus, LoginStatus.OtpStep);
      expect(messages.message, message);
    });
  });

  test('login when the registration was already completed', () async {
    statuses = {'completeRegistration': 409};
    provider.otp = '000042';

    await withBackend(() => provider.completeRegistration('123456'));

    expect(provider.loginStatus, LoginStatus.PasscodeStep);
    expect(messages.message, AppString.completeRegistrationAlreadyDone);
  });

  test('blocked code when confirming the e-mail', () async {
    statuses = {'confirmEmail': 429};
    provider.otp = '000042';

    await withBackend(() => provider.submitOtp());

    expect(provider.loginStatus, LoginStatus.OtpStep);
    expect(messages.message, AppString.confirmEmailTooManyAttempts);
  });
}
