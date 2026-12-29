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

import 'dart:math' as math;

import 'package:ccteam/models/member.dart';
import 'package:ccteam/utils/enums.dart';
import 'package:ccteam/widgets/avatar_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Small org chart of the club: the president on top, the vice-president under them, the secretary and the treasurer
/// side by side, and the members of the club at the bottom. A role nobody holds is left out, along with its level
/// when it is empty.
class ClubOrgChart extends StatelessWidget {
  const ClubOrgChart({
    Key? key,
    required this.board,
    required this.membersLabel,
    required this.onMemberTap,
    required this.onMembersTap,
  }) : super(key: key);

  /// Members holding a board role.
  final List<Member> board;

  /// Label of the bottom node, the members of the club ("13 membres").
  final String membersLabel;

  /// Called when a member of the board is tapped.
  final void Function(Member member) onMemberTap;

  /// Called when the members node is tapped.
  final VoidCallback onMembersTap;

  static const double _maxNodeWidth = 150.0;
  static const double _gap = 12.0;
  static const double _connectorHeight = 22.0;

  /// Levels of the chart, top to bottom, each holding the members of its roles in order.
  List<List<Member>> _levels() {
    Member? holder(BoardRole role) => board.where((m) => m.boardRole == role).firstOrNull;
    return <List<Member?>>[
      [holder(BoardRole.PRESIDENT)],
      [holder(BoardRole.VICE_PRESIDENT)],
      [holder(BoardRole.SECRETARY), holder(BoardRole.TREASURER)],
    ].map((level) => level.whereType<Member>().toList()).where((level) => level.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<List<Member>> levels = _levels();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double nodeWidth = math.min(_maxNodeWidth, (width - _gap) / 2);
        // horizontal centers of the nodes of a level holding [count] nodes, centered as a group
        List<double> centers(int count) => count == 1
            ? <double>[width / 2]
            : <double>[width / 2 - (nodeWidth + _gap) / 2, width / 2 + (nodeWidth + _gap) / 2];

        final List<Widget> children = <Widget>[];
        for (int i = 0; i < levels.length; i++) {
          if (i > 0) children.add(_buildConnector(width, centers(levels[i - 1].length), centers(levels[i].length)));
          children.add(
            // nodes of a level get the same height, so that the connector under them starts at their bottom
            IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int j = 0; j < levels[i].length; j++) ...[
                    if (j > 0) const SizedBox(width: _gap),
                    SizedBox(
                      width: nodeWidth,
                      child: _MemberNode(member: levels[i][j], onTap: () => onMemberTap(levels[i][j])),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        if (levels.isNotEmpty) children.add(_buildConnector(width, centers(levels.last.length), <double>[width / 2]));
        children.add(_MembersNode(label: membersLabel, onTap: onMembersTap));
        return Column(children: children);
      },
    );
  }

  Widget _buildConnector(double width, List<double> from, List<double> to) {
    return SizedBox(
      width: width,
      height: _connectorHeight,
      child: CustomPaint(
        painter: _ConnectorPainter(from: from, to: to, color: Colors.blue[300]!),
      ),
    );
  }
}

/// A member of the board: avatar, role and name.
class _MemberNode extends StatelessWidget {
  const _MemberNode({required this.member, required this.onTap});

  final Member member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(10.0);
    return Material(
      color: Colors.white.withValues(alpha: 0.75),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: Colors.white),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8.0, 10.0, 8.0, 10.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AvatarImage(
                memberId: member.id,
                hasAvatar: member.hasAvatar == true,
                radius: 22.0,
                backgroundColor: Colors.blue[300],
              ),
              const SizedBox(height: 6.0),
              Text(
                member.boardRole?.labelFr ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.amber[900], fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2.0),
              Text(
                "${member.firstName ?? ''} ${member.lastName ?? ''}".trim(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.black.withAlpha(220), fontSize: 13.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The members of the club, at the bottom of the chart.
class _MembersNode extends StatelessWidget {
  const _MembersNode({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.75),
      shape: const StadiumBorder(side: BorderSide(color: Colors.white)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14.0, 8.0, 8.0, 8.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.people, size: 18.0, color: Colors.amber[800]),
              const SizedBox(width: 8.0),
              Text(label, style: TextStyle(color: Colors.black.withAlpha(220), fontSize: 13.5)),
              const SizedBox(width: 2.0),
              Icon(Icons.chevron_right, size: 20.0, color: Colors.black.withValues(alpha: 0.45)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lines between two levels of the chart: down from each node of the upper level ([from], horizontal centers), along
/// a horizontal bar at mid-height, then down to each node of the lower level ([to]).
class _ConnectorPainter extends CustomPainter {
  _ConnectorPainter({required this.from, required this.to, required this.color});

  final List<double> from;
  final List<double> to;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final double mid = size.height / 2;
    final List<double> xs = <double>[...from, ...to];
    for (final double x in from) {
      canvas.drawLine(Offset(x, 0), Offset(x, mid), paint);
    }
    canvas.drawLine(Offset(xs.reduce(math.min), mid), Offset(xs.reduce(math.max), mid), paint);
    for (final double x in to) {
      canvas.drawLine(Offset(x, mid), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter oldDelegate) =>
      !listEquals(oldDelegate.from, from) || !listEquals(oldDelegate.to, to) || oldDelegate.color != color;
}
