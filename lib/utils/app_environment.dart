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

import 'package:ccteam/utils/constants.dart';
import 'package:ccteam/utils/graphql_connection.dart';

/// Backend the application talks to: the production instance, or the public
/// demo instance ([DEMO_API_BASE_URL]) once the user taps "try the demo".
///
/// The demo instance runs the same backend on a database of fictitious data,
/// and refuses every write. Only the GraphQL endpoint and the avatars follow
/// this switch, the account REST endpoints (login, registration…) always
/// target the production instance.
class AppEnvironment {
  static bool _demo = false;

  /// Whether the application currently talks to the demo instance.
  static bool get isDemo => _demo;

  /// Whether this build knows a demo instance (the "try the demo" button is hidden otherwise).
  static bool get isDemoAvailable => DEMO_API_BASE_URL.isNotEmpty;

  /// Base URL of the current backend instance.
  static String get apiBaseUrl => _demo ? DEMO_API_BASE_URL : API_BASE_URL;

  /// Switch to the demo instance or back to the production one. The GraphQL
  /// client is rebuilt so that nothing cached from one instance shows up in
  /// the other (the ids of both databases overlap).
  static void setDemo(bool demo) {
    if (_demo == demo) return;
    _demo = demo;
    GraphQLConnection().rebuildClient();
  }
}
