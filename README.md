# CCTeam Flutter

**Flutter** mobile application for the **CCTeam** motorcycle racing club

![Version](https://img.shields.io/badge/Version-1.3.3-2AAB92.svg)
![Static Badge](https://img.shields.io/badge/Last_update-14_December_2026-blue)

![Version](https://img.shields.io/badge/Flutter-3.50.4-44D1FD.svg)
![Version](https://img.shields.io/badge/Dart-3.14.4-08589C.svg)

---

# Table of Contents

* [About](#about)
* [Prerequisites](#prerequisites)
* [Installation](#installation)
* [Usage](#usage)
* [Contributing](#contributing)
* [Data privacy](#data-privacy)
* [AI disclosure](#ai-disclosure)
* [License](#license)

# About

<table>
  <tr>
    <td>
        <img alt="Dart logo" src="doc/dart_logo.svg" height="72"/>
    </td>
    <td>
        <img alt="Flutter logo" src="doc/flutter_logo.svg" height="72"/>
    </td>
    <td>
        <img alt="CCTeam logo" src="doc/ccteam_logo_app_icon_square.svg" height="76"/>
    </td>
  </tr>
</table>

CCTeam is a motorcycle racing club that organizes events and activities for motorcycle racing enthusiasts.

The CCTeam Flutter application provides a platform for admins to manage the club, and members to stay updated on club
news, events, and activities.
It also allows members to manage their profiles, bikes, lap records, and organize their riding sessions.

## Features

- **Admin functionalities** (also have member functionalities) :
    - Manage news, events, members and tracks (create / edit / delete).
    - Manage membership status and board roles of members.
    - Describe the club (history, founding year, website) on the club page.

- **Member functionalities**:
    - View news, events, members and tracks details (lap records, bike servicing, etc.).
    - View the club page: the org chart of its board, its history and its statistics (members, events and rides per
      year, circuits visited).
    - Manage their profile (avatar, contact details, etc.).
    - Manage their bikes, including specifications, equipment, and servicing records.
    - Organize their riding sessions by joining or leaving sessions.
    - Record and manage lap times on different tracks.
    - View statistics and performance metrics.
    - View the photo gallery of the club's events and activities.
    - Push notifications for event reminders, bike servicing reminders, and new news items.

## Screenshots

<details open>
   <summary><a>Show/hide</a></summary>

![Login page screenshot](doc/login.jpg "Login page")
![Passcode page screenshot](doc/passcode.jpg "Passcode page")
![Home page screenshot](doc/home.jpg "Home page")
![Home drawer page screenshot](doc/drawer.jpg "Home drawer page")
![Account page screenshot](doc/account.jpg "Account page")
![Account statistics page screenshot](doc/account_statistics.jpg "Account statistics page")
![Edit profile page screenshot](doc/edit_profile.jpg "Edit profile page")
![Edit avatar page screenshot](doc/edit_avatar.jpg "Edit avatar page")
![Club page screenshot](doc/club.jpg "Club page")
![Club org chart page screenshot](doc/club_org_chart.jpg "Club org chart page")
![Club statistics page screenshot](doc/club_statistics.jpg "Club statistics page")
![Lap times page screenshot](doc/chronos.jpg "Lap times page")
![Lap time detail page screenshot](doc/chrono_detail.jpg "Lap time detail page")
![Events page screenshot](doc/events.jpg "Events page")
![Event details page screenshot](doc/event_detail.jpg "Event detail page")
![Register events page screenshot](doc/register_events.jpg "Register events page")
![Members page screenshot](doc/members.jpg "Members page")
![Member details page screenshot](doc/member_detail.jpg "Member detail page")
![Tracks page screenshot](doc/tracks.jpg "Tracks page")
![Bikes page screenshot](doc/bikes.jpg "Bikes page")
![Bike detail page screenshot](doc/bike_detail.jpg "Bike detail page")
![Bike equipment page screenshot](doc/bike_equipment.jpg "Bike equipment page")
![Bike maintenance page screenshot](doc/bike_maintenance.jpg "Bike maintenance page")
![Bike maintenance history page screenshot](doc/maintenance_history.jpg "Bike maintenance history page")
![Bike statistics page screenshot](doc/bike_statistics.jpg "Bike statistics page")
![Track details page screenshot](doc/track_detail.jpg "Track detail page")
![Photo gallery page screenshot](doc/gallery.jpg "Photo gallery page")

</details>

# Prerequisites

Before starting, ensure you have the following installed on your system:

## Java Development Kit (JDK)

- **Minimum:** Java 21 (LTS recommended)
- **Android Gradle Plugin 9.3.1** requires Java 21 or higher
- If `JAVA_HOME` is an older version: `flutter config --jdk-dir="<path to a JDK 21>"`
- **NOT compatible with Java 25+** (will fail with "Incompatible Gradle JVM version" error)
- Download from [Adoptium](https://adoptium.net/) or use your IDE's bundled JBR

## Android SDK

- **compileSdk:** 37 (configured in `build.gradle`)
- **minSdk:** 21 (or Flutter's default)
- **targetSdk:** 36
- **Android Gradle Plugin (AGP):** 9.3.1

## Build Tools

- **Gradle:** 9.6.1 (defined in `gradle-wrapper.properties`)
- **Kotlin:** 2.4.20 (defined in `settings.gradle`)
- **Dart:** 3.14.0+
- **Flutter:** 3.50.4+

# Installation

To install the application, follow these steps:

1. Clone the project
2. Install the Android SDK on your machine (i.e. command line tools) :
   ```
   sdkmanager --install "platform-tools" "platforms;android-34" "build-tools;34.0.0"
   sdkmanager "emulator" "system-images;android-34;google_apis;x86_64"
   ```
3. Install the flutter SDK on your machine
4. Install the Flutter plugin (Intellij IDE)
5. In the project settings, set the Flutter SDK path (Intellij IDE)
6. Create a _local.properties_ file inside the `android` folder and set:
   ```properties
    sdk.dir=C:\\android
    flutter.sdk=C:\\flutter
    flutter.buildMode=debug
    ```
7. Run `flutter pub get`
8. Run `./gradlew app:build` (or `gradlew.bat app:build` on Windows)
9. Run the application on an emulator or a physical device, see [Usage](#usage) section.

## Firebase Configuration (Optional)

Push notifications require a Firebase configuration file:

1. Create `google-services.json` in `android/app/`
2. Download from [Firebase Console](https://console.firebase.google.com)
3. The build will warn if this file is missing, but won't fail
4. Without it, push notifications will be disabled at runtime

# Usage

## Install emulator

Install a proper system image and create an emulator :

```bash
sdkmanager "platforms;android-34" "system-images;android-34;google_apis;x86_64" "emulator"
avdmanager create avd -n flutter_x86_64 -k "system-images;android-34;google_apis;x86_64" -d pixel
```

Then start it with:

```bash
emulator -avd flutter_x86_64
```

## Run the backend

The backend is a Spring Boot application that provides a REST and GraphQL APIs for the Flutter application.

You can find the backend source code in the [ccteam-graphql](https://github.com/Yann39/ccteam-graphql) repository,
follow the instructions in the README file to run it.

## Run the app

You must be an authorized member to use the application.

You must set the `API_BASE_URL`, `LYCHEE_BASE_URL` AND `LYCHEE_ROOT_ALBUM_ID` variables when executing the application :

For production :

```bash
flutter run lib/main.dart --dart-define=API_BASE_URL=https://ccteam.example.com/ccteam-gql --dart-define=LYCHEE_BASE_URL=https://lychee.example.com/ --dart-define=LYCHEE_ROOT_ALBUM_ID=xxxxxxxxxx
```

For connected mobile device with local backend :

```bash
flutter run lib/main.dart --dart-define=API_BASE_URL=http://192.168.0.11:5001/ccteam-gql --dart-define=LYCHEE_BASE_URL=https://lychee.example.com/ --dart-define=LYCHEE_ROOT_ALBUM_ID=xxxxxxxxxx
```

For local emulator with local backend :

```bash
flutter run lib/main.dart --dart-define=API_BASE_URL=http://10.0.2.2:5001/ccteam-gql --dart-define=LYCHEE_BASE_URL=https://lychee.example.com/ --dart-define=LYCHEE_ROOT_ALBUM_ID=xxxxxxxxxx
```

To offer the public demo (the _Try the demo_ button on the login screen), also set `DEMO_API_BASE_URL` to the
demo instance of the backend (see the _Demo instance_ section of the backend README). The button is hidden when
it is not set. `LYCHEE_DEMO_ROOT_ALBUM_ID` is the Lychee album of the demo, its sub-albums are the galleries of the
demo :

```bash
flutter run lib/main.dart --dart-define=API_BASE_URL=https://ccteam.example.com/ccteam-gql --dart-define=DEMO_API_BASE_URL=https://ccteam.example.com/ccteam-gql-demo --dart-define=LYCHEE_BASE_URL=https://lychee.example.com/ --dart-define=LYCHEE_ROOT_ALBUM_ID=xxxxxxxxxx --dart-define=LYCHEE_DEMO_ROOT_ALBUM_ID=yyyyyyyyyy
```

The demo account sees every screen, forms included, but nothing is saved: the demo backend refuses every write and
the app tells the user that the action is not available in the demo. Push notifications are disabled in the demo.

The demo never shows the real club photos: its galleries come from an album of its own on Lychee, outside the album
of the club (otherwise the club would see it among its galleries), public like it since the app reads it without
logging in. Without `LYCHEE_DEMO_ROOT_ALBUM_ID`, the galleries tab of the demo only says that they are not available.

To deploy the app in release mode :

```bash
flutter run --release --dart-define=API_BASE_URL=https://ccteam.example.com/ccteam-gql --dart-define=LYCHEE_BASE_URL=https://lychee.example.com/ --dart-define=LYCHEE_ROOT_ALBUM_ID=xxxxxxxxxx
```

# Contributing

If you want to contribute to this repository, please first discuss the change you wish to make via issue, email,
or any other method with the owners.

See [Installation](#installation) and [Usage](#usage) sections to set up the project on your machine
and make sure the [Tests](#tests) are passing.

## Play Store

To publish the app on the Play Store, you need to create a signed APK or AAB file.
You can follow the official Flutter documentation
for [building and releasing an Android app](https://flutter.dev/docs/deployment/android).

Once done, on each release, in _pubspec.yaml_, upgrade version code and name
in the format `<versionName>`+`<versionCode>`, i.e. :

```yaml
version: 1.0.1+6
```

This is read by the _build.gradle_ file (drives the Play Store + Android system settings).

> [!info]
> Version code is a monotonically increasing integer required by the Play Store for each upload, bump it per release.

Build the application bundle :

```bash
flutter build appbundle --dart-define=API_BASE_URL=https://ccteam.example.com/ccteam-gql --dart-define=DEMO_API_BASE_URL=https://ccteam.example.com/ccteam-gql-demo --dart-define=LYCHEE_BASE_URL=https://lychee.example.com/ --dart-define=LYCHEE_ROOT_ALBUM_ID=xxxxxxxxxx --dart-define=LYCHEE_DEMO_ROOT_ALBUM_ID=yyyyyyyyyy
```

> [!important]
> Don't forget to set the API_BASE_URL, LYCHEE_BASE_URL and LYCHEE_ROOT_ALBUM_ID environment variables when building the
app for release, otherwise the app won't work properly.
> `DEMO_API_BASE_URL` is optional, without it the release has no demo. `LYCHEE_DEMO_ROOT_ALBUM_ID` is optional too,
> without it the demo has no gallery.

Then, you can upload the generated AAB file to the Google Play Console and follow the instructions to publish your app.

The **aab** file will be available in _\build\app\outputs\bundle\release\app-release.aab_ directory.

## Tests

To run integration tests :

```
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/login_test.dart
```

## Screenshots of the documentation

The screenshots of this README and of the website are taken automatically, on the demo, by
_integration_test/screenshots_test.dart_: the app goes through its screens by itself, and on each screen the driver
(_test_driver/screenshots.dart_, on the computer) saves a PNG of the whole screen of the device with `adb`, status and
navigation bars included. Meanwhile, the status bar is in the demo mode of Android (12:00, full battery and wifi, no
mobile network nor notification icon).

Copy _screenshots.example.json_ to _screenshots.json_ (ignored by git) and fill in the `--dart-define` values, start
an emulator, then :

```powershell
powershell -ExecutionPolicy Bypass -File tool\screenshots.ps1
```

The screenshots land in _screenshots/&lt;emulator&gt;/_ (ignored by git), whose previous screenshots are deleted first:

- the PNGs of the device, at full size;
- _doc/_: the same as JPGs 277 pixels wide, the size of the screenshots of _doc/_ in this repository (`-DocWidth` to
  change it);
- _site/_: the same as JPGs at full size, for the website, which resizes them itself.

The Galaxy S25 emulator (1080 × 2340) gives the proportions of the screenshots of _doc/_. With several devices
connected, pick one with `-Device emulator-5554` (see `adb devices`).

The app is built in debug mode with `SCREENSHOTS=true`: no debug banner, and no mark of the demo (corner ribbon,
notice of the drawer, "Quitter la démo"), the demo account showing as the admin it acts as. `flutter drive` installs
this build over the debug app of the device (_net.ccteam.dev_) and uninstalls it at the end: the debug app is no longer
on the device afterwards, with its session, `flutter run` installs it again. The Play Store app (_net.ccteam_) is not
touched. Each screenshot waits for the images of the screen (avatars, photos), downloaded again on each run.

The test finds its way by texts and icons (_Barcelone - Circuit de Catalunya_, _Lédenon_, _Julien Rochat_, the _YZF-R6_
of the demo account...): a change of the screens or of the demo data may need a change of the test.

# Data privacy

The data collected by the application is stored securely in a database and is not shared with any third parties.

Data is stored in Switzerland and is protected by the Swiss Federal Data Protection Act (DPA)
and the Swiss Federal Data Protection Ordinance (DPO).

The only data stored on the device is the user's e-mail, which is used for authentication purposes.

# AI disclosure

Most of this project was built without AI assistance (codebase is from 2019).

I only started using AI recently for a limited set of improvements.

All AI-assisted changes were carefully reviewed before being kept in the codebase.

I can explain every line of code in this project, including the parts where AI was used.
This project was not "vibe coded".

# License

[General Public License (GPL) v3](https://www.gnu.org/licenses/gpl-3.0.en.html)

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public
License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later
version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied
warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with this program. If not,
see <http://www.gnu.org/licenses/>.

## Exceptions

The **CCTeam** name and logo are not covered by this license: they remain the property of their owner and may not be
used without prior permission.

Third-party assets included in this repository (such as logos, fonts and pictures) are not covered by this license
either and remain the property of their respective owners.