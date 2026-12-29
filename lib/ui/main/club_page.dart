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

import 'package:ccteam/models/club.dart';
import 'package:ccteam/models/member.dart';
import 'package:ccteam/providers/club_provider.dart';
import 'package:ccteam/providers/home_provider.dart';
import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/providers/member_detail_provider.dart';
import 'package:ccteam/providers/member_list_provider.dart';
import 'package:ccteam/providers/record_list_provider.dart';
import 'package:ccteam/utils/app_utils.dart';
import 'package:ccteam/utils/custom_decorations.dart';
import 'package:ccteam/utils/enums.dart';
import 'package:ccteam/utils/member_stats.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:ccteam/widgets/club_org_chart.dart';
import 'package:ccteam/widgets/header_badge.dart';
import 'package:ccteam/widgets/random_pattern_painter.dart';
import 'package:ccteam/widgets/stats_charts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

/// Club page: a collapsing header with the logo, the name, the founding year and the website of the club, over three
/// tabs: its history, the org chart of its board, and its statistics (members, events and participations per year,
/// circuits visited).
///
/// The header and the tabs follow the bike detail page, the cards the "My account" page. Administrators edit the
/// history, the founding year and the website from the AppBar, the board being given by the board role of the
/// members.
class ClubPage extends StatefulWidget {
  const ClubPage({Key? key}) : super(key: key);

  @override
  State<ClubPage> createState() => _ClubPageState();
}

class _ClubPageState extends State<ClubPage> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // the evolution of the members and of the rides is what the statistics are about, shown at once
  bool _showMembersChart = true;
  bool _showEventsChart = false;
  bool _showRidesChart = true;
  bool _showCircuitsChart = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // reloaded on each opening, the statistics move with each event
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Provider.of<ClubProvider>(context, listen: false).load();
      // the number of members of the org chart, usually already loaded by the home page
      final MemberListProvider memberListProvider = Provider.of<MemberListProvider>(context, listen: false);
      if (memberListProvider.totalCount == null) memberListProvider.fetchCount();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _edit(BuildContext context) {
    Navigator.pushNamed(context, '/editClub');
  }

  /// Open the detail page of the given board [member], like from the member list.
  void _openMember(BuildContext context, Member member) {
    if (member.id != null) {
      Provider.of<RecordListProvider>(context, listen: false).fetchMemberRecords(member.id!);
    }
    Provider.of<MemberDetailProvider>(context, listen: false).fetchMember(member);
    Navigator.pushNamed(context, '/memberDetail');
  }

  /// Go back to the home page, on the members tab.
  void _openMembersTab(BuildContext context) {
    final HomeProvider homeProvider = Provider.of<HomeProvider>(context, listen: false);
    Navigator.popUntil(context, (route) => route.isFirst);
    homeProvider.setCurrentIndex(2);
  }

  /// Collapsing header: the logo of the club in a white badge on a red pattern, its name, its founding year and the
  /// link to its website, and the tab bar at the bottom.
  Widget _buildAppBar(Club? club, bool innerBoxIsScrolled, List<Widget> actions) {
    final int? foundedYear = club?.foundedYear;
    final String? website = club?.website != null && club!.website!.isNotEmpty ? club.website : null;
    return SliverAppBar(
      pinned: true,
      forceElevated: innerBoxIsScrolled,
      expandedHeight: 200 + kTextTabBarHeight,
      actions: actions,
      bottom: TabBar(
        controller: _tabController,
        // sized to their labels and centered, so that "Organigramme" is not cut on a phone
        isScrollable: true,
        tabAlignment: TabAlignment.center,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
        dividerColor: Colors.transparent,
        tabs: const <Widget>[
          Tab(text: AppString.clubTabHistory),
          Tab(text: AppString.clubOrgChart),
          Tab(text: AppString.statistics),
        ],
      ),
      flexibleSpace: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final FlexibleSpaceBarSettings settings = context
              .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
          final double deltaExtent = settings.maxExtent - settings.minExtent;
          // 0.0 when completely deployed, 1.0 when completely collapsed
          final double t = (1.0 - (settings.currentExtent - settings.minExtent) / deltaExtent).clamp(0.0, 1.0);

          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              FlexibleSpaceBar(
                expandedTitleScale: 1.0,
                // once collapsed, the title shares the toolbar with the back button and the actions
                titlePadding: EdgeInsets.only(
                  left: 144.0 - t * 88,
                  right: t * actions.length * kMinInteractiveDimension,
                  bottom: kTextTabBarHeight + 15.0 - t * 11.0,
                ),
                title: Container(
                  height: 100.0 - t * 52.0,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AppString.applicationTitle,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24.0 - t * 8.0,
                          fontWeight: FontWeight.lerp(FontWeight.bold, FontWeight.normal, t),
                        ),
                      ),
                      // the founding year and the website fold away with the header
                      if (foundedYear != null || website != null)
                        ClipRect(
                          child: Align(
                            alignment: Alignment.topLeft,
                            heightFactor: 1.0 - t,
                            child: Opacity(
                              opacity: 1.0 - t,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  if (foundedYear != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2.0),
                                      child: Text(
                                        AppString.format(AppString.clubFoundedIn, [foundedYear]),
                                        style: const TextStyle(color: Colors.white70, fontSize: 13.0),
                                      ),
                                    ),
                                  if (website != null) _buildWebsiteLink(website),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Positioned.fill(
                      child: CustomPaint(
                        painter: RandomPatternPainter(seed: 1, color1: Colors.red[400]!, color2: Colors.red[900]!),
                      ),
                    ),
                    // dark bottom gradient so the title stays readable over the pattern
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: const Alignment(0.0, 0.5),
                          end: const Alignment(0.0, -0.5),
                          colors: <Color>[Colors.black.withAlpha(179), Colors.black.withAlpha(76), Colors.transparent],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // white circular badge with the logo of the club, above the background so that it shrinks with the header
              // instead of sliding under the tabs
              Positioned(
                bottom: kTextTabBarHeight + 15.0,
                left: 15.0,
                child: HeaderBadge(
                  collapsedBy: settings.maxExtent - settings.currentExtent,
                  padding: 14.0,
                  child: SvgPicture.asset('images/app_logos/ccteam_logo_vertical_red_white.svg', fit: BoxFit.contain),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Content of a tab: the card of the tab below the part of the header pinned over the tabs, or the loading state
  /// while the club is not there. The key keeps the scroll position of each tab.
  Widget _buildTab(String key, ClubProvider clubProvider, Widget Function(Club club) card) {
    final Club? club = clubProvider.club;
    return Builder(
      builder: (BuildContext context) => CustomScrollView(
        key: PageStorageKey<String>(key),
        slivers: <Widget>[
          SliverOverlapInjector(handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context)),
          SliverPadding(
            padding: const EdgeInsets.all(12.0),
            sliver: SliverToBoxAdapter(
              child: club != null
                  ? card(club)
                  : Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Center(
                        child: clubProvider.loadingStatus == LoadingStatus.loading
                            ? const CircularProgressIndicator()
                            : Text(AppString.contentNotLoaded),
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: MediaQuery.of(context).padding.bottom + 16.0)),
        ],
      ),
    );
  }

  /// Card holding a section, the `blue[100]` card of the "My account" page.
  Widget _buildCard(Widget child) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 1.0),
        borderRadius: BorderRadius.circular(8.0),
        color: Colors.blue[100],
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(25), spreadRadius: 0.5, blurRadius: 0.5, offset: const Offset(2, 2)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(color: Colors.transparent, child: child),
    );
  }

  /// Soft white divider between two rows of a card.
  Widget _buildDivider() {
    return Container(height: 1, color: Colors.white.withValues(alpha: 0.6));
  }

  /// Org chart of the board, the members of the club at the bottom. Each member of the board opens their detail
  /// page, the members node opens the members tab.
  Widget _buildOrgChartCard(BuildContext context, List<Member> board, bool isAdmin) {
    final int? membersCount = Provider.of<MemberListProvider>(context, listen: true).totalCount;
    return _buildCard(
      Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (board.isEmpty) ...[
              Text(AppString.clubNoBoard, style: TextStyle(color: Colors.black.withAlpha(180), fontSize: 14.0)),
              if (isAdmin) ...[
                const SizedBox(height: 4.0),
                Text(
                  AppString.clubNoBoardAdminHint,
                  style: TextStyle(color: Colors.black.withAlpha(120), fontSize: 12.0),
                ),
              ],
              const SizedBox(height: 12.0),
            ],
            ClubOrgChart(
              board: board,
              membersLabel: membersCount != null
                  ? AppString.format(AppString.clubMembersCount, [membersCount])
                  : AppString.clubMembers,
              onMemberTap: (member) => _openMember(context, member),
              onMembersTap: () => _openMembersTab(context),
            ),
          ],
        ),
      ),
    );
  }

  /// Description of the club, with a button to write it for the administrators while there is none.
  Widget _buildDescriptionCard(BuildContext context, Club club, bool isAdmin) {
    final String? description = club.description;
    return _buildCard(
      Padding(
        padding: const EdgeInsets.all(14.0),
        child: description != null && description.isNotEmpty
            ? _buildMarkdown(description)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppString.clubNoDescription,
                    style: TextStyle(color: Colors.black.withAlpha(150), fontSize: 14.0, fontStyle: FontStyle.italic),
                  ),
                  if (isAdmin)
                    TextButton.icon(
                      // aligned with the text above
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => _edit(context),
                      icon: const Icon(Icons.edit, size: 18.0),
                      label: const Text(AppString.clubAddDescription),
                    ),
                ],
              ),
      ),
    );
  }

  /// The history of the club, written in Markdown like the news. A line break typed in the form is kept as it is.
  Widget _buildMarkdown(String data) {
    final Color color = Colors.black.withAlpha(204);
    final TextStyle text = TextStyle(color: color, fontSize: 14.0, height: 1.45);
    TextStyle heading(double fontSize) =>
        TextStyle(color: color, fontSize: fontSize, height: 1.3, fontWeight: FontWeight.bold);
    return MarkdownBody(
      data: data,
      softLineBreak: true,
      fitContent: false,
      onTapLink: (_, String? href, __) => AppUtils.openMarkdownLink(href),
      styleSheet: MarkdownStyleSheet.fromTheme(ThemeData(textTheme: TextTheme(bodyMedium: text))).copyWith(
        a: TextStyle(color: Colors.blue[800], decoration: TextDecoration.underline),
        h1: heading(20.0),
        h2: heading(18.0),
        h3: heading(16.0),
        h4: heading(14.0),
        h5: heading(14.0),
        h6: heading(14.0),
        blockSpacing: 10.0,
        // the default ones are made for a white background, not for the blue card
        blockquoteDecoration: BoxDecoration(
          color: Colors.white.withAlpha(120),
          border: Border(left: BorderSide(color: Colors.blue[700]!, width: 3.0)),
        ),
        horizontalRuleDecoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white, width: 1.0)),
        ),
      ),
    );
  }

  /// Link to the website of the club in the header, shown without its scheme and opened in the browser.
  Widget _buildWebsiteLink(String website) {
    final String shown = website
        .replaceFirst(RegExp(r'^https?://', caseSensitive: false), '')
        .replaceFirst(RegExp(r'/$'), '');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => AppUtils.launchURL(website),
      child: Padding(
        // a taller tap target than the text
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.public, color: Colors.white, size: 14.0),
            const SizedBox(width: 4.0),
            Flexible(
              child: Text(
                shown,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.0,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white70,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Statistics: members, events, participations and circuits, each row unfolding its chart when there is one.
  Widget _buildStatsCard(ClubStats stats) {
    final YearlyParticipation? members = stats.membersPerYear.isEmpty ? null : stats.membersPerYear.last;
    final int events = stats.eventsPerYear.fold<int>(0, (sum, e) => sum + e.count);
    final int rides = stats.ridesPerYear.fold<int>(0, (sum, e) => sum + e.count);
    final TrackUsage? favoriteCircuit = stats.circuits.isEmpty ? null : stats.circuits.first;

    String? circuitSubtitle;
    if (favoriteCircuit != null) {
      final String times = AppString.format(AppString.statsFavoriteTrackTimes, [favoriteCircuit.count]);
      circuitSubtitle = stats.circuits.length < 2
          ? times
          : AppString.format(AppString.statsFavoriteBikeSubtitle, [
              times,
              AppString.format(AppString.clubStatsCircuitsVisited, [stats.circuits.length]),
            ]);
    }

    return _buildCard(
      Column(
        children: <Widget>[
          _buildStatRow(
            icon: Icons.people,
            iconColor: Colors.amber[800]!,
            label: AppString.clubStatsMembers,
            value: members?.count.toString() ?? AppString.statsNoData,
            subtitle: members != null ? AppString.format(AppString.clubStatsMembersSubtitle, [members.year]) : null,
            chartExpanded: stats.membersPerYear.length >= 2 ? _showMembersChart : null,
            onToggleChart: () => setState(() => _showMembersChart = !_showMembersChart),
          ),
          _buildChart(
            _showMembersChart,
            EventsPerYearBarChart(
              entries: stats.membersPerYear,
              colors: <Color>[Colors.amber[800]!, Colors.yellow[600]!],
            ),
          ),
          _buildDivider(),
          _buildStatRow(
            icon: Icons.event,
            iconColor: Colors.red[600]!,
            label: AppString.clubStatsEvents,
            value: events.toString(),
            subtitle: stats.eventsPerYear.isNotEmpty
                ? AppString.format(AppString.clubStatsEventsSubtitle, [stats.eventsPerYear.first.year])
                : null,
            chartExpanded: stats.eventsPerYear.length >= 2 ? _showEventsChart : null,
            onToggleChart: () => setState(() => _showEventsChart = !_showEventsChart),
          ),
          _buildChart(
            _showEventsChart,
            EventsPerYearBarChart(entries: stats.eventsPerYear, colors: <Color>[Colors.red[700]!, Colors.orange[400]!]),
          ),
          _buildDivider(),
          _buildStatRow(
            icon: Icons.flag,
            iconColor: Colors.orange[700]!,
            label: AppString.statsTrackEventsCount,
            value: rides.toString(),
            subtitle: events > 0
                ? AppString.format(AppString.clubStatsRidesSubtitle, [(rides / events).round()])
                : null,
            chartExpanded: stats.ridesPerYear.length >= 2 ? _showRidesChart : null,
            onToggleChart: () => setState(() => _showRidesChart = !_showRidesChart),
          ),
          _buildChart(_showRidesChart, EventsPerYearBarChart(entries: stats.ridesPerYear)),
          _buildDivider(),
          _buildStatRow(
            icon: Icons.emoji_events,
            iconColor: Colors.amber[700]!,
            label: AppString.clubStatsFavoriteCircuit,
            value: favoriteCircuit?.name ?? AppString.statsNoData,
            subtitle: circuitSubtitle,
            chartExpanded: stats.circuits.length >= 2 ? _showCircuitsChart : null,
            onToggleChart: () => setState(() => _showCircuitsChart = !_showCircuitsChart),
          ),
          _buildChart(_showCircuitsChart, TrackUsageBarList(usages: stats.circuits)),
        ],
      ),
    );
  }

  /// The [chart] under a stat row, unfolded when [expanded].
  Widget _buildChart(bool expanded, Widget chart) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: expanded ? chart : const SizedBox.shrink(),
    );
  }

  /// A stat row, the one of the "My account" page: a tinted halo icon, a label and the value with an optional
  /// subtitle. When [chartExpanded] is given, the whole row toggles the chart under it and shows a chevron.
  Widget _buildStatRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    String? subtitle,
    bool? chartExpanded,
    required VoidCallback onToggleChart,
  }) {
    final Widget rowContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, color: iconColor.withValues(alpha: 0.15)),
            child: Icon(icon, color: iconColor, size: 20.0),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(label, style: TextStyle(color: Colors.black.withAlpha(180), fontSize: 13.0)),
                const SizedBox(height: 2.0),
                Text(
                  value,
                  style: TextStyle(color: Colors.black.withAlpha(220), fontSize: 15.0, fontWeight: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2.0),
                  Text(subtitle, style: TextStyle(color: Colors.black.withAlpha(120), fontSize: 11.0)),
                ],
              ],
            ),
          ),
          if (chartExpanded != null) ...[
            const SizedBox(width: 8.0),
            Tooltip(
              message: chartExpanded ? AppString.hideChart : AppString.showChart,
              child: AnimatedRotation(
                turns: chartExpanded ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: Icon(Icons.expand_more, size: 22.0, color: Colors.black.withValues(alpha: 0.45)),
              ),
            ),
          ],
        ],
      ),
    );
    return chartExpanded != null ? InkWell(onTap: onToggleChart, child: rowContent) : rowContent;
  }

  @override
  Widget build(BuildContext context) {
    final ClubProvider clubProvider = Provider.of<ClubProvider>(context, listen: true);
    final bool isAdmin = Provider.of<LoginProvider>(context, listen: false).isAdmin;
    final Club? club = clubProvider.club;

    final List<Widget> actions = <Widget>[
      if (isAdmin && club != null)
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.white),
          tooltip: AppString.clubEdit,
          onPressed: () => _edit(context),
        ),
    ];

    return Scaffold(
      body: Container(
        decoration: CustomDecorations.mainContent,
        child: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) => <Widget>[
            // the pinned part of the header is reported to the tabs, so their content starts below it
            SliverOverlapAbsorber(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
              sliver: _buildAppBar(club, innerBoxIsScrolled, actions),
            ),
          ],
          body: TabBarView(
            controller: _tabController,
            children: <Widget>[
              _buildTab('history', clubProvider, (club) => _buildDescriptionCard(context, club, isAdmin)),
              _buildTab('orgChart', clubProvider, (club) => _buildOrgChartCard(context, club.board, isAdmin)),
              _buildTab('statistics', clubProvider, (club) => _buildStatsCard(club.stats)),
            ],
          ),
        ),
      ),
    );
  }
}
