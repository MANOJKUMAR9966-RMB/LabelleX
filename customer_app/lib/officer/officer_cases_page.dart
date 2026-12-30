import 'package:flutter/material.dart';

import 'officer_case_detail_page.dart';

class OfficerCasesPage extends StatefulWidget {
  const OfficerCasesPage({
    super.key,
    this.onCaseSelected,
  });

  final ValueChanged<String>? onCaseSelected;

  @override
  State<OfficerCasesPage> createState() =>
      _OfficerCasesPageState();
}

class _OfficerCasesPageState
    extends State<OfficerCasesPage> {
  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color secondaryTextColor =
      Color(0xFF6B7B84);

  final TextEditingController _searchController =
      TextEditingController();

  String _selectedFilter = 'ALL';
  String _selectedSort = 'NEWEST';

  final List<_OfficerCase> _cases = [
    const _OfficerCase(
      id: 'MTR-260905-001',
      product: 'Packaged Rice',
      category: 'Food Commodity',
      inspector: 'INS-1042',
      status: 'PENDING REVIEW',
      priority: 'HIGH',
      source: 'Customer Verification',
      date: '05 Sep 2026',
      issue:
          'Quantity declaration requires supervisory review.',
    ),
    const _OfficerCase(
      id: 'MTR-260904-014',
      product: 'Edible Oil',
      category: 'Food Commodity',
      inspector: 'INS-1038',
      status: 'ESCALATED',
      priority: 'HIGH',
      source: 'Inspector Escalation',
      date: '04 Sep 2026',
      issue:
          'Inspector requested supervisory intervention.',
    ),
    const _OfficerCase(
      id: 'MTR-260904-009',
      product: 'Packaged Flour',
      category: 'Food Commodity',
      inspector: 'INS-1041',
      status: 'SUPERVISORY REVIEW',
      priority: 'REVIEW',
      source: 'Inspector Review',
      date: '04 Sep 2026',
      issue:
          'Automated findings require officer confirmation.',
    ),
    const _OfficerCase(
      id: 'MTR-260903-021',
      product: 'Bottled Water',
      category: 'Packaged Commodity',
      inspector: 'INS-1035',
      status: 'ASSIGNED',
      priority: 'MEDIUM',
      source: 'Customer Verification',
      date: '03 Sep 2026',
      issue:
          'Physical inspection is awaiting completion.',
    ),
    const _OfficerCase(
      id: 'MTR-260903-017',
      product: 'Packaged Sugar',
      category: 'Food Commodity',
      inspector: 'INS-1044',
      status: 'AWAITING EVIDENCE',
      priority: 'MEDIUM',
      source: 'Inspector Review',
      date: '03 Sep 2026',
      issue:
          'Additional inspection evidence is required.',
    ),
    const _OfficerCase(
      id: 'MTR-260902-012',
      product: 'Spice Powder',
      category: 'Food Commodity',
      inspector: 'INS-1032',
      status: 'PENDING REVIEW',
      priority: 'LOW',
      source: 'Customer Verification',
      date: '02 Sep 2026',
      issue:
          'Case is queued for supervisory review.',
    ),
    const _OfficerCase(
      id: 'MTR-260901-008',
      product: 'Packaged Dal',
      category: 'Food Commodity',
      inspector: 'INS-1039',
      status: 'RESOLVED',
      priority: 'LOW',
      source: 'Inspector Action',
      date: '01 Sep 2026',
      issue:
          'Inspection completed and case resolved.',
    ),
    const _OfficerCase(
      id: 'MTR-260831-004',
      product: 'Household Cleaner',
      category: 'Consumer Commodity',
      inspector: 'INS-1028',
      status: 'RESOLVED',
      priority: 'LOW',
      source: 'Inspector Action',
      date: '31 Aug 2026',
      issue:
          'Corrective action recorded by inspector.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_refresh);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {});
  }

  void _openCase(_OfficerCase item) {
    widget.onCaseSelected?.call(item.id);

    if (widget.onCaseSelected != null) {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OfficerCaseDetailPage(
          caseId: item.id,
        ),
      ),
    );
  }

  List<_OfficerCase> get _filteredCases {
    final query =
        _searchController.text.trim().toLowerCase();

    var result = _cases.where((item) {
      final matchesSearch = query.isEmpty ||
          item.id.toLowerCase().contains(query) ||
          item.product.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) ||
          item.inspector.toLowerCase().contains(query);

      if (!matchesSearch) {
        return false;
      }

      switch (_selectedFilter) {
        case 'HIGH':
          return item.priority == 'HIGH';

        case 'REVIEW':
          return item.priority == 'REVIEW' ||
              item.status == 'SUPERVISORY REVIEW';

        case 'ESCALATED':
          return item.status == 'ESCALATED';

        case 'ASSIGNED':
          return item.status == 'ASSIGNED';

        case 'AWAITING EVIDENCE':
          return item.status == 'AWAITING EVIDENCE';

        case 'RESOLVED':
          return item.status == 'RESOLVED';

        case 'OPEN':
          return item.status != 'RESOLVED';

        case 'ALL':
        default:
          return true;
      }
    }).toList();

    if (_selectedSort == 'PRIORITY') {
      const priorityOrder = {
        'HIGH': 0,
        'REVIEW': 1,
        'MEDIUM': 2,
        'LOW': 3,
      };

      result.sort(
        (a, b) =>
            (priorityOrder[a.priority] ?? 9)
                .compareTo(
          priorityOrder[b.priority] ?? 9,
        ),
      );
    } else if (_selectedSort == 'PRODUCT') {
      result.sort(
        (a, b) =>
            a.product.compareTo(b.product),
      );
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final cases = _filteredCases;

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
              'Supervisory Cases',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Officer case oversight',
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
            _buildSearch(),
            _buildFilters(),
            _buildSortBar(),
            Expanded(
              child: cases.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding:
                          const EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        24,
                      ),
                      itemCount: cases.length,
                      separatorBuilder:
                          (_, _) =>
                              const SizedBox(
                        height: 10,
                      ),
                      itemBuilder:
                          (context, index) {
                        return _buildCaseCard(
                          cases[index],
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
    final openCount = _cases
        .where(
          (item) => item.status != 'RESOLVED',
        )
        .length;

    final highCount = _cases
        .where(
          (item) => item.priority == 'HIGH',
        )
        .length;

    final escalatedCount = _cases
        .where(
          (item) => item.status == 'ESCALATED',
        )
        .length;

    final resolvedCount = _cases
        .where(
          (item) => item.status == 'RESOLVED',
        )
        .length;

    return SizedBox(
      height: 92,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsets.fromLTRB(
          16,
          4,
          16,
          10,
        ),
        children: [
          _summaryCard(
            value: '$openCount',
            label: 'Open',
            icon:
                Icons.folder_open_outlined,
            iconColor: primaryColor,
          ),
          _summaryCard(
            value: '$highCount',
            label: 'High risk',
            icon:
                Icons.priority_high_rounded,
            iconColor: Colors.red,
          ),
          _summaryCard(
            value: '$escalatedCount',
            label: 'Escalated',
            icon:
                Icons.trending_up_rounded,
            iconColor: Colors.orange,
          ),
          _summaryCard(
            value: '$resolvedCount',
            label: 'Resolved',
            icon:
                Icons.check_circle_outline,
            iconColor: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String value,
    required String label,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      width: 128,
      margin:
          const EdgeInsets.only(right: 9),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconColor.withValues(
                alpha: 0.08,
              ),
              borderRadius:
                  BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: darkTextColor,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(
        16,
        2,
        16,
        8,
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText:
              'Search case, product or inspector',
          prefixIcon: const Icon(
            Icons.search_rounded,
          ),
          suffixIcon:
              _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                      },
                      icon: const Icon(
                        Icons.clear_rounded,
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    const filters = [
      'ALL',
      'OPEN',
      'HIGH',
      'REVIEW',
      'ESCALATED',
      'ASSIGNED',
      'AWAITING EVIDENCE',
      'RESOLVED',
    ];

    return SizedBox(
      height: 43,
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

  Widget _buildSortBar() {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(
        16,
        4,
        16,
        7,
      ),
      child: Row(
        children: [
          Text(
            '${_filteredCases.length} cases',
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: secondaryTextColor,
            ),
          ),
          const Spacer(),
          const Text(
            'Sort:',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: secondaryTextColor,
            ),
          ),
          const SizedBox(width: 4),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedSort,
              isDense: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 17,
              ),
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: darkTextColor,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'NEWEST',
                  child: Text('Newest'),
                ),
                DropdownMenuItem(
                  value: 'PRIORITY',
                  child: Text('Priority'),
                ),
                DropdownMenuItem(
                  value: 'PRODUCT',
                  child: Text('Product'),
                ),
              ],
              onChanged: (value) {
                if (value == null) {
                  return;
                }

                setState(() {
                  _selectedSort = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaseCard(_OfficerCase item) {
    final priorityColor =
        _priorityColor(item.priority);

    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(18),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(18),
        onTap: () => _openCase(item),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 92,
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius:
                      BorderRadius.circular(4),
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
                            item.id,
                            style:
                                const TextStyle(
                              fontSize: 9,
                              fontWeight:
                                  FontWeight.w800,
                              color:
                                  secondaryTextColor,
                            ),
                          ),
                        ),
                        _badge(
                          item.priority,
                          priorityColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.product,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.w900,
                        color: darkTextColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.issue,
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        height: 1.35,
                        color:
                            secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _metadata(
                          Icons.person_outline_rounded,
                          item.inspector,
                        ),
                        _metadata(
                          Icons.calendar_today_outlined,
                          item.date,
                        ),
                        _metadata(
                          Icons.sync_alt_rounded,
                          item.status,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: secondaryTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(
    String text,
    Color color,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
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
        text,
        style: TextStyle(
          fontSize: 7,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _metadata(
    IconData icon,
    String value,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 12,
          color: secondaryTextColor,
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 7.5,
            fontWeight: FontWeight.w700,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'HIGH':
        return Colors.red;

      case 'REVIEW':
        return Colors.orange;

      case 'MEDIUM':
        return Colors.indigo;

      case 'LOW':
      default:
        return Colors.green;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: primaryColor
                    .withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 31,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No cases found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Try changing the search text or selected filter.',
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

class _OfficerCase {
  const _OfficerCase({
    required this.id,
    required this.product,
    required this.category,
    required this.inspector,
    required this.status,
    required this.priority,
    required this.source,
    required this.date,
    required this.issue,
  });

  final String id;
  final String product;
  final String category;
  final String inspector;
  final String status;
  final String priority;
  final String source;
  final String date;
  final String issue;
}