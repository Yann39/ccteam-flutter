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

import 'package:flutter/material.dart';

/// White round badge of a collapsing header with tabs (the logo of the manufacturer of a bike, the logo of the
/// club...), meant to be placed above the tab bar, at the bottom left of the header.
///
/// It shrinks by as much as the header collapses ([collapsedBy]), toward its bottom left corner: its bottom stays
/// above the tab bar and its top in place, so it never runs under the tabs nor under the toolbar, and it is gone
/// before the header is collapsed.
class HeaderBadge extends StatelessWidget {
  const HeaderBadge({Key? key, required this.collapsedBy, required this.padding, required this.child})
    : super(key: key);

  /// Size of the badge when the header is deployed.
  static const double size = 100.0;

  /// Number of pixels the header has collapsed so far, the maximum extent minus the current one.
  final double collapsedBy;

  /// Room between the round border and the [child], when the header is deployed.
  final double padding;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double scale = ((size - collapsedBy) / size).clamp(0.0, 1.0);
    if (scale == 0.0) return const SizedBox.shrink();
    return Transform.scale(
      scale: scale,
      alignment: Alignment.bottomLeft,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(padding),
        decoration: const ShapeDecoration(shape: CircleBorder(), color: Colors.white),
        child: child,
      ),
    );
  }
}
