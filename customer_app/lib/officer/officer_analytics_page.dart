import 'package:flutter/material.dart';

class OfficerAnalyticsPage extends StatefulWidget {
  const OfficerAnalyticsPage({
    super.key,
  });

  @override
  State<OfficerAnalyticsPage> createState() =>
      _OfficerAnalyticsPageState();
}

class _OfficerAnalyticsPageState
    extends State<OfficerAnalyticsPage> {
  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color secondaryTextColor =
      Color(0xFF6B7B84);

  String _selectedPeriod = '7 DAYS';

  final List<_AnalyticsMetric> _metrics = [
    _AnalyticsMetric(
      title: 'Total Cases',
      value: '128',
      change: '+14%',
      description: 'vs previous period',
      icon: Icons.folder_copy_outlined,
    ),
    _AnalyticsMetric(
      title: 'Resolved',
      value: '86',
      change: '+9%',
      description: 'cases closed',
      icon: Icons.verified_outlined,
    ),
    _AnalyticsMetric(
      title: 'High Risk',
      value: '21',
      change: '+4',
      description: 'requiring attention',
      icon: Icons.priority_high_rounded,
    ),
    _AnalyticsMetric(
      title: 'Avg. Review',
      value: '18m',
      change: '-6%',
      description: 'review turnaround',
      icon: Icons.timer_outlined,
    ),
  ];

  final List<_RiskDistribution> _riskDistribution = [
    _RiskDistribution(
      label: 'High Risk',
      value: 21,
      total: 128,
      icon: Icons.priority_high_rounded,
    ),
    _RiskDistribution(
      label: 'Review Required',
      value: 37,
      total: 128,
      icon: Icons.rate_review_outlined,
    ),
    _RiskDistribution(
      label: 'Medium Risk',
      value: 29,
      total: 128,
      icon: Icons.warning_amber_rounded,
    ),
    _RiskDistribution(
      label: 'Low Risk',
      value: 41,
      total: 128,
      icon: Icons.check_circle_outline,
    ),
  ];

  final List<_CaseTrend> _caseTrend = [
    _CaseTrend(
      day: 'MON',
      opened: 14,
      resolved: 9,
    ),
    _CaseTrend(
      day: 'TUE',
      opened: 18,
      resolved: 13,
    ),
    _CaseTrend(
      day: 'WED',
      opened: 16,
      resolved: 12,
    ),
    _CaseTrend(
      day: 'THU',
      opened: 22,
      resolved: 15,
    ),
    _CaseTrend(
      day: 'FRI',
      opened: 19,
      resolved: 17,
    ),
    _CaseTrend(
      day: 'SAT',
      opened: 11,
      resolved: 10,
    ),
    _CaseTrend(
      day: 'SUN',
      opened: 8,
      resolved: 10,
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
              'Analytics',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Supervisory performance overview',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) {
              return const [
                PopupMenuItem<String>(
                  value: '7 DAYS',
                  child: Text('7 DAYS'),
                ),
                PopupMenuItem<String>(
                  value: '30 DAYS',
                  child: Text('30 DAYS'),
                ),
                PopupMenuItem<String>(
                  value: '90 DAYS',
                  child: Text('90 DAYS'),
                ),
              ];
            },
            icon: const Icon(
              Icons.date_range_outlined,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            5,
            16,
            28,
          ),
          children: [
            _buildPeriodBanner(),
            const SizedBox(height: 12),
            _buildMetricGrid(),
            const SizedBox(height: 14),
            _buildSectionTitle(
              'CASE TREND',
              'Opened vs resolved cases',
            ),
            const SizedBox(height: 8),
            _buildTrendCard(),
            const SizedBox(height: 14),
            _buildSectionTitle(
              'RISK DISTRIBUTION',
              'Current supervisory workload',
            ),
            const SizedBox(height: 8),
            _buildRiskCard(),
            const SizedBox(height: 14),
            _buildSectionTitle(
              'OPERATIONAL INDICATORS',
              'Key supervisory signals',
            ),
            const SizedBox(height: 8),
            _buildOperationalCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodBanner() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.12,
              ),
              borderRadius:
                  BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.insights_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Supervisory analytics',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Use case volume, risk and review performance to prioritize supervisory action.',
                  style: TextStyle(
                    fontSize: 9,
                    height: 1.35,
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

  Widget _buildMetricGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      itemCount: _metrics.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 9,
        mainAxisSpacing: 9,
        childAspectRatio: 1.7,
      ),
      itemBuilder: (context, index) {
        return _buildMetricCard(
          _metrics[index],
        );
      },
    );
  }

  Widget _buildMetricCard(
    _AnalyticsMetric metric,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                metric.icon,
                size: 17,
                color: primaryColor,
              ),
              const Spacer(),
              Text(
                metric.change,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            metric.value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: darkTextColor,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            metric.title,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              color: darkTextColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            metric.description,
            style: const TextStyle(
              fontSize: 7,
              color: secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String title,
    String subtitle,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.7,
                  color: darkTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 7.5,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrendCard() {
    final maxValue = _caseTrend
        .map(
          (item) => item.opened > item.resolved
              ? item.opened
              : item.resolved,
        )
        .reduce(
          (a, b) => a > b ? a : b,
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(
        14,
        15,
        14,
        12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _legendItem(
                'Opened',
                primaryColor,
              ),
              const SizedBox(width: 14),
              _legendItem(
                'Resolved',
                darkTextColor,
              ),
              const Spacer(),
              Text(
                _selectedPeriod,
                style: const TextStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.w800,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 145,
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.end,
              children: _caseTrend
                  .map(
                    (item) => Expanded(
                      child: _buildTrendColumn(
                        item,
                        maxValue,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendColumn(
    _CaseTrend item,
    int maxValue,
  ) {
    final openedHeight =
        (item.opened / maxValue) * 92;

    final resolvedHeight =
        (item.resolved / maxValue) * 92;

    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 2,
      ),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            crossAxisAlignment:
                CrossAxisAlignment.end,
            children: [
              Container(
                width: 8,
                height: openedHeight,
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius:
                      BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 3),
              Container(
                width: 8,
                height: resolvedHeight,
                decoration: BoxDecoration(
                  color: darkTextColor,
                  borderRadius:
                      BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            item.day,
            style: const TextStyle(
              fontSize: 6.5,
              fontWeight: FontWeight.w800,
              color: secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(
    String label,
    Color color,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            borderRadius:
                BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 7.5,
            fontWeight: FontWeight.w700,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildRiskCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: _riskDistribution
            .map(
              (item) => Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 13,
                ),
                child: _buildRiskRow(item),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildRiskRow(
    _RiskDistribution item,
  ) {
    final percentage =
        item.value / item.total;

    return Row(
      children: [
        Container(
          width: 31,
          height: 31,
          decoration: BoxDecoration(
            color: primaryColor.withValues(
              alpha: 0.07,
            ),
            borderRadius:
                BorderRadius.circular(9),
          ),
          child: Icon(
            item.icon,
            size: 16,
            color: primaryColor,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.label,
                      style:
                          const TextStyle(
                        fontSize: 9,
                        fontWeight:
                            FontWeight.w800,
                        color: darkTextColor,
                      ),
                    ),
                  ),
                  Text(
                    '${item.value}',
                    style:
                        const TextStyle(
                      fontSize: 9,
                      fontWeight:
                          FontWeight.w900,
                      color: darkTextColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: percentage,
                  minHeight: 6,
                  backgroundColor:
                      backgroundColor,
                  valueColor:
                      const AlwaysStoppedAnimation<
                          Color>(
                    primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOperationalCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _operationalRow(
            icon: Icons.speed_outlined,
            title: 'SLA compliance',
            value: '94%',
            detail:
                'Cases reviewed within target',
          ),
          _divider(),
          _operationalRow(
            icon:
                Icons.assignment_turned_in_outlined,
            title: 'Assignment completion',
            value: '91%',
            detail:
                'Assignments actively progressing',
          ),
          _divider(),
          _operationalRow(
            icon:
                Icons.manage_search_outlined,
            title: 'Evidence review',
            value: '88%',
            detail:
                'Cases with evidence reviewed',
          ),
          _divider(),
          _operationalRow(
            icon:
                Icons.trending_up_outlined,
            title: 'Escalation rate',
            value: '12%',
            detail:
                'Cases requiring supervisory escalation',
          ),
        ],
      ),
    );
  }

  Widget _operationalRow({
    required IconData icon,
    required String title,
    required String value,
    required String detail,
  }) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: primaryColor.withValues(
                alpha: 0.07,
              ),
              borderRadius:
                  BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: primaryColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: darkTextColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 7.5,
                    color:
                        secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: secondaryTextColor.withValues(
        alpha: 0.08,
      ),
    );
  }
}

class _AnalyticsMetric {
  const _AnalyticsMetric({
    required this.title,
    required this.value,
    required this.change,
    required this.description,
    required this.icon,
  });

  final String title;
  final String value;
  final String change;
  final String description;
  final IconData icon;
}

class _RiskDistribution {
  const _RiskDistribution({
    required this.label,
    required this.value,
    required this.total,
    required this.icon,
  });

  final String label;
  final int value;
  final int total;
  final IconData icon;
}

class _CaseTrend {
  const _CaseTrend({
    required this.day,
    required this.opened,
    required this.resolved,
  });

  final String day;
  final int opened;
  final int resolved;
}