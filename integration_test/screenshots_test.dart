/*
 * Copyright (c) 2026 by Yann39.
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

// Screenshots of the documentation and of the website, taken on the demo. Run it with tool/screenshots.ps1 (see the
// README), not with flutter test: the app is used as a user would, and on each screen to keep, the test asks the
// driver (test_driver/screenshots.dart), which runs on the computer, to take a screenshot of the whole screen with adb
// (status and navigation bars included), then waits until it is taken before going on.
//
// The passcode screen is shown with an e-mail without session: the run ends the session of the app on the device.

import 'dart:async';
import 'dart:developer' as developer;

import 'package:ccteam/main.dart' as app;
import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/utils/app_environment.dart';
import 'package:ccteam/utils/custom_icons.dart';
import 'package:ccteam/utils/navigator_key.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:ccteam/widgets/stats_charts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Screenshot the driver is asked for, and completed once it is taken.
String? _pendingScreenshot;
Completer<void>? _screenshotTaken;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // called by the driver once it took a screenshot
  developer.registerExtension('ext.ccteam.screenshotTaken', (String method, Map<String, String> parameters) async {
    if (parameters['name'] == _pendingScreenshot && !(_screenshotTaken?.isCompleted ?? true)) {
      _screenshotTaken!.complete();
    }
    return developer.ServiceExtensionResponse.result('{}');
  });

  testWidgets('screenshots', (WidgetTester tester) async {
    // a tap that misses its widget fails the test, rather than taking the screenshot of another screen
    WidgetController.hitTestWarningShouldBeFatal = true;

    // an e-mail without session: the app opens on the passcode screen
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt');
    await prefs.remove('demo');
    await prefs.setString('email', 'demo@example.com');

    app.main();

    // passcode, 4 digits of 6 typed (6 would submit it)
    await _waitFor(tester, find.text(AppString.enterPasscode));
    for (final String digit in <String>['2', '7', '0', '4']) {
      await tester.tap(find.text(digit));
      await tester.pump(const Duration(milliseconds: 150));
    }
    await _screenshot(tester, 'passcode');

    // login, then the demo
    await tester.tap(find.byKey(const Key('useAnotherEmailAddressButton')));
    await _waitFor(tester, find.byKey(const Key('tryDemoButton')));
    await _screenshot(tester, 'login');
    await tester.tap(find.byKey(const Key('tryDemoButton')));
    await _waitFor(tester, find.byType(BottomNavigationBar), timeout: const Duration(seconds: 60));
    await _screenshot(tester, 'home');

    // drawer and account
    await _openDrawer(tester);
    await _screenshot(tester, 'drawer');
    await _open(tester, find.text(AppString.myAccount));
    await _screenshot(tester, 'account');
    await _scrollToTop(tester, find.text(AppString.statistics));
    // the charts of the past events per year (shown by default) and of the circuits ridden
    await _showChart(tester, AppString.statsTrackEventsCount, find.byType(EventsPerYearBarChart));
    await _showChart(tester, AppString.statsFavoriteTrack, find.byType(TrackUsageBarList));
    await _scrollToTop(tester, find.text(AppString.statistics));
    await _screenshot(tester, 'account_statistics');
    await _open(tester, find.text(AppString.editMyProfile), delta: -300.0);
    await _screenshot(tester, 'edit_profile');
    await _open(tester, find.byIcon(Icons.edit).first);
    await _screenshot(tester, 'edit_avatar');
    await _back(tester); // edit profile
    await _back(tester); // account
    await _back(tester); // home

    // club page, one screenshot per tab (the charts of the members and of the rides per year are shown by default)
    await _openDrawer(tester);
    await _open(tester, find.text(AppString.clubTitle));
    await _screenshot(tester, 'club');
    await _openTab(tester, find.text(AppString.clubOrgChart), of: find.byType(TabBar));
    await _screenshot(tester, 'club_org_chart');
    await _openTab(tester, find.text(AppString.statistics), of: find.byType(TabBar));
    await _screenshot(tester, 'club_statistics');
    await _back(tester);

    // events, lap records and bikes of the demo account
    await _openDrawer(tester);
    await _open(tester, find.text(AppString.myTrackEvents));
    await _screenshot(tester, 'register_events');
    await _back(tester);
    await _openDrawer(tester);
    await _open(tester, find.text(AppString.myChronos));
    await _screenshot(tester, 'chronos');
    await _open(tester, find.descendant(of: find.byType(Card), matching: find.byType(InkWell)).first);
    await _screenshot(tester, 'chrono_detail');
    await _back(tester);
    await _back(tester);
    await _openDrawer(tester);
    await _open(tester, find.text(AppString.myBikes));
    await _screenshot(tester, 'bikes');
    await _open(tester, find.textContaining('YZF-R6').first);
    await _screenshot(tester, 'bike_detail');
    await _openTab(tester, find.text(AppString.maintenanceTitle), of: find.byType(TabBar));
    await _screenshot(tester, 'bike_maintenance');
    await _open(tester, find.text(AppString.maintenanceSeeHistory));
    await _screenshot(tester, 'maintenance_history');
    await _back(tester);
    await _openTab(tester, find.text(AppString.equipmentTitle), of: find.byType(TabBar));
    await _screenshot(tester, 'bike_equipment');
    await _openTab(tester, find.text(AppString.statistics), of: find.byType(TabBar));
    // the chart of the km is hidden by default
    await _showChart(tester, AppString.statsKmEstimated, find.byType(KmProgressLineChart));
    await _screenshot(tester, 'bike_statistics');
    await _back(tester);
    await _back(tester);

    // tabs
    await _openTab(tester, find.byIcon(Icons.event));
    await _screenshot(tester, 'events');
    await _open(tester, find.text('Barcelone - Circuit de Catalunya'));
    await _screenshot(tester, 'event_detail');
    await _back(tester);
    await _openTab(tester, find.byIcon(CustomIcons.helmet_group));
    await _screenshot(tester, 'members');
    await _open(tester, find.textContaining('Rochat').first);
    await _screenshot(tester, 'member_detail');
    await _back(tester);
    await _openTab(tester, find.byIcon(CustomIcons.track));
    await _screenshot(tester, 'tracks');
    await _open(tester, find.text('Lédenon').first);
    await _screenshot(tester, 'track_detail');
    await _back(tester);
    if (AppEnvironment.hasGalleries) {
      await _openTab(tester, find.byIcon(Icons.photo_album));
      await _screenshot(tester, 'gallery');
    }

    // leave the demo, the app opens on the login screen next time
    await Provider.of<LoginProvider>(navigatorKey.currentContext!, listen: false).logoutMember();
    await tester.pump(const Duration(seconds: 1));
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// Waits until [finder] finds a widget, the data come from the demo server.
Future<void> _waitFor(WidgetTester tester, Finder finder, {Duration timeout = const Duration(seconds: 30)}) async {
  final DateTime end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      throw TestFailure('Not found after ${timeout.inSeconds} s: $finder');
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Lets the page load: waits until no loading indicator shows (data), and with [images] until its images are drawn
/// (avatars, photos... downloaded meanwhile), then a moment for the animations. The determinate progress indicators
/// are bars of the page, not a loading.
Future<void> _settle(WidgetTester tester, {bool images = false}) async {
  final Finder loading = find.byWidgetPredicate((Widget widget) => widget is ProgressIndicator && widget.value == null);
  await tester.pump(const Duration(milliseconds: 500));
  final DateTime end = DateTime.now().add(const Duration(seconds: 20));
  while ((loading.evaluate().isNotEmpty || (images && _imagesLoading() > 0)) && DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
  }
  if (images && _imagesLoading() > 0) {
    // a download failed (the placeholder stays), or is very slow
    debugPrint('${_imagesLoading()} image(s) not drawn after 20 s');
  }
  await tester.pump(const Duration(milliseconds: 1500));
}

/// Number of images of the page not drawn yet: an image shows its placeholder (or nothing) until its download ends,
/// then a raw image with its bitmap.
int _imagesLoading() {
  int count = 0;
  for (final Element image in find.byType(Image).evaluate()) {
    bool drawn = false;
    void visit(Element element) {
      final Widget widget = element.widget;
      if (widget is RawImage && widget.image != null) {
        drawn = true;
      } else if (!drawn) {
        element.visitChildElements(visit);
      }
    }

    image.visitChildElements(visit);
    if (!drawn) {
      count++;
    }
  }
  return count;
}

/// Asks the driver for a screenshot of the screen, saved as [name].png, and waits until it is taken. The request is
/// sent again every few seconds, in case the driver was not listening yet.
Future<void> _screenshot(WidgetTester tester, String name) async {
  await _settle(tester, images: true);
  _pendingScreenshot = name;
  _screenshotTaken = Completer<void>();
  for (int attempt = 0; attempt < 20 && !_screenshotTaken!.isCompleted; attempt++) {
    developer.postEvent('ccteam.screenshot', <String, String>{'name': name});
    await Future.any(<Future<void>>[_screenshotTaken!.future, Future<void>.delayed(const Duration(seconds: 3))]);
  }
  if (!_screenshotTaken!.isCompleted) {
    throw TestFailure('Screenshot $name not taken, run the test with tool/screenshots.ps1');
  }
}

/// The scrollable of the page, the vertical one in front.
Finder get _verticalScrollable =>
    find.byWidgetPredicate((Widget widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down).first;

/// Scrolls until [finder] shows (down, or up with a negative [delta]), taps it and lets the new page load.
Future<void> _open(WidgetTester tester, Finder finder, {double delta = 300.0}) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    // not built yet in a long list
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, delta, scrollable: _verticalScrollable);
    }
    // built but off screen, or under a bar: to the middle of the page
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pump(const Duration(milliseconds: 500));
  }
  await tester.tap(finder);
  await _settle(tester);
}

/// Scrolls until [finder] is at the top of the page.
Future<void> _scrollToTop(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 300.0, scrollable: _verticalScrollable);
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.0);
  await _settle(tester);
}

/// Shows a chart of the statistics of the account or of a bike, by a tap on its row ([label]) when it is hidden.
Future<void> _showChart(WidgetTester tester, String label, Finder chart) async {
  if (chart.evaluate().isEmpty) {
    await _open(tester, find.text(label));
  }
  if (chart.evaluate().isEmpty) {
    throw TestFailure('No chart under "$label", not enough data in the demo?');
  }
}

/// Opens the drawer of the home page (it may still be open, a page opened from it closes it).
Future<void> _openDrawer(WidgetTester tester) async {
  if (find.byType(Drawer).evaluate().isEmpty) {
    await tester.tap(find.byIcon(Icons.menu).first);
  }
  await _settle(tester);
}

/// Opens a tab: of the home page by its icon in the bottom navigation bar, or of the tab bar [of].
Future<void> _openTab(WidgetTester tester, Finder tab, {Finder? of}) async {
  await tester.tap(find.descendant(of: of ?? find.byType(BottomNavigationBar), matching: tab));
  await _settle(tester);
}

/// Goes back to the previous page.
Future<void> _back(WidgetTester tester) async {
  if (!navigatorKey.currentState!.canPop()) {
    throw TestFailure('No page to go back from, the previous tap opened nothing');
  }
  navigatorKey.currentState!.pop();
  await _settle(tester);
}
