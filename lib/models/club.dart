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

import 'package:ccteam/models/member.dart';
import 'package:ccteam/utils/member_stats.dart';

/// The club, as presented on the club page: its description, its founding year, its board and its statistics.
///
/// The name and the logo of the club are part of the application.
class Club {
  String? description;
  int? foundedYear;

  /// Address of the website of the club, an http or https link.
  String? website;

  /// Members holding a board role, in the order of the roles (president first).
  List<Member> board;

  ClubStats stats;

  Club({this.description, this.foundedYear, this.website, this.board = const [], this.stats = const ClubStats()});

  /// Convert [json] map to the corresponding object
  Club.fromJson(Map<String, dynamic> json)
    : description = json['description'],
      foundedYear = json['foundedYear'],
      website = json['website'],
      board = ((json['board'] as List?) ?? const []).map((m) => Member.fromJson(m as Map<String, dynamic>)).toList(),
      stats = json['stats'] != null ? ClubStats.fromJson(json['stats']) : const ClubStats();
}

/// Statistics of the club, computed by the server. The yearly counts are sorted by year and skip the years without
/// data; only the events already over count.
class ClubStats {
  /// Number of members per year, a member counting for a year when they have a membership fee for it.
  final List<YearlyParticipation> membersPerYear;

  /// Number of events already over, per year.
  final List<YearlyParticipation> eventsPerYear;

  /// Number of participations to the events already over, per year.
  final List<YearlyParticipation> ridesPerYear;

  /// Number of events already over per circuit, the most visited first.
  final List<TrackUsage> circuits;

  const ClubStats({
    this.membersPerYear = const [],
    this.eventsPerYear = const [],
    this.ridesPerYear = const [],
    this.circuits = const [],
  });

  ClubStats.fromJson(Map<String, dynamic> json)
    : membersPerYear = _years(json['membersPerYear']),
      eventsPerYear = _years(json['eventsPerYear']),
      ridesPerYear = _years(json['ridesPerYear']),
      circuits = ((json['circuits'] as List?) ?? const [])
          .map((c) => TrackUsage(name: c['name'], count: c['count']))
          .toList();

  static List<YearlyParticipation> _years(dynamic list) =>
      ((list as List?) ?? const []).map((y) => YearlyParticipation(year: y['year'], count: y['count'])).toList();
}
