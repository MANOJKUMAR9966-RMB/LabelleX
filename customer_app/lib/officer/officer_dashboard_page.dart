import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'officer_alerts_page.dart';
import 'officer_analytics_page.dart';
import 'officer_assignments_page.dart';
import 'officer_case_detail_page.dart';
import 'officer_cases_page.dart';
import 'officer_escalations_page.dart';
import 'officer_profile_page.dart';
import 'officer_reports_page.dart';

const Color primaryColor = Color(0xFF176B87);
const Color backgroundColor = Color(0xFFF5F9FB);
const Color darkTextColor = Color(0xFF163746);
const Color secondaryTextColor = Color(0xFF6B7B84);
const Color borderColor = Color(0xFFE0E9EC);
const Color compliantColor = Color(0xFF3F8F5A);
const Color nonCompliantColor = Color(0xFFD9534F);
const Color reviewColor = Color(0xFFE0A44C);

class OfficerDashboardPage extends StatefulWidget {
  const OfficerDashboardPage({
    super.key,
  });

  @override
  State<OfficerDashboardPage> createState() =>
      _OfficerDashboardPageState();
}

class _OfficerDashboardPageState
    extends State<OfficerDashboardPage> {
  int _selectedIndex = 0;

  DateTimeRange? _selectedDateRange;

  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color secondaryTextColor =
      Color(0xFF6B7B84);

  static const Color borderColor =
      Color(0xFFE0E9EC);

  static const List<String> _trendLabels =
      <String>[
    'Sep 4',
    'Sep 5',
    'Sep 6',
    'Sep 7',
    'Sep 8',
    'Sep 9',
    'Sep 10',
  ];

  static const List<int> _compliantTrend =
      <int>[
    21,
    28,
    26,
    34,
    31,
    37,
    41,
  ];

  static const List<int>
      _nonCompliantTrend =
      <int>[
    7,
    8,
    6,
    11,
    9,
    8,
    10,
  ];

  static const List<int> _reviewTrend =
      <int>[
    6,
    5,
    8,
    7,
    9,
    6,
    7,
  ];

  static const List<_ViolationCategoryData>
      _violationCategories =
      <_ViolationCategoryData>[
    _ViolationCategoryData(
      name: 'Food Products',
      value: 42,
    ),
    _ViolationCategoryData(
      name: 'Cosmetics',
      value: 24,
    ),
    _ViolationCategoryData(
      name: 'Household Items',
      value: 17,
    ),
    _ViolationCategoryData(
      name: 'Electronics',
      value: 10,
    ),
    _ViolationCategoryData(
      name: 'Other',
      value: 7,
    ),
  ];

  static const List<_InspectionRowData>
      _recentInspections =
      <_InspectionRowData>[
    _InspectionRowData(
      caseId: 'MTR-260905-001',
      product: 'Packaged Rice',
      manufacturer: 'Sri Lakshmi Foods',
      status: 'REVIEW',
      date: '10 Sep 2026',
    ),
    _InspectionRowData(
      caseId: 'MTR-260904-014',
      product: 'Edible Oil',
      manufacturer: 'Bharat Edibles',
      status: 'NON-COMPLIANT',
      date: '10 Sep 2026',
    ),
    _InspectionRowData(
      caseId: 'MTR-260904-009',
      product: 'Packaged Flour',
      manufacturer: 'Annapurna Mills',
      status: 'REVIEW',
      date: '09 Sep 2026',
    ),
    _InspectionRowData(
      caseId: 'MTR-260903-021',
      product: 'Bottled Water',
      manufacturer: 'ClearSpring Beverages',
      status: 'COMPLIANT',
      date: '09 Sep 2026',
    ),
    _InspectionRowData(
      caseId: 'MTR-260903-017',
      product: 'Packaged Sugar',
      manufacturer: 'Coastal Sugar Co.',
      status: 'COMPLIANT',
      date: '08 Sep 2026',
    ),
  ];

  static const List<_LocationData>
      _locations =
      <_LocationData>[
    _LocationData(
      name: 'Visakhapatnam',
      latitude: 17.6868,
      longitude: 83.2185,
      inspections: 38,
      violations: 9,
    ),
    _LocationData(
      name: 'Anakapalle',
      latitude: 17.6914,
      longitude: 83.0034,
      inspections: 24,
      violations: 5,
    ),
    _LocationData(
      name: 'Gajuwaka',
      latitude: 17.7000,
      longitude: 83.2167,
      inspections: 21,
      violations: 7,
    ),
    _LocationData(
      name: 'Bheemunipatnam',
      latitude: 17.8906,
      longitude: 83.4528,
      inspections: 16,
      violations: 2,
    ),
  ];

  void _openCases() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OfficerCasesPage(
          onCaseSelected: _openCase,
        ),
      ),
    );
  }

  void _openCase(String caseId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OfficerCaseDetailPage(
          caseId: caseId,
        ),
      ),
    );
  }

  void _openAssignments() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const OfficerAssignmentsPage(),
      ),
    );
  }

  void _openEscalations() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const OfficerEscalationsPage(),
      ),
    );
  }

  void _openAnalytics() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const OfficerAnalyticsPage(),
      ),
    );
  }

  void _openReports() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const OfficerReportsPage(),
      ),
    );
  }

  void _openAlerts() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const OfficerAlertsPage(),
      ),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const OfficerProfilePage(),
      ),
    );
  }

  Future<void> _selectDateRange() async {
    final DateTime now = DateTime.now();

    final DateTimeRange initialRange =
        _selectedDateRange ??
            DateTimeRange(
              start: now.subtract(
                const Duration(days: 6),
              ),
              end: now,
            );

    final DateTimeRange? picked =
        await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      initialDateRange: initialRange,
      builder: (
        BuildContext context,
        Widget? child,
      ) {
        return Theme(
          data:
              Theme.of(context).copyWith(
            colorScheme:
                Theme.of(context)
                    .colorScheme
                    .copyWith(
              primary:
                  primaryColor,
              onPrimary:
                  Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null ||
        !mounted) {
      return;
    }

    setState(() {
      _selectedDateRange = picked;
    });
  }

  String _dateRangeLabel() {
    final DateTimeRange range =
        _selectedDateRange ??
            DateTimeRange(
              start: DateTime.now()
                  .subtract(
                const Duration(
                  days: 6,
                ),
              ),
              end: DateTime.now(),
            );

    return '${_formatDate(range.start)} - '
        '${_formatDate(range.end)}';
  }

  String _formatDate(
    DateTime date,
  ) {
    return '${_monthShort(date.month)} '
        '${date.day}, ${date.year}';
  }

  String _monthShort(
    int month,
  ) {
    const List<String> months =
        <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }

  Future<void> _refreshDashboard() async {
    await Future<void>.delayed(
      const Duration(
        milliseconds: 450,
      ),
    );

    if (!mounted) {
      return;
    }

    setState(() {});
  }

  void _handleNavigation(
    int index,
  ) {
    if (index == 0) {
      setState(() {
        _selectedIndex = 0;
      });
      return;
    }

    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 1:
        _openCases();
        break;

      case 2:
        _openAlerts();
        break;

      case 3:
        _openProfile();
        break;
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          backgroundColor,
      appBar: AppBar(
        backgroundColor:
            backgroundColor,
        foregroundColor:
            darkTextColor,
        elevation: 0,
        toolbarHeight: 74,
        titleSpacing: 20,
        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Authority Dashboard',
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.w900,
                color:
                    darkTextColor,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Monitor inspections, compliance status and enforcement activity.',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight:
                    FontWeight.w600,
                color:
                    secondaryTextColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed:
                _refreshDashboard,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Alerts',
            onPressed: _openAlerts,
            icon: const Icon(
              Icons.notifications_none_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: _openProfile,
            icon: const Icon(
              Icons.account_circle_outlined,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child:
            RefreshIndicator(
          onRefresh:
              _refreshDashboard,
          color: primaryColor,
          child:
              SingleChildScrollView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding:
                const EdgeInsets.fromLTRB(
              18,
              4,
              18,
              32,
            ),
            child:
                Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                _buildControlBar(),
                const SizedBox(
                  height: 18,
                ),
                _buildKpiGrid(),
                const SizedBox(
                  height: 22,
                ),
                _buildAnalyticsSection(),
                const SizedBox(
                  height: 22,
                ),
                _buildOperationsSection(),
                const SizedBox(
                  height: 22,
                ),
                _buildLocationsSection(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar:
          NavigationBar(
        selectedIndex:
            _selectedIndex,
        onDestinationSelected:
            _handleNavigation,
        backgroundColor:
            Colors.white,
        indicatorColor:
            const Color(0xFFDCEFF4),
        destinations:
            const [
          NavigationDestination(
            icon: Icon(
              Icons.dashboard_outlined,
            ),
            selectedIcon:
                Icon(
              Icons.dashboard_rounded,
            ),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.folder_open_outlined,
            ),
            selectedIcon:
                Icon(
              Icons.folder_rounded,
            ),
            label: 'Cases',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.notifications_none_rounded,
            ),
            selectedIcon:
                Icon(
              Icons.notifications_rounded,
            ),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.person_outline_rounded,
            ),
            selectedIcon:
                Icon(
              Icons.person_rounded,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildControlBar() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(14),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration:
                BoxDecoration(
              color:
                  const Color(0xFFEAF5F8),
              borderRadius:
                  BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons
                  .monitor_heart_outlined,
              color:
                  primaryColor,
              size: 22,
            ),
          ),
          const SizedBox(
            width: 11,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Supervisory monitoring',
                  style:
                      TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        darkTextColor,
                  ),
                ),
                const SizedBox(
                  height: 3,
                ),
                Text(
                  'Reporting period: '
                  '${_dateRangeLabel()}',
                  style:
                      const TextStyle(
                    fontSize: 10.5,
                    color:
                        secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed:
                _selectDateRange,
            icon: const Icon(
              Icons
                  .calendar_month_outlined,
              size: 17,
            ),
            label: const Text(
              'DATE RANGE',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
            style:
                OutlinedButton.styleFrom(
              foregroundColor:
                  primaryColor,
              side:
                  const BorderSide(
                color:
                    Color(0xFFBDD5DE),
              ),
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 10,
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  11,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiGrid() {
    return LayoutBuilder(
      builder: (
        BuildContext context,
        BoxConstraints constraints,
      ) {
        final bool wide =
            constraints.maxWidth >= 760;

        final List<Widget> cards =
            <Widget>[
          _buildKpiCard(
            title:
                'TOTAL INSPECTIONS',
            value: '136',
            change: '+12.4%',
            subtitle:
                'vs last week',
            icon:
                Icons.fact_check_outlined,
            accent:
                primaryColor,
          ),
          _buildKpiCard(
            title:
                'COMPLIANT PRODUCTS',
            value: '94',
            change: '+8.1%',
            subtitle:
                'vs last week',
            icon:
                Icons.verified_outlined,
            accent:
                Colors.green,
          ),
          _buildKpiCard(
            title:
                'NON-COMPLIANT',
            value: '24',
            change: '-5.7%',
            subtitle:
                'vs last week',
            icon:
                Icons.gpp_bad_outlined,
            accent:
                Colors.red,
          ),
          _buildKpiCard(
            title:
                'PENDING REVIEW',
            value: '18',
            change: '+2.9%',
            subtitle:
                'vs last week',
            icon:
                Icons.rate_review_outlined,
            accent:
                Colors.orange,
          ),
        ];

        if (!wide) {
          return Column(
            children: [
              for (
                int i = 0;
                i < cards.length;
                i++
              ) ...[
                cards[i],
                if (i <
                    cards.length - 1)
                  const SizedBox(
                    height: 11,
                  ),
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            for (
              int i = 0;
              i < cards.length;
              i++
            ) ...[
              Expanded(
                child: cards[i],
              ),
              if (i <
                  cards.length - 1)
                const SizedBox(
                  width: 11,
                ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String change,
    required String subtitle,
    required IconData icon,
    required Color accent,
  }) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(16),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration:
                    BoxDecoration(
                  color:
                      accent.withValues(
                    alpha: 0.08,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    11,
                  ),
                ),
                child:
                    Icon(
                  icon,
                  size: 21,
                  color: accent,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 4,
                ),
                decoration:
                    BoxDecoration(
                  color:
                      accent.withValues(
                    alpha: 0.07,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    999,
                  ),
                ),
                child: Text(
                  change,
                  style:
                      TextStyle(
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w900,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),
          Text(
            value,
            style:
                const TextStyle(
              fontSize: 29,
              fontWeight:
                  FontWeight.w900,
              color:
                  darkTextColor,
            ),
          ),
          const SizedBox(
            height: 4,
          ),
          Text(
            title,
            style:
                const TextStyle(
              fontSize: 9.5,
              fontWeight:
                  FontWeight.w900,
              letterSpacing:
                  0.25,
              color:
                  secondaryTextColor,
            ),
          ),
          const SizedBox(
            height: 4,
          ),
          Text(
            subtitle,
            style:
                const TextStyle(
              fontSize: 9,
              color:
                  secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsSection() {
    return LayoutBuilder(
      builder: (
        BuildContext context,
        BoxConstraints constraints,
      ) {
        final bool wide =
            constraints.maxWidth >= 820;

        final Widget trend =
            _buildComplianceTrendCard();

        final Widget violations =
            _buildViolationCategoryCard();

        if (!wide) {
          return Column(
            children: [
              trend,
              const SizedBox(
                height: 14,
              ),
              violations,
            ],
          );
        }

        return Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: trend,
            ),
            const SizedBox(
              width: 14,
            ),
            Expanded(
              flex: 2,
              child: violations,
            ),
          ],
        );
      },
    );
  }

  Widget _dashboardCard({
    required Widget child,
    EdgeInsetsGeometry padding =
        const EdgeInsets.all(17),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(19),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: child,
    );
  }

  Widget _sectionHeader({
    required String title,
    required String subtitle,
    Widget? action,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    const TextStyle(
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      darkTextColor,
                ),
              ),
              const SizedBox(
                height: 3,
              ),
              Text(
                subtitle,
                style:
                    const TextStyle(
                  fontSize: 9.5,
                  height: 1.35,
                  color:
                      secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
        if (action != null)
          action,
      ],
    );
  }

  Widget _buildComplianceTrendCard() {
    return _dashboardCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            title:
                'Compliance Trend',
            subtitle:
                'Inspection outcomes during the selected monitoring period.',
            action:
                Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 6,
              ),
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFFF5F9FB,
                ),
                borderRadius:
                    BorderRadius.circular(
                  10,
                ),
                border:
                    Border.all(
                  color:
                      borderColor,
                ),
              ),
              child: const Text(
                'LAST 7 DAYS',
                style:
                    TextStyle(
                  fontSize: 8,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      primaryColor,
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 17,
          ),
          Row(
            children: [
              _legendDot(
                color:
                    Colors.green,
                label:
                    'Compliant',
              ),
              const SizedBox(
                width: 13,
              ),
              _legendDot(
                color:
                    Colors.red,
                label:
                    'Non-Compliant',
              ),
              const SizedBox(
                width: 13,
              ),
              _legendDot(
                color:
                    Colors.orange,
                label:
                    'Pending',
              ),
            ],
          ),
          const SizedBox(
            height: 17,
          ),
          SizedBox(
            height: 215,
            width: double.infinity,
            child:
                _ComplianceTrendChart(
              compliant:
                  _compliantTrend,
              nonCompliant:
                  _nonCompliantTrend,
              review:
                  _reviewTrend,
              labels:
                  _trendLabels,
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot({
    required Color color,
    required String label,
  }) {
    return Row(
      mainAxisSize:
          MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration:
              BoxDecoration(
            color: color,
            shape:
                BoxShape.circle,
          ),
        ),
        const SizedBox(
          width: 5,
        ),
        Text(
          label,
          style:
              const TextStyle(
            fontSize: 8.5,
            fontWeight:
                FontWeight.w700,
            color:
                secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildViolationCategoryCard() {
    final int total =
        _violationCategories
            .fold<int>(
      0,
      (
        int total,
        _ViolationCategoryData item,
      ) =>
          total + item.value,
    );

    return _dashboardCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            title:
                'Violations by Category',
            subtitle:
                'Distribution of recorded violations.',
          ),
          const SizedBox(
            height: 18,
          ),
          SizedBox(
            width: 190,
            height: 190,
            child:
                _ViolationDonutChart(
              categories:
                  _violationCategories,
              total: total,
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          for (
            int i = 0;
            i <
                _violationCategories.length;
            i++
          ) ...[
            _categoryLegendRow(
              item:
                  _violationCategories[i],
              total:
                  total,
              index: i,
            ),
            if (i <
                _violationCategories.length -
                    1)
              const SizedBox(
                height: 8,
              ),
          ],
        ],
      ),
    );
  }

  Widget _categoryLegendRow({
    required _ViolationCategoryData item,
    required int total,
    required int index,
  }) {
    final double percent =
        total == 0
            ? 0
            : item.value / total * 100;

    final List<Color> colors =
        <Color>[
      primaryColor,
      const Color(0xFF7B61A8),
      const Color(0xFFE0A44C),
      const Color(0xFF5D8A66),
      const Color(0xFF82909A),
    ];

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration:
              BoxDecoration(
            color:
                colors[index],
            shape:
                BoxShape.circle,
          ),
        ),
        const SizedBox(
          width: 8,
        ),
        Expanded(
          child: Text(
            item.name,
            style:
                const TextStyle(
              fontSize: 9.5,
              fontWeight:
                  FontWeight.w700,
              color:
                  darkTextColor,
            ),
          ),
        ),
        Text(
          '${percent.toStringAsFixed(0)}%',
          style:
              const TextStyle(
            fontSize: 9,
            fontWeight:
                FontWeight.w900,
            color:
                secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildOperationsSection() {
    return _dashboardCard(
      padding:
          const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            title:
                'Recent Inspections',
            subtitle:
                'Latest inspection activity requiring supervisory visibility.',
            action:
                TextButton(
              onPressed:
                  _openCases,
              child: const Text(
                'VIEW ALL',
                style:
                    TextStyle(
                  fontSize: 9,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      primaryColor,
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 14,
          ),
          LayoutBuilder(
            builder: (
              BuildContext context,
              BoxConstraints constraints,
            ) {
              final bool compact =
                  constraints.maxWidth < 700;

              if (compact) {
                return Column(
                  children: [
                    for (
                      int i = 0;
                      i <
                          _recentInspections
                              .length;
                      i++
                    ) ...[
                      _compactInspectionTile(
                        item:
                            _recentInspections[i],
                      ),
                      if (i <
                          _recentInspections
                                  .length -
                              1)
                        const SizedBox(
                          height: 8,
                        ),
                    ],
                  ],
                );
              }

              return _inspectionTable();
            },
          ),
        ],
      ),
    );
  }

  Widget _inspectionTable() {
    return Column(
      children: [
        Container(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          decoration:
              BoxDecoration(
            color:
                const Color(0xFFF8FAFB),
            borderRadius:
                BorderRadius.circular(
              11,
            ),
          ),
          child: const Row(
            children: [
              SizedBox(
                width: 112,
                child: Text(
                  'CASE ID',
                  style:
                      TextStyle(
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        secondaryTextColor,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'PRODUCT',
                  style:
                      TextStyle(
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        secondaryTextColor,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'MANUFACTURER',
                  style:
                      TextStyle(
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        secondaryTextColor,
                  ),
                ),
              ),
              SizedBox(
                width: 105,
                child: Text(
                  'STATUS',
                  style:
                      TextStyle(
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        secondaryTextColor,
                  ),
                ),
              ),
              SizedBox(
                width: 94,
                child: Text(
                  'SCAN DATE',
                  style:
                      TextStyle(
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        secondaryTextColor,
                  ),
                ),
              ),
              SizedBox(
                width: 50,
                child: Text(
                  'ACTION',
                  style:
                      TextStyle(
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        secondaryTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 4,
        ),
        for (
          int i = 0;
          i <
              _recentInspections.length;
          i++
        )
          _inspectionTableRow(
            item:
                _recentInspections[i],
            last:
                i ==
                    _recentInspections.length -
                        1,
          ),
      ],
    );
  }

  Widget _inspectionTableRow({
    required _InspectionRowData item,
    required bool last,
  }) {
    return InkWell(
      onTap: () =>
          _openCase(
        item.caseId,
      ),
      child: Container(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        decoration:
            BoxDecoration(
          border: last
              ? null
              : Border(
                  bottom:
                      BorderSide(
                    color:
                        borderColor,
                  ),
                ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 112,
              child: Text(
                item.caseId,
                style:
                    const TextStyle(
                  fontSize: 8.5,
                  fontWeight:
                      FontWeight.w800,
                  color:
                      secondaryTextColor,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                item.product,
                maxLines: 1,
                overflow:
                    TextOverflow.ellipsis,
                style:
                    const TextStyle(
                  fontSize: 9.5,
                  fontWeight:
                      FontWeight.w800,
                  color:
                      darkTextColor,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                item.manufacturer,
                maxLines: 1,
                overflow:
                    TextOverflow.ellipsis,
                style:
                    const TextStyle(
                  fontSize: 8.5,
                  color:
                      secondaryTextColor,
                ),
              ),
            ),
            SizedBox(
              width: 105,
              child:
                  _statusPill(
                item.status,
              ),
            ),
            SizedBox(
              width: 94,
              child: Text(
                item.date,
                style:
                    const TextStyle(
                  fontSize: 8.5,
                  color:
                      secondaryTextColor,
                ),
              ),
            ),
            SizedBox(
              width: 50,
              child:
                  IconButton(
                tooltip:
                    'View case',
                onPressed:
                    () =>
                        _openCase(
                  item.caseId,
                ),
                icon:
                    const Icon(
                  Icons
                      .arrow_forward_ios_rounded,
                  size: 13,
                  color:
                      primaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compactInspectionTile({
    required _InspectionRowData item,
  }) {
    return Material(
      color:
          const Color(0xFFF9FBFC),
      borderRadius:
          BorderRadius.circular(14),
      child: InkWell(
        onTap: () =>
            _openCase(
          item.caseId,
        ),
        borderRadius:
            BorderRadius.circular(14),
        child: Padding(
          padding:
              const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xFFEAF5F8,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    11,
                  ),
                ),
                child:
                    const Icon(
                  Icons
                      .inventory_2_outlined,
                  size: 19,
                  color:
                      primaryColor,
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      item.product,
                      style:
                          const TextStyle(
                        fontSize: 11,
                        fontWeight:
                            FontWeight.w900,
                        color:
                            darkTextColor,
                      ),
                    ),
                    const SizedBox(
                      height: 3,
                    ),
                    Text(
                      item.caseId,
                      style:
                          const TextStyle(
                        fontSize: 8,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            secondaryTextColor,
                      ),
                    ),
                    const SizedBox(
                      height: 3,
                    ),
                    Text(
                      item.manufacturer,
                      maxLines: 1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        fontSize: 8.5,
                        color:
                            secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                width: 7,
              ),
              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  _statusPill(
                    item.status,
                  ),
                  const SizedBox(
                    height: 6,
                  ),
                  Text(
                    item.date,
                    style:
                        const TextStyle(
                      fontSize: 8,
                      color:
                          secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusPill(
    String status,
  ) {
    final Color color =
        _statusColor(status);

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 5,
      ),
      decoration:
          BoxDecoration(
        color:
            color.withValues(
          alpha: 0.08,
        ),
        borderRadius:
            BorderRadius.circular(
          999,
        ),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow:
            TextOverflow.ellipsis,
        style:
            TextStyle(
          fontSize: 7,
          fontWeight:
              FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Color _statusColor(
    String status,
  ) {
    switch (status) {
      case 'COMPLIANT':
        return Colors.green;

      case 'NON-COMPLIANT':
        return Colors.red;

      case 'REVIEW':
        return Colors.orange;

      default:
        return primaryColor;
    }
  }

  Widget _buildLocationsSection() {
    return _dashboardCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            title:
                'Inspection Locations',
            subtitle:
                'Operational distribution of inspection activity across monitored locations.',
            action:
                TextButton(
              onPressed:
                  _openAnalytics,
              child: const Text(
                'VIEW REGIONAL DATA',
                style:
                    TextStyle(
                  fontSize: 8.5,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      primaryColor,
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 15,
          ),
          LayoutBuilder(
            builder: (
              BuildContext context,
              BoxConstraints constraints,
            ) {
              final bool wide =
                  constraints.maxWidth >=
                      760;

              final Widget map =
                  _buildMapPanel();

              final Widget locations =
                  _buildLocationList();

              if (!wide) {
                return Column(
                  children: [
                    map,
                    const SizedBox(
                      height: 14,
                    ),
                    locations,
                  ],
                );
              }

              return Row(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Expanded(
                    flex: 3,
                    child: map,
                  ),
                  const SizedBox(
                    width: 14,
                  ),
                  Expanded(
                    flex: 2,
                    child:
                        locations,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMapPanel() {
    return Container(
      height: 310,
      width: double.infinity,
      decoration:
          BoxDecoration(
        color:
            const Color(0xFFEFF5F7),
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child:
                CustomPaint(
              painter:
                  _MapBackgroundPainter(),
            ),
          ),
          for (
            final _LocationData location
            in _locations
          )
            _buildMapMarker(
              location,
            ),
          Positioned(
            left: 12,
            bottom: 12,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 7,
              ),
              decoration:
                  BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(
                  9,
                ),
                border:
                    Border.all(
                  color:
                      borderColor,
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons
                        .location_on_rounded,
                    size: 15,
                    color:
                        primaryColor,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Text(
                    'Inspection coverage',
                    style:
                        TextStyle(
                      fontSize: 8,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          darkTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapMarker(
    _LocationData location,
  ) {
    final double left =
        ((location.longitude - 82.95) /
                0.55)
            .clamp(0.08, 0.88) *
        100;

    final double top =
        ((18.02 - location.latitude) /
                0.46)
            .clamp(0.08, 0.84) *
        100;

    final Color color =
        location.violations >= 7
            ? Colors.red
            : location.violations >=
                    4
                ? Colors.orange
                : Colors.green;

    return Positioned(
      left: left + 8,
      top: top + 5,
      child: Column(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration:
                BoxDecoration(
              color:
                  color.withValues(
                alpha: 0.14,
              ),
              shape:
                  BoxShape.circle,
            ),
            child: Container(
              margin:
                  const EdgeInsets.all(
                7,
              ),
              decoration:
                  BoxDecoration(
                color: color,
                shape:
                    BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color
                        .withValues(
                      alpha: 0.24,
                    ),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 3,
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 3,
            ),
            decoration:
                BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(
                6,
              ),
              border:
                  Border.all(
                color:
                    borderColor,
              ),
            ),
            child: Text(
              location.name,
              style:
                  const TextStyle(
                fontSize: 6.5,
                fontWeight:
                    FontWeight.w800,
                color:
                    darkTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationList() {
    return Container(
      padding:
          const EdgeInsets.all(14),
      decoration:
          BoxDecoration(
        color:
            const Color(0xFFF9FBFC),
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        children: [
          for (
            int i = 0;
            i < _locations.length;
            i++
          ) ...[
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration:
                      BoxDecoration(
                    color:
                        _locationStatusColor(
                      _locations[i],
                    ),
                    shape:
                        BoxShape.circle,
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                Expanded(
                  child: Text(
                    _locations[i].name,
                    style:
                        const TextStyle(
                      fontSize: 10,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          darkTextColor,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${_locations[i].inspections} inspections',
                      style:
                          const TextStyle(
                        fontSize: 8,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            secondaryTextColor,
                      ),
                    ),
                    const SizedBox(
                      height: 2,
                    ),
                    Text(
                      '${_locations[i].violations} violations',
                      style:
                          TextStyle(
                        fontSize: 8,
                        fontWeight:
                            FontWeight.w900,
                        color:
                            _locationStatusColor(
                          _locations[i],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (i <
                _locations.length -
                    1)
              Padding(
                padding:
                    const EdgeInsets.symmetric(
                  vertical: 11,
                ),
                child:
                    Divider(
                  height: 1,
                  color:
                      borderColor,
                ),
              ),
          ],
          const SizedBox(
            height: 5,
          ),
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.all(10),
            decoration:
                BoxDecoration(
              color:
                  const Color(0xFFEAF5F8),
              borderRadius:
                  BorderRadius.circular(
                11,
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons
                      .info_outline_rounded,
                  size: 15,
                  color:
                      primaryColor,
                ),
                SizedBox(
                  width: 7,
                ),
                Expanded(
                  child: Text(
                    'Regional values are prototype dashboard data and will be connected to live inspection records in the backend phase.',
                    style:
                        TextStyle(
                      fontSize: 8,
                      height: 1.4,
                      color:
                          Color(
                        0xFF52666E,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _locationStatusColor(
    _LocationData location,
  ) {
    if (location.violations >= 7) {
      return Colors.red;
    }

    if (location.violations >= 4) {
      return Colors.orange;
    }

    return Colors.green;
  }
}

class _ComplianceTrendChart
    extends StatelessWidget {
  const _ComplianceTrendChart({
    required this.compliant,
    required this.nonCompliant,
    required this.review,
    required this.labels,
  });

  final List<int> compliant;
  final List<int> nonCompliant;
  final List<int> review;
  final List<String> labels;

  @override
  Widget build(
    BuildContext context,
  ) {
    return CustomPaint(
      painter:
          _ComplianceTrendPainter(
        compliant: compliant,
        nonCompliant:
            nonCompliant,
        review: review,
        labels: labels,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ComplianceTrendPainter
    extends CustomPainter {
  _ComplianceTrendPainter({
    required this.compliant,
    required this.nonCompliant,
    required this.review,
    required this.labels,
  });

  final List<int> compliant;
  final List<int> nonCompliant;
  final List<int> review;
  final List<String> labels;

  static const Color gridColor =
      Color(0xFFE8EEF1);

  static const Color compliantColor =
      Colors.green;

  static const Color nonCompliantColor =
      Colors.red;

  static const Color reviewColor =
      Colors.orange;

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final Paint gridPaint =
        Paint()
          ..color = gridColor
          ..strokeWidth = 1;

    final double chartLeft = 34;
    final double chartRight =
        size.width - 12;
    final double chartTop = 12;
    final double chartBottom =
        size.height - 28;

    final double chartWidth =
        chartRight - chartLeft;
    final double chartHeight =
        chartBottom - chartTop;

    const int maxValue = 50;
    const int gridSteps = 5;

    for (
      int i = 0;
      i <= gridSteps;
      i++
    ) {
      final double y =
          chartBottom -
              (chartHeight *
                  i /
                  gridSteps);

      canvas.drawLine(
        Offset(
          chartLeft,
          y,
        ),
        Offset(
          chartRight,
          y,
        ),
        gridPaint,
      );

      _drawLabel(
        canvas,
        '${
          (maxValue *
                  i /
                  gridSteps)
              .round()
        }',
        Offset(
          0,
          y - 5,
        ),
      );
    }

    for (
      int i = 0;
      i < labels.length;
      i++
    ) {
      final double x =
          chartLeft +
              (chartWidth *
                  i /
                  (labels.length -
                      1));

      canvas.drawLine(
        Offset(
          x,
          chartBottom,
        ),
        Offset(
          x,
          chartBottom + 4,
        ),
        gridPaint,
      );

      _drawBottomLabel(
        canvas,
        labels[i],
        Offset(
          x,
          chartBottom + 8,
        ),
      );
    }

    _drawLine(
      canvas,
      compliant,
      chartLeft,
      chartTop,
      chartWidth,
      chartHeight,
      maxValue,
      compliantColor,
    );

    _drawLine(
      canvas,
      nonCompliant,
      chartLeft,
      chartTop,
      chartWidth,
      chartHeight,
      maxValue,
      nonCompliantColor,
    );

    _drawLine(
      canvas,
      review,
      chartLeft,
      chartTop,
      chartWidth,
      chartHeight,
      maxValue,
      reviewColor,
    );
  }

  void _drawLine(
    Canvas canvas,
    List<int> values,
    double left,
    double top,
    double width,
    double height,
    int maxValue,
    Color color,
  ) {
    final Paint linePaint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap =
              StrokeCap.round
          ..strokeJoin =
              StrokeJoin.round;

    final Path path =
        Path();

    for (
      int i = 0;
      i < values.length;
      i++
    ) {
      final double x =
          left +
              width *
                  i /
                  (values.length -
                      1);

      final double y =
          top +
              height *
                  (1 -
                      values[i] /
                          maxValue);

      if (i == 0) {
        path.moveTo(
          x,
          y,
        );
      } else {
        path.lineTo(
          x,
          y,
        );
      }
    }

    canvas.drawPath(
      path,
      linePaint,
    );

    final Paint pointPaint =
        Paint()
          ..color = color
          ..style =
              PaintingStyle.fill;

    for (
      int i = 0;
      i < values.length;
      i++
    ) {
      final double x =
          left +
              width *
                  i /
                  (values.length -
                      1);

      final double y =
          top +
              height *
                  (1 -
                      values[i] /
                          maxValue);

      canvas.drawCircle(
        Offset(
          x,
          y,
        ),
        3,
        pointPaint,
      );
    }
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset offset,
  ) {
    final TextPainter painter =
        TextPainter(
      text:
          TextSpan(
        text: text,
        style:
            const TextStyle(
          fontSize: 7,
          color:
              Color(0xFF85939A),
        ),
      ),
      textDirection:
          TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      offset,
    );
  }

  void _drawBottomLabel(
    Canvas canvas,
    String text,
    Offset center,
  ) {
    final TextPainter painter =
        TextPainter(
      text:
          TextSpan(
        text: text,
        style:
            const TextStyle(
          fontSize: 7,
          color:
              Color(0xFF85939A),
        ),
      ),
      textDirection:
          TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      Offset(
        center.dx -
            painter.width / 2,
        center.dy,
      ),
    );
  }

  @override
  bool shouldRepaint(
    covariant _ComplianceTrendPainter oldDelegate,
  ) {
    return oldDelegate.compliant !=
            compliant ||
        oldDelegate.nonCompliant !=
            nonCompliant ||
        oldDelegate.review != review;
  }
}

class _ViolationDonutChart
    extends StatelessWidget {
  const _ViolationDonutChart({
    required this.categories,
    required this.total,
  });

  final List<_ViolationCategoryData>
      categories;
  final int total;

  @override
  Widget build(
    BuildContext context,
  ) {
    return CustomPaint(
      painter:
          _ViolationDonutPainter(
        categories: categories,
        total: total,
      ),
      child: Center(
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Text(
              '$total',
              style:
                  const TextStyle(
                fontSize: 27,
                fontWeight:
                    FontWeight.w900,
                color:
                    Color(0xFF163746),
              ),
            ),
            const Text(
              'Violations',
              style:
                  TextStyle(
                fontSize: 8,
                fontWeight:
                    FontWeight.w700,
                color:
                    Color(0xFF6B7B84),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViolationDonutPainter
    extends CustomPainter {
  _ViolationDonutPainter({
    required this.categories,
    required this.total,
  });

  final List<_ViolationCategoryData>
      categories;

  final int total;

  static const List<Color>
      colors =
      <Color>[
    Color(0xFF176B87),
    Color(0xFF7B61A8),
    Color(0xFFE0A44C),
    Color(0xFF5D8A66),
    Color(0xFF82909A),
  ];

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final double strokeWidth =
        20;

    final Rect rect =
        Rect.fromLTWH(
      strokeWidth,
      strokeWidth,
      size.width -
          strokeWidth * 2,
      size.height -
          strokeWidth * 2,
    );

    final Paint paint =
        Paint()
          ..style =
              PaintingStyle.stroke
          ..strokeWidth =
              strokeWidth
          ..strokeCap =
              StrokeCap.butt;

    double startAngle =
        -math.pi / 2;

    for (
      int i = 0;
      i < categories.length;
      i++
    ) {
      final double sweep =
          total == 0
              ? 0
              : 2 *
                  math.pi *
                  categories[i].value /
                  total;

      paint.color =
          colors[i];

      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        paint,
      );

      startAngle += sweep;
    }

    final Paint innerPaint =
        Paint()
          ..color =
              Colors.white
          ..style =
              PaintingStyle.fill;

    final Offset center =
        Offset(
      size.width / 2,
      size.height / 2,
    );

    canvas.drawCircle(
      center,
      (size.width -
              strokeWidth * 2) /
          2 -
          strokeWidth / 2,
      innerPaint,
    );
  }

  @override
  bool shouldRepaint(
    covariant _ViolationDonutPainter oldDelegate,
  ) {
    return oldDelegate.total !=
        total;
  }
}

class _MapBackgroundPainter
    extends CustomPainter {
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final Paint fillPaint =
        Paint()
          ..color =
              const Color(0xFFEFF5F7);

    canvas.drawRect(
      Offset.zero &
          size,
      fillPaint,
    );

    final Paint gridPaint =
        Paint()
          ..color =
              const Color(0xFFDDE8EB)
          ..strokeWidth = 1;

    const double grid = 30;

    for (
      double x = 0;
      x < size.width;
      x += grid
    ) {
      canvas.drawLine(
        Offset(
          x,
          0,
        ),
        Offset(
          x,
          size.height,
        ),
        gridPaint,
      );
    }

    for (
      double y = 0;
      y < size.height;
      y += grid
    ) {
      canvas.drawLine(
        Offset(
          0,
          y,
        ),
        Offset(
          size.width,
          y,
        ),
        gridPaint,
      );
    }

    final Paint roadPaint =
        Paint()
          ..color =
              const Color(
            0xFFC8D8DD,
          )
          ..strokeWidth = 5
          ..style =
              PaintingStyle.stroke;

    final Path road1 =
        Path()
          ..moveTo(
            size.width * 0.05,
            size.height * 0.72,
          )
          ..quadraticBezierTo(
            size.width * 0.32,
            size.height * 0.40,
            size.width * 0.84,
            size.height * 0.20,
          );

    final Path road2 =
        Path()
          ..moveTo(
            size.width * 0.22,
            size.height * 0.05,
          )
          ..quadraticBezierTo(
            size.width * 0.48,
            size.height * 0.45,
            size.width * 0.89,
            size.height * 0.76,
          );

    canvas.drawPath(
      road1,
      roadPaint,
    );

    canvas.drawPath(
      road2,
      roadPaint,
    );

    final Paint districtPaint =
        Paint()
          ..color =
              const Color(0xFFD6E4E8)
          ..style =
              PaintingStyle.stroke
          ..strokeWidth = 1.2;

    final Rect district1 =
        Rect.fromCenter(
      center:
          Offset(
        size.width * 0.31,
        size.height * 0.28,
      ),
      width:
          size.width * 0.34,
      height:
          size.height * 0.27,
    );

    final Rect district2 =
        Rect.fromCenter(
      center:
          Offset(
        size.width * 0.69,
        size.height * 0.54,
      ),
      width:
          size.width * 0.32,
      height:
          size.height * 0.30,
    );

    canvas.drawRect(
      district1,
      districtPaint,
    );

    canvas.drawRect(
      district2,
      districtPaint,
    );
  }

  @override
  bool shouldRepaint(
    covariant _MapBackgroundPainter oldDelegate,
  ) {
    return false;
  }
}

class _ViolationCategoryData {
  const _ViolationCategoryData({
    required this.name,
    required this.value,
  });

  final String name;
  final int value;
}

class _InspectionRowData {
  const _InspectionRowData({
    required this.caseId,
    required this.product,
    required this.manufacturer,
    required this.status,
    required this.date,
  });

  final String caseId;
  final String product;
  final String manufacturer;
  final String status;
  final String date;
}

class _LocationData {
  const _LocationData({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.inspections,
    required this.violations,
  });

  final String name;
  final double latitude;
  final double longitude;
  final int inspections;
  final int violations;
}