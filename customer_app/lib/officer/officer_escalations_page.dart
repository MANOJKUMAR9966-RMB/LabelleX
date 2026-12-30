import 'package:flutter/material.dart';

class OfficerEscalationsPage extends StatefulWidget {
  const OfficerEscalationsPage({
    super.key,
  });

  @override
  State<OfficerEscalationsPage> createState() =>
      _OfficerEscalationsPageState();
}

class _OfficerEscalationsPageState
    extends State<OfficerEscalationsPage> {
  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color secondaryTextColor =
      Color(0xFF6B7B84);

  String _selectedFilter = 'ALL';

  final List<_OfficerEscalation> _escalations = [
    _OfficerEscalation(
      caseId: 'MTR-260904-014',
      product: 'Packaged Rice',
      inspector: 'INS-1038',
      reason:
          'Conflicting declaration signals require supervisory review.',
      priority: 'HIGH',
      status: 'OPEN',
      time: '18 min ago',
    ),
    _OfficerEscalation(
      caseId: 'MTR-260903-017',
      product: 'Edible Oil',
      inspector: 'INS-1024',
      reason:
          'Additional physical inspection evidence requested.',
      priority: 'HIGH',
      status: 'OPEN',
      time: '1 hr ago',
    ),
    _OfficerEscalation(
      caseId: 'MTR-260902-012',
      product: 'Washing Powder',
      inspector: 'INS-1017',
      reason:
          'Label declaration requires secondary verification.',
      priority: 'MEDIUM',
      status: 'UNDER REVIEW',
      time: '3 hrs ago',
    ),
    _OfficerEscalation(
      caseId: 'MTR-260901-008',
      product: 'Packaged Spices',
      inspector: 'INS-1041',
      reason:
          'Evidence package submitted for supervisory decision.',
      priority: 'MEDIUM',
      status: 'UNDER REVIEW',
      time: '5 hrs ago',
    ),
    _OfficerEscalation(
      caseId: 'MTR-260831-006',
      product: 'Packaged Salt',
      inspector: 'INS-1009',
      reason:
          'Case escalated due to repeated declaration mismatch.',
      priority: 'HIGH',
      status: 'RESOLVED',
      time: 'Yesterday',
    ),
  ];

  List<_OfficerEscalation> get _visibleEscalations {
    return _escalations.where((item) {
      switch (_selectedFilter) {
        case 'OPEN':
          return item.status == 'OPEN';

        case 'HIGH':
          return item.priority == 'HIGH';

        case 'REVIEW':
          return item.status == 'UNDER REVIEW';

        case 'RESOLVED':
          return item.status == 'RESOLVED';

        case 'ALL':
        default:
          return true;
      }
    }).toList();
  }

  int get _openCount {
    return _escalations
        .where(
          (item) => item.status == 'OPEN',
        )
        .length;
  }

  int get _highCount {
    return _escalations
        .where(
          (item) => item.priority == 'HIGH',
        )
        .length;
  }

  int get _reviewCount {
    return _escalations
        .where(
          (item) =>
              item.status == 'UNDER REVIEW',
        )
        .length;
  }

  int get _resolvedCount {
    return _escalations
        .where(
          (item) =>
              item.status == 'RESOLVED',
        )
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final escalations = _visibleEscalations;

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
              'Escalations',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Supervisory escalation queue',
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
        child: Column(
          children: [
            _buildSummary(),
            _buildFilters(),
            Expanded(
              child: escalations.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding:
                          const EdgeInsets.fromLTRB(
                        16,
                        7,
                        16,
                        25,
                      ),
                      itemCount:
                          escalations.length,
                      separatorBuilder:
                          (context, index) =>
                              const SizedBox(
                        height: 10,
                      ),
                      itemBuilder:
                          (context, index) {
                        return _buildEscalationCard(
                          escalations[index],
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
              value: '$_openCount',
              label: 'Open',
              icon:
                  Icons.pending_actions_outlined,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _summaryCard(
              value: '$_highCount',
              label: 'High',
              icon:
                  Icons.priority_high_rounded,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _summaryCard(
              value: '$_reviewCount',
              label: 'Review',
              icon:
                  Icons.rate_review_outlined,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _summaryCard(
              value: '$_resolvedCount',
              label: 'Resolved',
              icon:
                  Icons.check_circle_outline,
            ),
          ),
        ],
      ),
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

  Widget _buildFilters() {
    const filters = [
      'ALL',
      'OPEN',
      'HIGH',
      'REVIEW',
      'RESOLVED',
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection:
            Axis.horizontal,
        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
        ),
        itemCount: filters.length,
        separatorBuilder:
            (context, index) =>
                const SizedBox(width: 7),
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
                fontWeight:
                    FontWeight.w800,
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
            selectedColor:
                primaryColor,
            backgroundColor:
                Colors.white,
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

  Widget _buildEscalationCard(
    _OfficerEscalation item,
  ) {
    final priorityColor =
        _priorityColor(item.priority);

    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(18),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(18),
        onTap: () {
          _showEscalationDetails(item);
        },
        child: Padding(
          padding:
              const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration:
                        BoxDecoration(
                      color: priorityColor
                          .withValues(
                        alpha: 0.08,
                      ),
                      borderRadius:
                          BorderRadius
                              .circular(
                        12,
                      ),
                    ),
                    child: Icon(
                      Icons
                          .trending_up_rounded,
                      color:
                          priorityColor,
                      size: 20,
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
                          item.caseId,
                          style:
                              const TextStyle(
                            fontSize: 9,
                            fontWeight:
                                FontWeight.w900,
                            color:
                                primaryColor,
                          ),
                        ),
                        const SizedBox(
                          height: 2,
                        ),
                        Text(
                          item.product,
                          style:
                              const TextStyle(
                            fontSize: 12,
                            fontWeight:
                                FontWeight.w900,
                            color:
                                darkTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _statusBadge(item.status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.reason,
                style: const TextStyle(
                  fontSize: 9.5,
                  height: 1.4,
                  color: secondaryTextColor,
                ),
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  _smallBadge(
                    item.priority,
                    priorityColor,
                  ),
                  const SizedBox(width: 6),
                  _smallBadge(
                    item.inspector,
                    primaryColor,
                  ),
                  const Spacer(),
                  Text(
                    item.time,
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
      ),
    );
  }

  Widget _smallBadge(
    String text,
    Color color,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.07,
        ),
        borderRadius:
            BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 6.5,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    final isOpen = status == 'OPEN';
    final isResolved =
        status == 'RESOLVED';

    final color = isOpen
        ? Colors.orange
        : isResolved
            ? Colors.green
            : Colors.indigo;

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.08,
        ),
        borderRadius:
            BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 6.5,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'HIGH':
        return Colors.red;

      case 'MEDIUM':
        return Colors.orange;

      default:
        return primaryColor;
    }
  }

  void _showEscalationDetails(
    _OfficerEscalation item,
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
                const Text(
                  'Escalation Details',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight:
                        FontWeight.w900,
                    color: darkTextColor,
                  ),
                ),
                const SizedBox(height: 15),
                _detailRow(
                  'Case',
                  item.caseId,
                ),
                _detailRow(
                  'Product',
                  item.product,
                ),
                _detailRow(
                  'Inspector',
                  item.inspector,
                ),
                _detailRow(
                  'Priority',
                  item.priority,
                ),
                _detailRow(
                  'Status',
                  item.status,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Reason',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.reason,
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.4,
                    color: darkTextColor,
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
                    child:
                        const Text('CLOSE'),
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
            width: 75,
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
                color:
                    darkTextColor,
              ),
            ),
          ),
        ],
      ),
    );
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
              Icons.trending_up_rounded,
              size: 48,
              color: primaryColor,
            ),
            SizedBox(height: 12),
            Text(
              'No escalations found',
              style: TextStyle(
                fontSize: 16,
                fontWeight:
                    FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'There are no escalations matching this filter.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color:
                    secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfficerEscalation {
  const _OfficerEscalation({
    required this.caseId,
    required this.product,
    required this.inspector,
    required this.reason,
    required this.priority,
    required this.status,
    required this.time,
  });

  final String caseId;
  final String product;
  final String inspector;
  final String reason;
  final String priority;
  final String status;
  final String time;
}