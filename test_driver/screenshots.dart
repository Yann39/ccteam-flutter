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

// Driver of integration_test/screenshots_test.dart, runs on the computer (started by tool/screenshots.ps1).
//
// The test posts a "ccteam.screenshot" event on each screen to keep: the driver takes a screenshot of the whole screen
// of the device with adb (status and navigation bars included, unlike the screenshots of integration_test), saves it
// as <name>.png in SCREENSHOTS_DIR, then calls the "ext.ccteam.screenshotTaken" extension of the test to let it go on.
//
// Environment: ADB (path of adb, adb by default), ANDROID_SERIAL (device, read by adb itself), SCREENSHOTS_DIR.

import 'dart:async';
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';
import 'package:integration_test/common.dart';
import 'package:path/path.dart' as p;

Future<void> main() async {
  final String adb = Platform.environment['ADB'] ?? 'adb';
  final Directory outputDirectory = Directory(Platform.environment['SCREENSHOTS_DIR'] ?? 'screenshots')
    ..createSync(recursive: true);

  final FlutterDriver driver = await FlutterDriver.connect();
  final String isolateId = driver.appIsolate.id!;
  final Set<String> taken = <String>{};
  final List<String> failed = <String>[];

  await driver.serviceClient.streamListen('Extension');
  final StreamSubscription<dynamic> subscription = driver.serviceClient.onExtensionEvent.listen((event) async {
    if (event.extensionKind != 'ccteam.screenshot') return;
    final String name = event.extensionData!.data['name'] as String;
    // the test sends its request again until it is answered, a screenshot is only taken once
    if (taken.add(name)) {
      final ProcessResult result = await Process.run(adb, <String>['exec-out', 'screencap', '-p'], stdoutEncoding: null);
      final List<int> png = result.stdout as List<int>;
      if (result.exitCode == 0 && png.isNotEmpty) {
        File(p.join(outputDirectory.path, '$name.png')).writeAsBytesSync(png);
        print('Screenshot $name');
      } else {
        failed.add(name);
        print('Screenshot $name failed (adb exit code ${result.exitCode}): ${result.stderr}');
      }
    }
    await driver.serviceClient.callServiceExtension(
      'ext.ccteam.screenshotTaken',
      isolateId: isolateId,
      args: <String, String>{'name': name},
    );
  });

  final Response response = Response.fromJson(await driver.requestData(null, timeout: const Duration(minutes: 15)));
  await subscription.cancel();
  await driver.close();

  if (!response.allTestsPassed) {
    print('Failure:\n${response.formattedFailureDetails}');
    exit(1);
  }
  if (failed.isNotEmpty) {
    print('Screenshots failed: ${failed.join(', ')}');
    exit(1);
  }
  print('${taken.length} screenshots in ${outputDirectory.absolute.path}');
  exit(0);
}
