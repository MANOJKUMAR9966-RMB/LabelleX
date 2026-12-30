import 'package:flutter/material.dart';

const Color inspectorAlertsPrimaryColor =
    Color(0xFF176B87);

const Color inspectorAlertsDarkTextColor =
    Color(0xFF163746);

const Color inspectorAlertsSecondaryTextColor =
    Color(0xFF6B7B84);

const Color inspectorAlertsBackgroundColor =
    Color(0xFFF5F9FB);

class InspectorAlertsPage extends StatefulWidget {
  const InspectorAlertsPage({
    super.key,
  });

  @override
  State<InspectorAlertsPage> createState() =>
      _InspectorAlertsPageState();
}

class _InspectorAlertsPageState
    extends State<InspectorAlertsPage> {
  String _selectedFilter = 'ALL';

  final List<_InspectorAlert> _alerts = const [
    _InspectorAlert(
      id: 'ALT-001',
      title: 'High-risk case requires review',
      message:
          'Case MTR-260905-001 has been flagged for inspector review.',
      time: '5 min ago',
      type: 'HIGH',
      category: 'CASE',
      icon: Icons.priority_high_rounded,
    ),
    _InspectorAlert(
      id: 'ALT-002',
      title: 'Supervisory escalation',
      message:
          'Case MTR-260905-005 has been moved to supervisory review.',
      time: '18 min ago',
      type: 'ESCALATION',
      category: 'CASE',
      icon: Icons.escalator_warning_outlined,
    ),
    _InspectorAlert(
      id: 'ALT-003',
      title: 'Evidence review pending',
      message:
          'Additional evidence may be required before Case MTR-260905-003 can be closed.',
      time: '31 min ago',
      type: 'REVIEW',
      category: 'CASE',
      icon: Icons.find_in_page_outlined,
    ),
    _InspectorAlert(
      id: 'ALT-004',
      title: 'Inspection queue updated',
      message:
          'Two new cases have been assigned to your inspection queue.',
      time: '1 hr ago',
      type: 'INFO',
      category: 'SYSTEM',
      icon: Icons.assignment_turned_in_outlined,
    ),
    _InspectorAlert(
      id: 'ALT-005',
      title: 'Case approaching review SLA',
      message:
          'Case MTR-260904-018 has been awaiting action and should be reviewed.',
      time: '2 hrs ago',
      type: 'SLA',
      category: 'CASE',
      icon: Icons.schedule_outlined,
    ),
    _InspectorAlert(
      id: 'ALT-006',
      title: 'Rule repository notice',
      message:
          'The rule repository contains an updated reference set for supported categories.',
      time: 'Today',
      type: 'INFO',
      category: 'SYSTEM',
      icon: Icons.menu_book_outlined,
    ),
    _InspectorAlert(
      id: 'ALT-007',
      title: 'Resolved case',
      message:
          'Case MTR-260904-011 was marked resolved.',
      time: 'Today',
      type: 'SUCCESS',
      category: 'CASE',
      icon: Icons.check_circle_outline_rounded,
    ),
  ];

  List<_InspectorAlert> get _filteredAlerts {
    if (_selectedFilter == 'ALL') {
      return _alerts;
    }

    return _alerts
        .where(
          (item) => item.type == _selectedFilter,
        )
        .toList();
  }

  int get _highCount {
    return _alerts
        .where(
          (item) =>
              item.type == 'HIGH' ||
              item.type == 'ESCALATION',
        )
        .length;
  }

  int get _reviewCount {
    return _alerts
        .where(
          (item) =>
              item.type == 'REVIEW' ||
              item.type == 'SLA',
        )
        .length;
  }

  void _openAlert(_InspectorAlert alert) {
    _showMessage(
      '${alert.title}: ${alert.message}',
    );
  }

  void _markAllRead() {
    _showMessage(
      'All inspector alerts marked as read.',
    );
  }

  void _showFilterSheet() {
    const filters = [
      'ALL',
      'HIGH',
      'ESCALATION',
      'REVIEW',
      'SLA',
      'INFO',
      'SUCCESS',
    ];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter alerts',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color:
                        inspectorAlertsDarkTextColor,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose the alert type to display.',
                  style: TextStyle(
                    fontSize: 11,
                    color:
                        inspectorAlertsSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: filters.map(
                    (filter) {
                      final selected =
                          _selectedFilter == filter;

                      return ChoiceChip(
                        label: Text(filter),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedFilter =
                                filter;
                          });

                          Navigator.of(
                            sheetContext,
                          ).pop();
                        },
                        selectedColor:
                            inspectorAlertsPrimaryColor
                                .withValues(
                          alpha: 0.14,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 10,
                          fontWeight:
                              FontWeight.w700,
                          color: selected
                              ? inspectorAlertsPrimaryColor
                              : inspectorAlertsDarkTextColor,
                        ),
                        side: BorderSide(
                          color:
                              inspectorAlertsSecondaryTextColor
                                  .withValues(
                            alpha: 0.18,
                          ),
                        ),
                      );
                    },
                  ).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alerts = _filteredAlerts;

    return Scaffold(
      backgroundColor:
          inspectorAlertsBackgroundColor,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Inspector Alerts',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color:
                    inspectorAlertsDarkTextColor,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Cases, escalations and system notices',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color:
                    inspectorAlertsSecondaryTextColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Filter alerts',
            onPressed: _showFilterSheet,
            icon: const Icon(
              Icons.tune_rounded,
              color:
                  inspectorAlertsDarkTextColor,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSummary(),
            _buildToolbar(),
            Expanded(
              child: alerts.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding:
                          const EdgeInsets.fromLTRB(
                        16,
                        6,
                        16,
                        28,
                      ),
                      itemCount: alerts.length,
                      separatorBuilder:
                          (context, index) =>
                              const SizedBox(
                        height: 10,
                      ),
                      itemBuilder:
                          (context, index) {
                        return _buildAlertCard(
                          alerts[index],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        10,
        16,
        4,
      ),
      child: Row(
        children: [
          Expanded(
            child: _summaryCard(
              label: 'Priority',
              value: _highCount.toString(),
              icon:
                  Icons.priority_high_rounded,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _summaryCard(
              label: 'Review',
              value: _reviewCount.toString(),
              icon:
                  Icons.pending_actions_rounded,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _summaryCard(
              label: 'Total',
              value: _alerts.length.toString(),
              icon:
                  Icons.notifications_none_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(17),
        border: Border.all(
          color:
              inspectorAlertsSecondaryTextColor
                  .withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 21,
            color: inspectorAlertsPrimaryColor,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color:
                  inspectorAlertsDarkTextColor,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color:
                  inspectorAlertsSecondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        14,
        16,
        8,
      ),
      child: Row(
        children: [
          Text(
            '${_filteredAlerts.length} alerts',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color:
                  inspectorAlertsDarkTextColor,
            ),
          ),
          const SizedBox(width: 8),
          if (_selectedFilter != 'ALL')
            Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color:
                    inspectorAlertsPrimaryColor
                        .withValues(
                  alpha: 0.08,
                ),
                borderRadius:
                    BorderRadius.circular(8),
              ),
              child: Text(
                _selectedFilter,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  color:
                      inspectorAlertsPrimaryColor,
                ),
              ),
            ),
          const Spacer(),
          TextButton.icon(
            onPressed: _markAllRead,
            icon: const Icon(
              Icons.done_all_rounded,
              size: 16,
            ),
            label: const Text(
              'MARK ALL READ',
            ),
            style: TextButton.styleFrom(
              foregroundColor:
                  inspectorAlertsPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(
    _InspectorAlert alert,
  ) {
    final color = _alertColor(alert.type);

    return InkWell(
      borderRadius:
          BorderRadius.circular(19),
      onTap: () => _openAlert(alert),
      child: Ink(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(19),
          border: Border.all(
            color: color.withValues(
              alpha: 0.13,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color:
                    color.withValues(
                  alpha: 0.09,
                ),
                borderRadius:
                    BorderRadius.circular(13),
              ),
              child: Icon(
                alert.icon,
                size: 21,
                color: color,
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
                          alert.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight:
                                FontWeight.w800,
                            color:
                                inspectorAlertsDarkTextColor,
                          ),
                        ),
                      ),
                      _typeBadge(
                        alert.type,
                        color,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    alert.message,
                    style: const TextStyle(
                      fontSize: 10.5,
                      height: 1.4,
                      fontWeight:
                          FontWeight.w500,
                      color:
                          inspectorAlertsSecondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_outlined,
                        size: 14,
                        color:
                            inspectorAlertsSecondaryTextColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        alert.time,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight:
                              FontWeight.w700,
                          color:
                              inspectorAlertsSecondaryTextColor,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons
                            .arrow_forward_ios_rounded,
                        size: 12,
                        color:
                            inspectorAlertsSecondaryTextColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _alertColor(String type) {
    switch (type) {
      case 'HIGH':
        return Colors.red;
      case 'ESCALATION':
        return Colors.deepOrange;
      case 'REVIEW':
        return Colors.orange;
      case 'SLA':
        return Colors.amber.shade800;
      case 'SUCCESS':
        return Colors.green;
      default:
        return inspectorAlertsPrimaryColor;
    }
  }

  Widget _typeBadge(
    String type,
    Color color,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color:
            color.withValues(alpha: 0.09),
        borderRadius:
            BorderRadius.circular(7),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 7,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color:
                    inspectorAlertsPrimaryColor
                        .withValues(
                  alpha: 0.09,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_off_outlined,
                size: 33,
                color:
                    inspectorAlertsPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No alerts found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color:
                    inspectorAlertsDarkTextColor,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'There are no alerts for the selected filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color:
                    inspectorAlertsSecondaryTextColor,
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _selectedFilter = 'ALL';
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    inspectorAlertsPrimaryColor,
                side: BorderSide(
                  color:
                      inspectorAlertsPrimaryColor
                          .withValues(
                    alpha: 0.25,
                  ),
                ),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'CLEAR FILTER',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InspectorAlert {
  const _InspectorAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.category,
    required this.icon,
  });

  final String id;
  final String title;
  final String message;
  final String time;
  final String type;
  final String category;
  final IconData icon;
}