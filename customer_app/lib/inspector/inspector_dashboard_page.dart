import 'package:flutter/material.dart';

import 'inspector_alerts_page.dart';
import 'inspector_case_detail_page.dart';
import 'inspector_cases_page.dart';
import 'inspector_evidence_page.dart';
import 'inspector_profile_page.dart';

const Color inspectorDashboardPrimaryColor =
    Color(0xFF176B87);

const Color inspectorDashboardBlueColor =
    Color(0xFF176B87);

const Color inspectorDashboardDarkTextColor =
    Color(0xFF163746);

const Color inspectorDashboardSecondaryTextColor =
    Color(0xFF6B7B84);

const Color inspectorDashboardBackgroundColor =
    Color(0xFFF5F9FB);

class InspectorDashboardPage extends StatefulWidget {
  const InspectorDashboardPage({
    super.key,
  });

  @override
  State<InspectorDashboardPage> createState() =>
      _InspectorDashboardPageState();
}

class _InspectorDashboardPageState
    extends State<InspectorDashboardPage> {
  int _selectedIndex = 0;

  static const String _demoCaseId =
      'MTR-260905-001';

  void _openCases() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectorCasesPage(
          onCaseSelected: _openCase,
        ),
      ),
    );
  }

  void _openCase(String caseId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectorCaseDetailPage(
          caseId: caseId,
        ),
      ),
    );
  }

  void _openEvidence() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const InspectorEvidencePage(
          caseId: _demoCaseId,
        ),
      ),
    );
  }

  void _openAlerts() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const InspectorAlertsPage(),
      ),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const InspectorProfilePage(),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            88,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 1:
        _openCases();
        break;
      case 2:
        _openEvidence();
        break;
      case 3:
        _showMessage(
          'Inspection reports are available from case evidence and inspection records.',
        );
        break;
      case 4:
        _openProfile();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          inspectorDashboardBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor:
            inspectorDashboardDarkTextColor,
        elevation: 0,
        surfaceTintColor: Colors.white,
        titleSpacing: 16,
        title: const Row(
          children: [
            _InspectorLogoMark(),
            SizedBox(width: 10),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Inspector Portal',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorDashboardDarkTextColor,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'LEGAL METROLOGY • FIELD INSPECTION',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color:
                        inspectorDashboardSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(
              right: 2,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  tooltip: 'Alerts',
                  onPressed: _openAlerts,
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    size: 23,
                  ),
                ),
                Positioned(
                  right: 9,
                  top: 7,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration:
                        const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 2),
          Padding(
            padding: const EdgeInsets.only(
              right: 14,
            ),
            child: InkWell(
              borderRadius:
                  BorderRadius.circular(999),
              onTap: _openProfile,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1F5),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        const Color(0xFFD7E4E9),
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color:
                      inspectorDashboardPrimaryColor,
                  size: 21,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            16,
            14,
            16,
            24,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildGreeting(),
              const SizedBox(height: 15),
              _buildKpiGrid(),
              const SizedBox(height: 20),
              _buildSectionHeader(
                title: 'Recent Cases',
                actionLabel: 'View All',
                onAction: _openCases,
              ),
              const SizedBox(height: 10),
              _buildRecentCases(),
              const SizedBox(height: 18),
              _buildInspectionWorkspace(),
              const SizedBox(height: 18),
              _buildLiveStatusCard(),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          _buildBottomNavigationBar(),
    );
  }

  Widget _buildGreeting() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        16,
        15,
        16,
        15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2EAEE),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4F7),
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.badge_outlined,
              color:
                  inspectorDashboardPrimaryColor,
              size: 25,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Good morning, Inspector',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorDashboardDarkTextColor,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Your assigned inspection workspace',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color:
                        inspectorDashboardSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F6EC),
              borderRadius:
                  BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 7,
                  color: Colors.green,
                ),
                SizedBox(width: 5),
                Text(
                  'ACTIVE',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.green,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.52,
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      children: [
        _kpiCard(
          value: '12',
          label: 'Assigned Cases',
          icon: Icons.folder_special_outlined,
          backgroundColor:
              const Color(0xFFE8F4FC),
          iconBackgroundColor:
              const Color(0xFFD6ECFA),
          iconColor:
              const Color(0xFF1976D2),
          onTap: _openCases,
        ),
        _kpiCard(
          value: '08',
          label: 'Pending Review',
          icon: Icons.assignment_late_outlined,
          backgroundColor:
              const Color(0xFFFFF6E5),
          iconBackgroundColor:
              const Color(0xFFFFEBC4),
          iconColor:
              const Color(0xFFE99A00),
          onTap: _openCases,
        ),
        _kpiCard(
          value: '26',
          label: 'Inspections Done',
          icon: Icons.assignment_turned_in_outlined,
          backgroundColor:
              const Color(0xFFE8F8EE),
          iconBackgroundColor:
              const Color(0xFFD4F0DF),
          iconColor:
              const Color(0xFF1D8A4B),
          onTap: _openCases,
        ),
        _kpiCard(
          value: '03',
          label: 'Flagged Products',
          icon: Icons.gpp_bad_outlined,
          backgroundColor:
              const Color(0xFFFFEBEB),
          iconBackgroundColor:
              const Color(0xFFFFD8D8),
          iconColor:
              const Color(0xFFE53935),
          onTap: _openAlerts,
        ),
      ],
    );
  }

  Widget _kpiCard({
    required String value,
    required String label,
    required IconData icon,
    required Color backgroundColor,
    required Color iconBackgroundColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius:
          BorderRadius.circular(16),
      onTap: onTap,
      child: Ink(
        padding:
            const EdgeInsets.fromLTRB(
          12,
          12,
          12,
          11,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius:
              BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBackgroundColor,
                borderRadius:
                    BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                size: 23,
                color: iconColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight:
                          FontWeight.w900,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 2,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 8.8,
                      height: 1.2,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          inspectorDashboardDarkTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color:
                  inspectorDashboardDarkTextColor,
            ),
          ),
        ),
        if (actionLabel != null &&
            onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 4,
              ),
              tapTargetSize:
                  MaterialTapTargetSize
                      .shrinkWrap,
              foregroundColor:
                  const Color(0xFF176B87),
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(
                fontSize: 10,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRecentCases() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE1E9ED),
        ),
      ),
      child: Column(
        children: [
          _recentCaseTile(
            caseId: 'LM-2026-00123',
            product: 'XYZ Cooking Oil',
            status: 'Non-Compliant',
            statusColor:
                const Color(0xFFE53935),
            statusBackground:
                const Color(0xFFFFE7E7),
            productColor:
                const Color(0xFFF4C35B),
            caseIdValue:
                'MTR-260905-001',
            onTap: () => _openCase(
              'MTR-260905-001',
            ),
          ),
          const _CaseDivider(),
          _recentCaseTile(
            caseId: 'LM-2026-00122',
            product: 'ABC Atta',
            status: 'Under Review',
            statusColor:
                const Color(0xFFE38B00),
            statusBackground:
                const Color(0xFFFFF0D8),
            productColor:
                const Color(0xFFE0B573),
            caseIdValue:
                'MTR-260905-005',
            onTap: () => _openCase(
              'MTR-260905-005',
            ),
          ),
          const _CaseDivider(),
          _recentCaseTile(
            caseId: 'LM-2026-00121',
            product: 'DEF Rice',
            status: 'Compliant',
            statusColor:
                const Color(0xFF1F8A4D),
            statusBackground:
                const Color(0xFFE5F6EB),
            productColor:
                const Color(0xFFB7D7A8),
            caseIdValue:
                'MTR-260904-009',
            onTap: () => _openCase(
              'MTR-260904-009',
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentCaseTile({
    required String caseId,
    required String product,
    required String status,
    required Color statusColor,
    required Color statusBackground,
    required Color productColor,
    required String caseIdValue,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            11,
            10,
            8,
            10,
          ),
          child: Row(
            children: [
              _ProductMarker(
                color: productColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      caseId,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight:
                            FontWeight.w900,
                        color:
                            inspectorDashboardDarkTextColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      product,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            inspectorDashboardSecondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      caseIdValue,
                      style: const TextStyle(
                        fontSize: 7.5,
                        fontWeight:
                            FontWeight.w600,
                        color:
                            Color(0xFFA0ADB3),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusBackground,
                    borderRadius:
                        BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 7.5,
                      fontWeight:
                          FontWeight.w900,
                      color: statusColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color:
                    inspectorDashboardSecondaryTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInspectionWorkspace() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE1E9ED),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4F7),
                  borderRadius:
                      BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  color:
                      inspectorDashboardPrimaryColor,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inspection Workspace',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.w900,
                        color:
                            inspectorDashboardDarkTextColor,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Continue an assigned inspection',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight:
                            FontWeight.w600,
                        color:
                            inspectorDashboardSecondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Open cases',
                onPressed: _openCases,
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 19,
                ),
                color:
                    inspectorDashboardPrimaryColor,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _workspaceAction(
                  icon:
                      Icons.folder_open_outlined,
                  title: 'Case Queue',
                  subtitle:
                      'Assigned cases',
                  onTap: _openCases,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _workspaceAction(
                  icon:
                      Icons.document_scanner_outlined,
                  title: 'Evidence',
                  subtitle:
                      'Review evidence',
                  onTap: _openEvidence,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _workspaceAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius:
          BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
              inspectorDashboardBackgroundColor,
          borderRadius:
              BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color:
                    inspectorDashboardPrimaryColor
                        .withValues(
                  alpha: 0.08,
                ),
                borderRadius:
                    BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 18,
                color:
                    inspectorDashboardPrimaryColor,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight:
                          FontWeight.w900,
                      color:
                          inspectorDashboardDarkTextColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 7.5,
                      fontWeight:
                          FontWeight.w600,
                      color:
                          inspectorDashboardSecondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        14,
        13,
        14,
        13,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FA),
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFD9E9EF),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.sync_rounded,
              color:
                  inspectorDashboardPrimaryColor,
              size: 19,
            ),
          ),
          const SizedBox(width: 9),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Inspection status',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        inspectorDashboardDarkTextColor,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Case activity and inspection outcomes are intended to stay synchronized with the shared case repository.',
                  style: TextStyle(
                    fontSize: 8.5,
                    height: 1.35,
                    fontWeight:
                        FontWeight.w600,
                    color:
                        inspectorDashboardSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomAppBar(
      color: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 10,
      height: 72,
      shape: const CircularNotchedRectangle(),
      notchMargin: 7,
      child: Row(
        children: [
          Expanded(
            child: _bottomNavItem(
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              label: 'Home',
              index: 0,
            ),
          ),
          Expanded(
            child: _bottomNavItem(
              icon: Icons.folder_outlined,
              selectedIcon: Icons.folder_rounded,
              label: 'Cases',
              index: 1,
            ),
          ),
          const SizedBox(width: 56),
          Expanded(
            child: _bottomNavItem(
              icon: Icons.receipt_long_outlined,
              selectedIcon:
                  Icons.receipt_long_rounded,
              label: 'Reports',
              index: 3,
            ),
          ),
          Expanded(
            child: _bottomNavItem(
              icon: Icons.person_outline_rounded,
              selectedIcon: Icons.person_rounded,
              label: 'Profile',
              index: 4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    final bool selected =
        _selectedIndex == index;

    return InkWell(
      onTap: () => _onNavigationTap(index),
      borderRadius:
          BorderRadius.circular(14),
      child: SizedBox(
        height: 62,
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              selected ? selectedIcon : icon,
              size: 22,
              color: selected
                  ? inspectorDashboardPrimaryColor
                  : inspectorDashboardSecondaryTextColor,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: selected
                    ? FontWeight.w900
                    : FontWeight.w700,
                color: selected
                    ? inspectorDashboardPrimaryColor
                    : inspectorDashboardSecondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InspectorLogoMark extends StatelessWidget {
  const _InspectorLogoMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4F7),
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFD8E8ED),
        ),
      ),
      child: const Icon(
        Icons.account_balance_outlined,
        color: inspectorDashboardPrimaryColor,
        size: 23,
      ),
    );
  }
}

class _ProductMarker extends StatelessWidget {
  const _ProductMarker({
    required this.color,
  });

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 39,
      height: 43,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.23),
        borderRadius:
            BorderRadius.circular(11),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
        ),
      ),
      child: Icon(
        Icons.inventory_2_outlined,
        color: color,
        size: 21,
      ),
    );
  }
}

class _CaseDivider extends StatelessWidget {
  const _CaseDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(
        left: 59,
        right: 10,
      ),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFEAF0F3),
      ),
    );
  }
}