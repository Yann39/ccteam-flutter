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

import 'package:ccteam/models/club.dart';
import 'package:ccteam/utils/app_utils.dart';
import 'package:ccteam/utils/graphql_connection.dart';
import 'package:gql/language.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:logging/logging.dart';

/// Service of the club page: the club with its board and its statistics.
class ClubService {
  final Logger _log = new Logger('ClubService');

  /// Get the club, with its board and its statistics.
  Future<Club> getClub() async {
    _log.info("Getting the club ...");

    const String query = """
      query GetClub {
        getClub {
          description
          foundedYear
          website
          board {
            id
            firstName
            lastName
            hasAvatar
            headerPalette
            boardRole
          }
          stats {
            membersPerYear {
              year
              count
            }
            eventsPerYear {
              year
              count
            }
            ridesPerYear {
              year
              count
            }
            circuits {
              name
              count
            }
          }
        }
      }
    """;

    final QueryOptions options = new QueryOptions(document: parseString(query), fetchPolicy: FetchPolicy.noCache);
    final QueryResult result = await GraphQLConnection().graphQLClient.query(options);
    if (result.hasException) {
      throw AppUtils.handleGraphQlException(result)!;
    }
    return Club.fromJson(result.data!['getClub'] as Map<String, dynamic>);
  }

  /// Update the [description], the [foundedYear] and the [website] of the club, `null` removing them. Returns the club
  /// as saved, without its board and its statistics.
  Future<Club> updateClub(String? description, int? foundedYear, String? website) async {
    _log.info("Updating the club ...");

    const String query = """
      mutation UpdateClub(\$description: String, \$foundedYear: Int, \$website: String) {
        updateClub(description: \$description, foundedYear: \$foundedYear, website: \$website) {
          description
          foundedYear
          website
        }
      }
    """;

    final MutationOptions options = new MutationOptions(
      document: parseString(query),
      variables: {'description': description, 'foundedYear': foundedYear, 'website': website},
      fetchPolicy: FetchPolicy.noCache,
    );
    final QueryResult result = await GraphQLConnection().graphQLClient.mutate(options);
    if (result.hasException) {
      throw AppUtils.handleGraphQlException(result)!;
    }
    return Club.fromJson(result.data!['updateClub'] as Map<String, dynamic>);
  }
}
