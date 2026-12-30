import 'package:flutter/material.dart';

class OfficerReportsPage extends StatefulWidget {
  const OfficerReportsPage({
    super.key,
  });

  @override
  State<OfficerReportsPage> createState() =>
      _OfficerReportsPageState();
}

class _OfficerReportsPageState
    extends State<OfficerReportsPage> {
  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color secondaryTextColor =
      Color(0xFF6B7B84);

  String _selectedPeriod = 'CURRENT MONTH';

  final List<_OfficerReport> _reports = [
    _OfficerReport(
      title: 'Monthly Compliance Summary',
      description:
          'Overview of inspected cases, risk levels, findings and supervisory outcomes.',
      type: 'COMPLIANCE',
      date: '05 Sep 2026',
      status: 'READY',
      icon: Icons.fact_check_outlined,
    ),
    _OfficerReport(
      title: 'Inspector Performance Report',
      description:
          'Inspector workload, assignments, review turnaround and case resolution indicators.',
      type: 'PERFORMANCE',
      date: '04 Sep 2026',
      status: 'READY',
      icon: Icons.analytics_outlined,
    ),
    _OfficerReport(
      title: 'Escalation Summary',
      description:
          'Summary of escalated cases requiring supervisory review and intervention.',
      type: 'ESCALATION',
      date: '03 Sep 2026',
      status: 'READY',
      icon: Icons.trending_up_outlined,
    ),
    _OfficerReport(
      title: 'Evidence Review Report',
      description:
          'Evidence review status covering OCR, declarations, barcode signals and inspection records.',
      type: 'EVIDENCE',
      date: '02 Sep 2026',
      status: 'READY',
      icon: Icons.folder_open_outlined,
    ),
    _OfficerReport(
      title: 'Open Case Register',
      description:
          'Current register of active, pending and awaiting-evidence cases.',
      type: 'CASE REGISTER',
      date: '01 Sep 2026',
      status: 'READY',
      icon: Icons.assignment_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: darkTextColor,
        elevation: 0,
        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Reports',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Supervisory reporting centre',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            6,
            16,
            28,
          ),
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 14),
            _buildPeriodSelector(),
            const SizedBox(height: 14),
            _buildSummary(),
            const SizedBox(height: 14),
            _buildSectionTitle(),
            const SizedBox(height: 8),
            ..._reports.map(
              (report) => Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 10,
                ),
                child:
                    _buildReportCard(report),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.13,
              ),
              borderRadius:
                  BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.description_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Supervisory reports',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Review operational summaries and evidence-backed case reports.',
                  style: TextStyle(
                    fontSize: 9,
                    height: 1.4,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    const periods = [
      'CURRENT MONTH',
      'PREVIOUS MONTH',
      'LAST 90 DAYS',
    ];

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.date_range_outlined,
            size: 18,
            color: primaryColor,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Reporting period',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: darkTextColor,
              ),
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedPeriod,
              isDense: true,
              items: periods
                  .map(
                    (period) =>
                        DropdownMenuItem<String>(
                      value: period,
                      child: Text(
                        period,
                        style:
                            const TextStyle(
                          fontSize: 7.5,
                          fontWeight:
                              FontWeight.w800,
                          color:
                              darkTextColor,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  _selectedPeriod = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            value: '${_reports.length}',
            label: 'Reports',
            icon:
                Icons.description_outlined,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
            value: '128',
            label: 'Cases',
            icon:
                Icons.folder_copy_outlined,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
            value: '86',
            label: 'Resolved',
            icon:
                Icons.verified_outlined,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String value,
    required String label,
    required IconData icon,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 17,
            color: primaryColor,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: darkTextColor,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 7,
              fontWeight: FontWeight.w600,
              color: secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    return const Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'AVAILABLE REPORTS',
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.7,
            color: darkTextColor,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'Generated supervisory reports',
          style: TextStyle(
            fontSize: 7.5,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildReportCard(
    _OfficerReport report,
  ) {
    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(18),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(18),
        onTap: () {
          _showReportDetails(report);
        },
        child: Padding(
          padding:
              const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: primaryColor
                      .withValues(
                    alpha: 0.07,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
                child: Icon(
                  report.icon,
                  size: 21,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            report.title,
                            style:
                                const TextStyle(
                              fontSize: 11.5,
                              fontWeight:
                                  FontWeight.w900,
                              color:
                                  darkTextColor,
                            ),
                          ),
                        ),
                        _statusBadge(
                          report.status,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      report.description,
                      maxLines: 3,
                      overflow:
                          TextOverflow.ellipsis,
                      style:
                          const TextStyle(
                        fontSize: 9,
                        height: 1.4,
                        color:
                            secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _typeBadge(
                          report.type,
                        ),
                        const Spacer(),
                        Text(
                          report.date,
                          style:
                              const TextStyle(
                            fontSize: 7.5,
                            fontWeight:
                                FontWeight.w600,
                            color:
                                secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: secondaryTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(
    String status,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.green.withValues(
          alpha: 0.08,
        ),
        borderRadius:
            BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: const TextStyle(
          fontSize: 6,
          fontWeight: FontWeight.w900,
          color: Colors.green,
        ),
      ),
    );
  }

  Widget _typeBadge(
    String type,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: primaryColor.withValues(
          alpha: 0.07,
        ),
        borderRadius:
            BorderRadius.circular(999),
      ),
      child: Text(
        type,
        style: const TextStyle(
          fontSize: 6,
          fontWeight: FontWeight.w900,
          color: primaryColor,
        ),
      ),
    );
  }

  void _showReportDetails(
    _OfficerReport report,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.fromLTRB(
              20,
              6,
              20,
              24,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration:
                          BoxDecoration(
                        color: primaryColor
                            .withValues(
                          alpha: 0.07,
                        ),
                        borderRadius:
                            BorderRadius
                                .circular(
                          12,
                        ),
                      ),
                      child: Icon(
                        report.icon,
                        color:
                            primaryColor,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        report.title,
                        style:
                            const TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.w900,
                          color:
                              darkTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                _detailRow(
                  'Type',
                  report.type,
                ),
                _detailRow(
                  'Period',
                  _selectedPeriod,
                ),
                _detailRow(
                  'Generated',
                  report.date,
                ),
                _detailRow(
                  'Status',
                  report.status,
                ),
                const SizedBox(height: 7),
                Text(
                  report.description,
                  style:
                      const TextStyle(
                    fontSize: 9.5,
                    height: 1.45,
                    color:
                        secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(
                        sheetContext,
                      ).pop();

                      _showMessage(
                        '${report.title} selected for review.',
                      );
                    },
                    icon: const Icon(
                      Icons.visibility_outlined,
                      size: 17,
                    ),
                    label: const Text(
                      'VIEW REPORT',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(
    String label,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 9,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style:
                  const TextStyle(
                fontSize: 8,
                fontWeight:
                    FontWeight.w800,
                color:
                    secondaryTextColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style:
                  const TextStyle(
                fontSize: 9,
                fontWeight:
                    FontWeight.w800,
                color: darkTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
  }
}

class _OfficerReport {
  const _OfficerReport({
    required this.title,
    required this.description,
    required this.type,
    required this.date,
    required this.status,
    required this.icon,
  });

  final String title;
  final String description;
  final String type;
  final String date;
  final String status;
  final IconData icon;
}