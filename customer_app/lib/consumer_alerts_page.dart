import 'package:flutter/material.dart';

class ConsumerAlertsPage extends StatefulWidget {
  const ConsumerAlertsPage({
    super.key,
    this.alerts = const <ConsumerAlert>[],
  });

  final List<ConsumerAlert> alerts;

  @override
  State<ConsumerAlertsPage> createState() =>
      _ConsumerAlertsPageState();
}

class _ConsumerAlertsPageState
    extends State<ConsumerAlertsPage> {
  int _selectedTab = 0;

  final List<String> _tabs = const [
    'All',
    'Fraud Alerts',
    'Recalls',
    'Updates',
  ];

  List<ConsumerAlert> get _sourceAlerts {
    if (widget.alerts.isNotEmpty) {
      return widget.alerts;
    }

    return _demoAlerts;
  }

  List<ConsumerAlert> get _filteredAlerts {
    if (_selectedTab == 0) {
      return _sourceAlerts;
    }

    final AlertType type;

    switch (_selectedTab) {
      case 1:
        type = AlertType.fraud;
        break;

      case 2:
        type = AlertType.recall;
        break;

      default:
        return _sourceAlerts
            .where(
              (ConsumerAlert alert) =>
                  alert.type == AlertType.update ||
                  alert.type == AlertType.review ||
                  alert.type == AlertType.compliance,
            )
            .toList();
    }

    return _sourceAlerts
        .where(
          (ConsumerAlert alert) =>
              alert.type == type,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<ConsumerAlert> alerts =
        _filteredAlerts;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor:
            const Color(0xFF122E58),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          tooltip: 'Back',
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
        ),
        title: const Text(
          'Consumer Safety Alerts',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              _showAlertsInfo();
            },
            tooltip: 'About alerts',
            icon: const Icon(
              Icons.info_outline_rounded,
              size: 20,
            ),
          ),
          const SizedBox(width: 3),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeaderSummary(),
            _buildTabBar(),
            Expanded(
              child: alerts.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _refreshAlerts,
                      color:
                          const Color(0xFF0879E8),
                      child: ListView.separated(
                        physics:
                            const AlwaysScrollableScrollPhysics(),
                        padding:
                            const EdgeInsets.fromLTRB(
                          8,
                          10,
                          8,
                          24,
                        ),
                        itemCount: alerts.length,
                        separatorBuilder:
                            (
                          BuildContext context,
                          int index,
                        ) =>
                                const SizedBox(
                          height: 8,
                        ),
                        itemBuilder:
                            (
                          BuildContext context,
                          int index,
                        ) {
                          return _AlertCard(
                            alert:
                                alerts[index],
                            onTap: () {
                              _showAlertDetails(
                                alerts[index],
                              );
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSummary() {
    final List<ConsumerAlert> all =
        _sourceAlerts;

    final int urgentCount =
        all.where(
          (ConsumerAlert alert) =>
              alert.severity ==
              AlertSeverity.high,
        ).length;

    final int totalCount = all.length;

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(
        12,
        10,
        12,
        11,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius:
                  BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: Color(0xFF0879E8),
              size: 23,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stay informed',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        Color(0xFF122E58),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$totalCount alerts available',
                  style:
                      const TextStyle(
                    fontSize: 9.5,
                    fontWeight:
                        FontWeight.w600,
                    color:
                        Color(0xFF71818A),
                  ),
                ),
              ],
            ),
          ),
          if (urgentCount > 0)
            Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color:
                    const Color(0xFFFFEAEA),
                borderRadius:
                    BorderRadius.circular(7),
              ),
              child: Text(
                '$urgentCount urgent',
                style:
                    const TextStyle(
                  fontSize: 8.5,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      Color(0xFFE84040),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(
        8,
        3,
        8,
        8,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
            _tabs.length,
            (int index) {
              final bool selected =
                  _selectedTab == index;

              return Padding(
                padding: EdgeInsets.only(
                  right:
                      index == _tabs.length - 1
                          ? 0
                          : 6,
                ),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTab = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration:
                        const Duration(
                      milliseconds: 160,
                    ),
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(
                              0xFF0879E8,
                            )
                          : const Color(
                              0xFFF0F5FA,
                            ),
                      borderRadius:
                          BorderRadius.circular(
                        8,
                      ),
                      border: Border.all(
                        color: selected
                            ? const Color(
                                0xFF0879E8,
                              )
                            : const Color(
                                0xFFE0E8EF,
                              ),
                      ),
                    ),
                    child: Text(
                      _tabs[index],
                      style:
                          TextStyle(
                        fontSize: 9.5,
                        fontWeight:
                            FontWeight.w800,
                        color: selected
                            ? Colors.white
                            : const Color(
                                0xFF536A74,
                              ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(28),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration:
                  const BoxDecoration(
                color: Color(0xFFEAF3FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons
                    .notifications_none_rounded,
                color:
                    Color(0xFF0879E8),
                size: 31,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No alerts found',
              style: TextStyle(
                fontSize: 16,
                fontWeight:
                    FontWeight.w900,
                color:
                    Color(0xFF122E58),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'There are no alerts in this category right now.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color:
                    Color(0xFF71818A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshAlerts() async {
    await Future<void>.delayed(
      const Duration(
        milliseconds: 350,
      ),
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Alert feed refreshed.',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
  }

  void _showAlertsInfo() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor:
          Colors.transparent,
      builder: (_) {
        return SafeArea(
          child: Container(
            padding:
                const EdgeInsets.fromLTRB(
              18,
              13,
              18,
              22,
            ),
            decoration:
                const BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration:
                        BoxDecoration(
                      color: const Color(
                        0xFFDCE6EC,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                    height: 15),
                const Text(
                  'About Consumer Alerts',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        Color(0xFF122E58),
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Metrify can surface verification findings, recall notices, compliance updates and regulatory information in one place.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color:
                        Color(0xFF687B86),
                  ),
                ),
                const SizedBox(
                    height: 12),
                const _InfoBullet(
                  icon:
                      Icons.warning_amber_rounded,
                  text:
                      'Fraud alerts highlight products with serious verification concerns.',
                ),
                const _InfoBullet(
                  icon:
                      Icons.replay_circle_filled_outlined,
                  text:
                      'Recall notices can identify products or batches requiring attention.',
                ),
                const _InfoBullet(
                  icon:
                      Icons.update_rounded,
                  text:
                      'Updates may include review status, compliance information or regulatory notices.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAlertDetails(
    ConsumerAlert alert,
  ) {
    final Color color =
        _alertColor(alert);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          Colors.transparent,
      builder: (_) {
        return SafeArea(
          child: Container(
            constraints:
                BoxConstraints(
              maxHeight:
                  MediaQuery.of(context)
                      .size
                      .height *
                  0.72,
            ),
            padding:
                const EdgeInsets.fromLTRB(
              18,
              12,
              18,
              22,
            ),
            decoration:
                const BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration:
                        BoxDecoration(
                      color:
                          const Color(
                        0xFFDCE6EC,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                    height: 14),
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration:
                          BoxDecoration(
                        color:
                            color.withValues(
                          alpha: 0.10,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                      child: Icon(
                        _alertIcon(
                          alert.type,
                        ),
                        color: color,
                        size: 23,
                      ),
                    ),
                    const SizedBox(
                        width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          Text(
                            alert.categoryLabel,
                            style:
                                TextStyle(
                              fontSize: 9,
                              fontWeight:
                                  FontWeight
                                      .w900,
                              letterSpacing:
                                  0.8,
                              color: color,
                            ),
                          ),
                          const SizedBox(
                              height: 2),
                          Text(
                            alert.title,
                            style:
                                const TextStyle(
                              fontSize: 17,
                              fontWeight:
                                  FontWeight
                                      .w900,
                              color:
                                  Color(
                                0xFF122E58,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                    height: 14),
                Container(
                  width:
                      double.infinity,
                  padding:
                      const EdgeInsets
                          .all(12),
                  decoration:
                      BoxDecoration(
                    color:
                        const Color(
                      0xFFF7FAFC,
                    ),
                    borderRadius:
                        BorderRadius.circular(
                      11,
                    ),
                    border: Border.all(
                      color:
                          const Color(
                        0xFFE2EAF0,
                      ),
                    ),
                  ),
                  child: Text(
                    alert.description,
                    style:
                        const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color:
                          Color(0xFF536A74),
                    ),
                  ),
                ),
                const SizedBox(
                    height: 12),
                _detailRow(
                  'Time',
                  alert.timeLabel,
                ),
                _detailRow(
                  'Source',
                  alert.source,
                ),
                if (alert.productName !=
                        null &&
                    alert.productName!
                        .trim()
                        .isNotEmpty)
                  _detailRow(
                    'Product',
                    alert.productName!,
                  ),
                if (alert.reference !=
                        null &&
                    alert.reference!
                        .trim()
                        .isNotEmpty)
                  _detailRow(
                    'Reference',
                    alert.reference!,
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
          const EdgeInsets.symmetric(
        vertical: 5,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style:
                  const TextStyle(
                fontSize: 10,
                fontWeight:
                    FontWeight.w700,
                color:
                    Color(0xFF71818A),
              ),
            ),
          ),
          const SizedBox(
              width: 8),
          Expanded(
            child: Text(
              value,
              textAlign:
                  TextAlign.end,
              style:
                  const TextStyle(
                fontSize: 10.5,
                fontWeight:
                    FontWeight.w800,
                color:
                    Color(0xFF344952),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.alert,
    required this.onTap,
  });

  final ConsumerAlert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color =
        _alertColor(alert);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding:
            const EdgeInsets.fromLTRB(
          11,
          11,
          11,
          11,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(11),
          border: Border.all(
            color:
                const Color(0xFFDDE7F2),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x06000000),
              blurRadius: 9,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                color:
                    color.withValues(
                  alpha: 0.10,
                ),
                borderRadius:
                    BorderRadius.circular(
                  11,
                ),
              ),
              child: Icon(
                _alertIcon(
                  alert.type,
                ),
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Expanded(
                        child: Text(
                          alert
                              .categoryLabel,
                          style:
                              TextStyle(
                            fontSize: 8.5,
                            fontWeight:
                                FontWeight
                                    .w900,
                            letterSpacing:
                                0.55,
                            color: color,
                          ),
                        ),
                      ),
                      _severityPill(
                        alert.severity,
                        color,
                      ),
                    ],
                  ),
                  const SizedBox(
                      height: 3),
                  Text(
                    alert.title,
                    maxLines: 2,
                    overflow:
                        TextOverflow.ellipsis,
                    style:
                        const TextStyle(
                      fontSize: 13,
                      fontWeight:
                          FontWeight.w900,
                      color:
                          Color(0xFF263942),
                    ),
                  ),
                  const SizedBox(
                      height: 3),
                  Text(
                    alert.description,
                    maxLines: 3,
                    overflow:
                        TextOverflow.ellipsis,
                    style:
                        const TextStyle(
                      fontSize: 10.5,
                      height: 1.35,
                      color:
                          Color(0xFF687B86),
                    ),
                  ),
                  const SizedBox(
                      height: 7),
                  Row(
                    children: [
                      Icon(
                        Icons
                            .schedule_outlined,
                        size: 12,
                        color:
                            const Color(
                          0xFF8A9AA2,
                        ),
                      ),
                      const SizedBox(
                          width: 4),
                      Text(
                        alert.timeLabel,
                        style:
                            const TextStyle(
                          fontSize: 8.5,
                          fontWeight:
                              FontWeight.w700,
                          color:
                              Color(
                            0xFF8A9AA2,
                          ),
                        ),
                      ),
                      const SizedBox(
                          width: 8),
                      if (alert.productName !=
                              null &&
                          alert.productName!
                              .trim()
                              .isNotEmpty)
                        Flexible(
                          child: Text(
                            alert.productName!,
                            maxLines: 1,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              fontSize: 8.5,
                              fontWeight:
                                  FontWeight.w800,
                              color:
                                  Color(
                                0xFF5E737D,
                              ),
                            ),
                          ),
                        ),
                      const Spacer(),
                      const Icon(
                        Icons
                            .chevron_right_rounded,
                        size: 18,
                        color:
                            Color(0xFFA7B5BC),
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

  Widget _severityPill(
    AlertSeverity severity,
    Color color,
  ) {
    final String label;

    switch (severity) {
      case AlertSeverity.high:
        label = 'HIGH';
        break;

      case AlertSeverity.medium:
        label = 'NOTICE';
        break;

      case AlertSeverity.low:
        label = 'INFO';
        break;
    }

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color:
            color.withValues(
          alpha: 0.09,
        ),
        borderRadius:
            BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 7,
          fontWeight:
              FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}

class _InfoBullet
    extends StatelessWidget {
  const _InfoBullet({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 9,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 17,
            color:
                const Color(0xFF0879E8),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style:
                  const TextStyle(
                fontSize: 10.5,
                height: 1.4,
                color:
                    Color(0xFF687B86),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum AlertType {
  fraud,
  recall,
  review,
  compliance,
  update,
}

enum AlertSeverity {
  high,
  medium,
  low,
}

class ConsumerAlert {
  const ConsumerAlert({
    required this.type,
    required this.severity,
    required this.title,
    required this.description,
    required this.timeLabel,
    required this.source,
    this.productName,
    this.reference,
  });

  final AlertType type;
  final AlertSeverity severity;
  final String title;
  final String description;
  final String timeLabel;
  final String source;
  final String? productName;
  final String? reference;

  String get categoryLabel {
    switch (type) {
      case AlertType.fraud:
        return 'FRAUD ALERT';

      case AlertType.recall:
        return 'RECALL NOTICE';

      case AlertType.review:
        return 'UNDER REVIEW';

      case AlertType.compliance:
        return 'COMPLIANCE UPDATE';

      case AlertType.update:
        return 'REGULATORY UPDATE';
    }
  }
}

class _DemoAlerts {
  const _DemoAlerts._();

  static const List<ConsumerAlert> values =
      <ConsumerAlert>[
    ConsumerAlert(
      type: AlertType.fraud,
      severity: AlertSeverity.high,
      title: 'XYZ Cooking Oil',
      description:
          'Non-compliance detected. Missing mandatory declaration of MRP.',
      timeLabel: '2 hours ago',
      source: 'Metrify Verification',
      productName: 'XYZ Cooking Oil',
      reference: 'Verification finding',
    ),
    ConsumerAlert(
      type: AlertType.recall,
      severity: AlertSeverity.high,
      title: 'ABC Spices',
      description:
          'Potential quality issue. Batch recall announced.',
      timeLabel: '1 day ago',
      source: 'Safety Notice',
      productName: 'ABC Spices',
      reference: 'Recall notice',
    ),
    ConsumerAlert(
      type: AlertType.review,
      severity: AlertSeverity.medium,
      title: 'DEF Atta',
      description:
          'Verification in progress. Please check before purchase.',
      timeLabel: '2 days ago',
      source: 'Metrify Verification',
      productName: 'DEF Atta',
      reference: 'Under review',
    ),
    ConsumerAlert(
      type: AlertType.compliance,
      severity: AlertSeverity.low,
      title: 'India Gate Rice',
      description:
          'Verified as compliant with the available Legal Metrology checks.',
      timeLabel: '3 days ago',
      source: 'Metrify Verification',
      productName: 'India Gate Rice',
      reference: 'Compliance result',
    ),
    ConsumerAlert(
      type: AlertType.update,
      severity: AlertSeverity.low,
      title:
          'New Guidelines on Packaged Foods',
      description:
          'Regulatory information and guidance related to packaged-food declarations.',
      timeLabel: '4 days ago',
      source: 'Regulatory Update',
      reference:
          'Regulatory information',
    ),
  ];
}

const List<ConsumerAlert> _demoAlerts =
    _DemoAlerts.values;

Color _alertColor(
  ConsumerAlert alert,
) {
  switch (alert.type) {
    case AlertType.fraud:
      return const Color(0xFFE84040);

    case AlertType.recall:
      return const Color(0xFFE57D16);

    case AlertType.review:
      return const Color(0xFFD9A400);

    case AlertType.compliance:
      return const Color(0xFF12A968);

    case AlertType.update:
      return const Color(0xFF0879E8);
  }
}

IconData _alertIcon(
  AlertType type,
) {
  switch (type) {
    case AlertType.fraud:
      return Icons.gpp_bad_outlined;

    case AlertType.recall:
      return Icons.replay_circle_filled_outlined;

    case AlertType.review:
      return Icons.hourglass_top_rounded;

    case AlertType.compliance:
      return Icons.verified_outlined;

    case AlertType.update:
      return Icons.campaign_outlined;
  }
}