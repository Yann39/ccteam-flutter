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
import 'package:ccteam/providers/message_provider.dart';
import 'package:ccteam/providers/timer_provider.dart';
import 'package:ccteam/ui/unauthenticated/otp_form.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Login provider keeping the submitted code instead of calling the backend.
class _FakeLoginProvider extends LoginProvider {
  String? submittedOtp;

  @override
  Future<void> submitOtp() async => submittedOtp = otp;
}

void main() {
  testWidgets('the 6 digits of the code fit on a narrow screen and are submitted', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    // the font of the tests is much wider than a real one
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // expired countdown, so that no timer is started
    SharedPreferences.setMockInitialValues({'otp_timer': 1});
    final MessageProvider messages = MessageProvider();
    final _FakeLoginProvider login = _FakeLoginProvider()..updateMessageProvider(messages);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MessageProvider>.value(value: messages),
          ChangeNotifierProvider<LoginProvider>.value(value: login),
          ChangeNotifierProvider(create: (_) => TimerProvider()),
        ],
        child: MaterialApp(home: Scaffold(body: OtpForm())),
      ),
    );
    await tester.pumpAndSettle();

    final Finder boxes = find.byType(TextFormField);
    expect(boxes, findsNWidgets(6));
    for (int i = 0; i < 6; i++) {
      await tester.enterText(boxes.at(i), '${(i + 7) % 10}');
      await tester.pump();
    }
    await tester.ensureVisible(find.text(AppString.verify));
    await tester.tap(find.text(AppString.verify));
    await tester.pump();

    // a layout overflow would also make this test fail
    expect(login.submittedOtp, '789012');
  });
}
