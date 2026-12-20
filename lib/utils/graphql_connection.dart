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

import 'package:ccteam/utils/app_environment.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import 'constants.dart';

class GraphQLConnection {
  static final GraphQLConnection _graphQLSingleton = new GraphQLConnection._internal();

  late GraphQLClient _graphQLClient;
  late ValueNotifier<GraphQLClient> _client;
  String? _jwtToken;

  factory GraphQLConnection() {
    return _graphQLSingleton;
  }

  GraphQLConnection._internal() {
    _graphQLClient = _buildClient();
    _client = ValueNotifier(graphQLClient);
  }

  GraphQLClient _buildClient() {
    final HttpLink httpLink = HttpLink(AppEnvironment.apiBaseUrl + API_GRAPHQL_ENDPOINT);

    final AuthLink authLink = AuthLink(getToken: () async => 'Bearer $_jwtToken');

    final Link link = authLink.concat(httpLink);

    return GraphQLClient(
      cache: GraphQLCache(store: InMemoryStore()),
      queryRequestTimeout: const Duration(seconds: 10),
      link: link,
    );
  }

  /// Rebuild the client, with an empty cache, against the current [AppEnvironment.apiBaseUrl].
  void rebuildClient() {
    _graphQLClient = _buildClient();
    _client.value = _graphQLClient;
  }

  GraphQLClient get graphQLClient => _graphQLClient;

  ValueNotifier<GraphQLClient> get client => _client;

  String? get jwtToken => _jwtToken;

  set jwtToken(String? jwtToken) => _jwtToken = jwtToken;
}
