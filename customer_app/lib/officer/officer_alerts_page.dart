import 'package:flutter/material.dart';

class OfficerAlertsPage extends StatefulWidget {
  const OfficerAlertsPage({
    super.key,
  });

  @override
  State<OfficerAlertsPage> createState() =>
      _OfficerAlertsPageState();
}

class _OfficerAlertsPageState
    extends State<OfficerAlertsPage> {
  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color secondaryTextColor =
      Color(0xFF6B7B84);

  String _selectedFilter = 'ALL';

  final List<_OfficerAlert> _alerts = [
    _OfficerAlert(
      title: 'High-priority case requires review',
      detail:
          'Case MTR-260905-001 requires supervisory attention because multiple declaration signals need confirmation.',
      time: '12 min ago',
      type: 'HIGH',
      icon: Icons.priority_high_rounded,
      read: false,
    ),
    _OfficerAlert(
      title: 'Inspector escalation received',
      detail:
          'Inspector INS-1038 escalated case MTR-260904-014 for supervisory intervention.',
      time: '34 min ago',
      type: 'ESCALATION',
      icon: Icons.trending_up_rounded,
      read: false,
    ),
    _OfficerAlert(
      title: 'Assignment workload threshold reached',
      detail:
          'Inspector INS-1038 currently has a high active-case workload.',
      time: '1 hr ago',
      type: 'REVIEW',
      icon: Icons.groups_outlined,
      read: false,
    ),
    _OfficerAlert(
      title: 'Case awaiting evidence',
      detail:
          'Case MTR-260903-017 is waiting for additional inspection evidence.',
      time: '2 hrs ago',
      type: 'REVIEW',
      icon: Icons.folder_open_outlined,
      read: true,
    ),
    _OfficerAlert(
      title: 'Supervisory review completed',
      detail:
          'Case MTR-260902-012 was reviewed and returned to the inspection workflow.',
      time: '4 hrs ago',
      type: 'SUCCESS',
      icon: Icons.verified_outlined,
      read: true,
    ),
    _OfficerAlert(
      title: 'Daily workload report available',
      detail:
          'The latest supervisory workload summary is available in Reports.',
      time: 'Yesterday',
      type: 'INFO',
      icon: Icons.assessment_outlined,
      read: true,
    ),
  ];

  List<_OfficerAlert> get _visibleAlerts {
    return _alerts.where((alert) {
      switch (_selectedFilter) {
        case 'HIGH':
          return alert.type == 'HIGH';

        case 'ESCALATION':
          return alert.type == 'ESCALATION';

        case 'REVIEW':
          return alert.type == 'REVIEW';

        case 'UNREAD':
          return !alert.read;

        case 'ALL':
        default:
          return true;
      }
    }).toList();
  }

  int get _unreadCount =>
      _alerts.where((alert) => !alert.read).length;

  void _markAllRead() {
    setState(() {
      for (final alert in _alerts) {
        alert.read = true;
      }
    });

    _showMessage(
      'All officer alerts marked as read.',
    );
  }

  void _markRead(_OfficerAlert alert) {
    if (alert.read) {
      return;
    }

    setState(() {
      alert.read = true;
    });
  }

  void _openAlert(_OfficerAlert alert) {
    _markRead(alert);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        final alertColor =
            _alertColor(alert.type);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              6,
              20,
              24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color:
                            alertColor.withValues(
                          alpha: 0.08,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                      child: Icon(
                        alert.icon,
                        color: alertColor,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        alert.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.w900,
                          color: darkTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  alert.detail,
                  style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.45,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  alert.time,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(
                        sheetContext,
                      ).pop();
                    },
                    child: const Text(
                      'CLOSE',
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

  void _showMessage(String message) {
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

  @override
  Widget build(BuildContext context) {
    final alerts = _visibleAlerts;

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
              'Officer Alerts',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Supervisory notifications',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'MARK ALL READ',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  color: primaryColor,
                ),
              ),
            ),
          const SizedBox(width: 5),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSummary(),
            _buildFilters(),
            Expanded(
              child: alerts.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding:
                          const EdgeInsets.fromLTRB(
                        16,
                        6,
                        16,
                        24,
                      ),
                      itemCount: alerts.length,
                      separatorBuilder:
                          (_, _) =>
                              const SizedBox(
                        height: 9,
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
    final highCount = _alerts
        .where(
          (alert) => alert.type == 'HIGH',
        )
        .length;

    final escalationCount = _alerts
        .where(
          (alert) =>
              alert.type == 'ESCALATION',
        )
        .length;

    final reviewCount = _alerts
        .where(
          (alert) => alert.type == 'REVIEW',
        )
        .length;

    return Padding(
      padding:
          const EdgeInsets.fromLTRB(
        16,
        5,
        16,
        9,
      ),
      child: Row(
        children: [
          Expanded(
            child: _summaryCard(
              value: '$_unreadCount',
              label: 'Unread',
              color: primaryColor,
              icon:
                  Icons.mark_email_unread_outlined,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _summaryCard(
              value: '$highCount',
              label: 'High',
              color: Colors.red,
              icon:
                  Icons.priority_high_rounded,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _summaryCard(
              value: '$escalationCount',
              label: 'Escalations',
              color: Colors.orange,
              icon:
                  Icons.trending_up_rounded,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _summaryCard(
              value: '$reviewCount',
              label: 'Review',
              color: Colors.indigo,
              icon:
                  Icons.rate_review_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String value,
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 10,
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
            color: color,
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

  Widget _buildFilters() {
    const filters = [
      'ALL',
      'UNREAD',
      'HIGH',
      'ESCALATION',
      'REVIEW',
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
        ),
        itemCount: filters.length,
        separatorBuilder:
            (_, _) => const SizedBox(
          width: 7,
        ),
        itemBuilder:
            (context, index) {
          final filter = filters[index];
          final selected =
              _selectedFilter == filter;

          return ChoiceChip(
            label: Text(
              filter,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w800,
                color: selected
                    ? Colors.white
                    : darkTextColor,
              ),
            ),
            selected: selected,
            onSelected: (_) {
              setState(() {
                _selectedFilter = filter;
              });
            },
            selectedColor: primaryColor,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: selected
                  ? primaryColor
                  : secondaryTextColor
                      .withValues(
                      alpha: 0.08,
                    ),
            ),
            shape:
                RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(
                999,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAlertCard(
    _OfficerAlert alert,
  ) {
    final color =
        _alertColor(alert.type);

    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(18),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(18),
        onTap: () => _openAlert(alert),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(
                    alpha: 0.08,
                  ),
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                child: Icon(
                  alert.icon,
                  size: 20,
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
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight:
                                  alert.read
                                      ? FontWeight.w700
                                      : FontWeight.w900,
                              color:
                                  darkTextColor,
                            ),
                          ),
                        ),
                        if (!alert.read)
                          Container(
                            width: 7,
                            height: 7,
                            decoration:
                                const BoxDecoration(
                              color: primaryColor,
                              shape:
                                  BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      alert.detail,
                      maxLines: 3,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        height: 1.4,
                        color:
                            secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Container(
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration:
                              BoxDecoration(
                            color: color
                                .withValues(
                              alpha: 0.07,
                            ),
                            borderRadius:
                                BorderRadius
                                    .circular(
                              999,
                            ),
                          ),
                          child: Text(
                            alert.type,
                            style: TextStyle(
                              fontSize: 6.5,
                              fontWeight:
                                  FontWeight.w900,
                              color: color,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          alert.time,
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
              const SizedBox(width: 5),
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

  Color _alertColor(String type) {
    switch (type) {
      case 'HIGH':
        return Colors.red;

      case 'ESCALATION':
        return Colors.orange;

      case 'REVIEW':
        return Colors.indigo;

      case 'SUCCESS':
        return Colors.green;

      case 'INFO':
      default:
        return primaryColor;
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 48,
              color: primaryColor,
            ),
            SizedBox(height: 12),
            Text(
              'No alerts found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'There are no notifications matching this filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfficerAlert {
  _OfficerAlert({
    required this.title,
    required this.detail,
    required this.time,
    required this.type,
    required this.icon,
    required this.read,
  });

  final String title;
  final String detail;
  final String time;
  final String type;
  final IconData icon;
  bool read;
}