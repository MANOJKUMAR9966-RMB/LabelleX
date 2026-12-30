import 'package:flutter/material.dart';

import 'inspector_case_detail_page.dart';

const Color inspectorCasesPrimaryColor =
    Color(0xFF176B87);

const Color inspectorCasesBlueColor =
    Color(0xFF176B87);

const Color inspectorCasesDarkTextColor =
    Color(0xFF163746);

const Color inspectorCasesSecondaryTextColor =
    Color(0xFF6B7B84);

const Color inspectorCasesBackgroundColor =
    Color(0xFFF5F9FB);

class InspectorCasesPage extends StatefulWidget {
  const InspectorCasesPage({
    super.key,
    this.onCaseSelected,
  });

  final ValueChanged<String>? onCaseSelected;

  @override
  State<InspectorCasesPage> createState() =>
      _InspectorCasesPageState();
}

class _InspectorCasesPageState
    extends State<InspectorCasesPage> {
  final TextEditingController _searchController =
      TextEditingController();

  String _selectedFilter = 'ALL';
  String _selectedSort = 'Priority';

  final List<_InspectorCase> _cases = const [
    _InspectorCase(
      id: 'MTR-260905-001',
      product: 'Packaged Rice',
      category: 'Food Commodity',
      issue:
          'MRP and net quantity declaration requires review',
      risk: 'HIGH',
      status: 'PENDING REVIEW',
      method: 'Image Upload',
      assignedTo: 'INS-1042',
      time: '09:12 AM',
    ),
    _InspectorCase(
      id: 'MTR-260905-002',
      product: 'Cooking Oil',
      category: 'Edible Oil',
      issue: 'Unit declaration mismatch detected',
      risk: 'HIGH',
      status: 'ASSIGNED',
      method: 'Camera Scan',
      assignedTo: 'INS-1028',
      time: '08:47 AM',
    ),
    _InspectorCase(
      id: 'MTR-260905-003',
      product: 'Detergent Powder',
      category: 'Household Product',
      issue:
          'Manufacturer declaration needs confirmation',
      risk: 'REVIEW',
      status: 'AWAITING EVIDENCE',
      method: 'Image Upload',
      assignedTo: 'INS-1071',
      time: '08:18 AM',
    ),
    _InspectorCase(
      id: 'MTR-260905-004',
      product: 'Bottled Water',
      category: 'Packaged Commodity',
      issue:
          'Label visibility and declaration consistency',
      risk: 'MEDIUM',
      status: 'ASSIGNED',
      method: 'Camera Scan',
      assignedTo: 'INS-1036',
      time: '07:55 AM',
    ),
    _InspectorCase(
      id: 'MTR-260905-005',
      product: 'LED Bulb',
      category: 'Electrical Goods',
      issue:
          'Mandatory package declarations incomplete',
      risk: 'HIGH',
      status: 'SUPERVISORY REVIEW',
      method: 'Image Upload',
      assignedTo: 'INS-1017',
      time: '07:21 AM',
    ),
    _InspectorCase(
      id: 'MTR-260904-021',
      product: 'Shampoo',
      category: 'Personal Care',
      issue:
          'Date and quantity fields require inspection',
      risk: 'LOW',
      status: 'PENDING REVIEW',
      method: 'Camera Scan',
      assignedTo: 'INS-1048',
      time: '06:42 PM',
    ),
    _InspectorCase(
      id: 'MTR-260904-018',
      product: 'Biscuits',
      category: 'Food Commodity',
      issue:
          'OCR could not confidently verify one declaration',
      risk: 'REVIEW',
      status: 'ESCALATED',
      method: 'Image Upload',
      assignedTo: 'INS-1009',
      time: '05:16 PM',
    ),
    _InspectorCase(
      id: 'MTR-260904-011',
      product: 'Floor Cleaner',
      category: 'Household Product',
      issue: 'Declarations appear consistent',
      risk: 'LOW',
      status: 'RESOLVED',
      method: 'Camera Scan',
      assignedTo: 'INS-1033',
      time: '03:28 PM',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_handleSearchChanged);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_handleSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _handleSearchChanged() {
    setState(() {});
  }

  List<_InspectorCase> get _filteredCases {
    final query =
        _searchController.text.trim().toLowerCase();

    final filtered = _cases.where((item) {
      final matchesSearch =
          query.isEmpty ||
          item.id.toLowerCase().contains(query) ||
          item.product.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) ||
          item.issue.toLowerCase().contains(query);

      bool matchesFilter;

      switch (_selectedFilter) {
        case 'ALL':
          matchesFilter = true;
          break;

        case 'HIGH':
          matchesFilter = item.risk == 'HIGH';
          break;

        case 'REVIEW':
          matchesFilter = item.risk == 'REVIEW';
          break;

        case 'MEDIUM':
          matchesFilter = item.risk == 'MEDIUM';
          break;

        case 'LOW':
          matchesFilter = item.risk == 'LOW';
          break;

        case 'Pending Review':
          matchesFilter =
              item.status == 'PENDING REVIEW';
          break;

        case 'Assigned':
          matchesFilter =
              item.status == 'ASSIGNED';
          break;

        case 'Awaiting Evidence':
          matchesFilter =
              item.status == 'AWAITING EVIDENCE';
          break;

        case 'Supervisory Review':
          matchesFilter =
              item.status == 'SUPERVISORY REVIEW';
          break;

        case 'Escalated':
          matchesFilter =
              item.status == 'ESCALATED';
          break;

        case 'Resolved':
          matchesFilter =
              item.status == 'RESOLVED';
          break;

        default:
          matchesFilter = true;
      }

      return matchesSearch && matchesFilter;
    }).toList();

    switch (_selectedSort) {
      case 'Priority':
        filtered.sort(
          (a, b) => _priorityValue(a.risk)
              .compareTo(_priorityValue(b.risk)),
        );
        break;

      case 'Newest':
        break;

      case 'Product':
        filtered.sort(
          (a, b) => a.product.compareTo(b.product),
        );
        break;
    }

    return filtered;
  }

  int _priorityValue(String risk) {
    switch (risk) {
      case 'HIGH':
        return 0;
      case 'REVIEW':
        return 1;
      case 'MEDIUM':
        return 2;
      case 'LOW':
        return 3;
      default:
        return 4;
    }
  }

  int get _pendingCount {
    return _cases
        .where(
          (item) =>
              item.status == 'PENDING REVIEW' ||
              item.status == 'AWAITING EVIDENCE',
        )
        .length;
  }

  int get _highRiskCount {
    return _cases
        .where(
          (item) => item.risk == 'HIGH',
        )
        .length;
  }

  int get _assignedCount {
    return _cases
        .where(
          (item) => item.status == 'ASSIGNED',
        )
        .length;
  }

  void _openCase(_InspectorCase item) {
    widget.onCaseSelected?.call(item.id);

    if (widget.onCaseSelected != null) {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectorCaseDetailPage(
          caseId: item.id,
        ),
      ),
    );
  }

  void _showFilterSheet() {
    const filters = [
      'ALL',
      'HIGH',
      'REVIEW',
      'MEDIUM',
      'LOW',
      'Pending Review',
      'Assigned',
      'Awaiting Evidence',
      'Supervisory Review',
      'Escalated',
      'Resolved',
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
                  'Filter cases',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorCasesDarkTextColor,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Narrow the inspection queue by risk or status.',
                  style: TextStyle(
                    fontSize: 10.5,
                    color:
                        inspectorCasesSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: filters.map((filter) {
                    final selected =
                        _selectedFilter == filter;

                    return ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _selectedFilter = filter;
                        });

                        Navigator.of(
                          sheetContext,
                        ).pop();
                      },
                      selectedColor:
                          inspectorCasesPrimaryColor
                              .withValues(alpha: 0.12),
                      backgroundColor:
                          inspectorCasesBackgroundColor,
                      labelStyle: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? inspectorCasesPrimaryColor
                            : inspectorCasesDarkTextColor,
                      ),
                      side: BorderSide(
                        color:
                            inspectorCasesSecondaryTextColor
                                .withValues(alpha: 0.15),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSortSheet() {
    const sorts = [
      'Priority',
      'Newest',
      'Product',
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
                  'Sort cases',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorCasesDarkTextColor,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Choose how your inspection queue is ordered.',
                  style: TextStyle(
                    fontSize: 10.5,
                    color:
                        inspectorCasesSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: 10),
                ...sorts.map(
                  (sort) {
                    final selected =
                        _selectedSort == sort;

                    return ListTile(
                      contentPadding:
                          EdgeInsets.zero,
                      leading: Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected
                            ? inspectorCasesPrimaryColor
                            : inspectorCasesSecondaryTextColor,
                      ),
                      title: Text(
                        sort,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight:
                              FontWeight.w700,
                          color:
                              inspectorCasesDarkTextColor,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedSort = sort;
                        });

                        Navigator.of(
                          sheetContext,
                        ).pop();
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cases = _filteredCases;

    return Scaffold(
      backgroundColor:
          inspectorCasesBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor:
            inspectorCasesDarkTextColor,
        elevation: 0,
        surfaceTintColor: Colors.white,
        titleSpacing: 16,
        title: const Row(
          children: [
            _InspectorCasesHeaderIcon(),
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
                        inspectorCasesDarkTextColor,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'CASE QUEUE',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    color:
                        inspectorCasesSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                tooltip: 'Filters',
                onPressed: _showFilterSheet,
                icon: const Icon(
                  Icons.tune_rounded,
                  size: 22,
                ),
              ),
              Positioned(
                right: 8,
                top: 7,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration:
                      const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopStatus(),
            _buildSearchBar(),
            _buildSummaryStrip(),
            _buildToolbar(),
            Expanded(
              child: cases.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding:
                          const EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        26,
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

  Widget _buildTopStatus() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        12,
        16,
        2,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Inspection Cases',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorCasesDarkTextColor,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Review assigned products and take inspection action.',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color:
                        inspectorCasesSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 7,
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
                  'QUEUE ACTIVE',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        12,
        16,
        10,
      ),
      child: TextField(
        controller: _searchController,
        textInputAction:
            TextInputAction.search,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          hintText:
              'Search case ID, product, category...',
          hintStyle: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color:
                inspectorCasesSecondaryTextColor,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color:
                inspectorCasesPrimaryColor,
            size: 21,
          ),
          suffixIcon:
              _searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed:
                          _searchController.clear,
                      icon: const Icon(
                        Icons.close_rounded,
                        color:
                            inspectorCasesSecondaryTextColor,
                        size: 19,
                      ),
                    )
                  : null,
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(15),
            borderSide: BorderSide(
              color:
                  inspectorCasesSecondaryTextColor
                      .withValues(alpha: 0.08),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: inspectorCasesPrimaryColor,
              width: 1.2,
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(
            vertical: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryStrip() {
    return SizedBox(
      height: 92,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsets.symmetric(
          horizontal: 16,
        ),
        children: [
          _summaryCard(
            label: 'Pending',
            value: _pendingCount.toString(),
            icon: Icons.pending_actions_rounded,
            iconColor: const Color(0xFFE99A00),
            backgroundColor:
                const Color(0xFFFFF5E2),
          ),
          const SizedBox(width: 9),
          _summaryCard(
            label: 'High Risk',
            value: _highRiskCount.toString(),
            icon: Icons.priority_high_rounded,
            iconColor: const Color(0xFFE53935),
            backgroundColor:
                const Color(0xFFFFE9E9),
          ),
          const SizedBox(width: 9),
          _summaryCard(
            label: 'Assigned',
            value: _assignedCount.toString(),
            icon: Icons.assignment_ind_outlined,
            iconColor: const Color(0xFF1976D2),
            backgroundColor:
                const Color(0xFFEAF4FC),
          ),
          const SizedBox(width: 9),
          _summaryCard(
            label: 'Total',
            value: _cases.length.toString(),
            icon: Icons.folder_open_outlined,
            iconColor:
                inspectorCasesPrimaryColor,
            backgroundColor:
                const Color(0xFFEAF4F7),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
  }) {
    return Container(
      width: 132,
      padding: const EdgeInsets.all(12),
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
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 19,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 8),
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
                    fontSize: 20,
                    fontWeight:
                        FontWeight.w900,
                    color: iconColor,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color:
                        inspectorCasesDarkTextColor,
                  ),
                ),
              ],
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
        8,
        16,
        6,
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                const Icon(
                  Icons.folder_copy_outlined,
                  size: 17,
                  color:
                      inspectorCasesPrimaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  '${_filteredCases.length} cases',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorCasesDarkTextColor,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: _showFilterSheet,
            icon: const Icon(
              Icons.filter_alt_outlined,
              size: 15,
            ),
            label: Text(
              _selectedFilter == 'ALL'
                  ? 'Filter'
                  : _selectedFilter,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor:
                  inspectorCasesPrimaryColor,
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              minimumSize: Size.zero,
              tapTargetSize:
                  MaterialTapTargetSize
                      .shrinkWrap,
              side: BorderSide(
                color:
                    inspectorCasesPrimaryColor
                        .withValues(alpha: 0.22),
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(11),
              ),
              textStyle: const TextStyle(
                fontSize: 8.5,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 7),
          InkWell(
            onTap: _showSortSheet,
            borderRadius:
                BorderRadius.circular(11),
            child: Container(
              padding:
                  const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(11),
                border: Border.all(
                  color:
                      inspectorCasesSecondaryTextColor
                          .withValues(alpha: 0.10),
                ),
              ),
              child: const Icon(
                Icons.sort_rounded,
                size: 18,
                color:
                    inspectorCasesDarkTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaseCard(
    _InspectorCase item,
  ) {
    final priorityColor =
        _priorityColor(item.risk);

    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(17),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(17),
        onTap: () => _openCase(item),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            12,
            12,
            9,
            12,
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _productIcon(
                    item.product,
                    priorityColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.id,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight:
                                FontWeight.w900,
                            color:
                                inspectorCasesPrimaryColor,
                            letterSpacing: 0.25,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.product,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight:
                                FontWeight.w900,
                            color:
                                inspectorCasesDarkTextColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.category,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight:
                                FontWeight.w600,
                            color:
                                inspectorCasesSecondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _riskBadge(
                    item.risk,
                    priorityColor,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.fromLTRB(
                  10,
                  9,
                  10,
                  9,
                ),
                decoration: BoxDecoration(
                  color:
                      inspectorCasesBackgroundColor,
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                child: Text(
                  item.issue,
                  maxLines: 2,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    height: 1.35,
                    fontWeight:
                        FontWeight.w700,
                    color:
                        inspectorCasesDarkTextColor,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  _infoChip(
                    Icons.flag_outlined,
                    item.status,
                    _statusColor(item.status),
                  ),
                  _infoChip(
                    Icons.qr_code_scanner_rounded,
                    item.method,
                    inspectorCasesPrimaryColor,
                  ),
                  _infoChip(
                    Icons.person_outline_rounded,
                    item.assignedTo,
                    const Color(0xFF596D77),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_outlined,
                    size: 14,
                    color:
                        inspectorCasesSecondaryTextColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    item.time,
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      color:
                          inspectorCasesSecondaryTextColor,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    item.status == 'RESOLVED'
                        ? 'VIEW CASE'
                        : 'OPEN CASE',
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.3,
                      color:
                          inspectorCasesPrimaryColor,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color:
                        inspectorCasesPrimaryColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _productIcon(
    String product,
    Color accent,
  ) {
    IconData icon = Icons.inventory_2_outlined;

    final value = product.toLowerCase();

    if (value.contains('rice') ||
        value.contains('biscuits')) {
      icon = Icons.ramen_dining_outlined;
    } else if (value.contains('oil')) {
      icon = Icons.opacity_outlined;
    } else if (value.contains('water')) {
      icon = Icons.water_drop_outlined;
    } else if (value.contains('shampoo')) {
      icon = Icons.spa_outlined;
    } else if (value.contains('bulb')) {
      icon = Icons.lightbulb_outline_rounded;
    } else if (value.contains('cleaner') ||
        value.contains('detergent')) {
      icon = Icons.cleaning_services_outlined;
    }

    return Container(
      width: 43,
      height: 47,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: accent.withValues(alpha: 0.14),
        ),
      ),
      child: Icon(
        icon,
        size: 22,
        color: accent,
      ),
    );
  }

  Widget _riskBadge(
    String risk,
    Color color,
  ) {
    IconData icon;

    switch (risk) {
      case 'HIGH':
        icon = Icons.priority_high_rounded;
        break;

      case 'REVIEW':
        icon = Icons.visibility_outlined;
        break;

      case 'MEDIUM':
        icon =
            Icons.remove_circle_outline_rounded;
        break;

      default:
        icon =
            Icons.check_circle_outline_rounded;
    }

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius:
            BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 3),
          Text(
            risk,
            style: TextStyle(
              fontSize: 7.5,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(
    IconData icon,
    String label,
    Color color,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius:
            BorderRadius.circular(9),
        border: Border.all(
          color: color.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            maxLines: 1,
            overflow:
                TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 7.5,
              fontWeight: FontWeight.w800,
              color:
                  inspectorCasesDarkTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Color _priorityColor(String risk) {
    switch (risk) {
      case 'HIGH':
        return const Color(0xFFE53935);

      case 'REVIEW':
        return const Color(0xFFE99A00);

      case 'MEDIUM':
        return const Color(0xFF1976D2);

      case 'LOW':
      default:
        return const Color(0xFF1D8A4B);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'NON-COMPLIANT':
      case 'ESCALATED':
        return const Color(0xFFE53935);

      case 'PENDING REVIEW':
      case 'AWAITING EVIDENCE':
      case 'SUPERVISORY REVIEW':
        return const Color(0xFFE99A00);

      case 'ASSIGNED':
        return const Color(0xFF1976D2);

      case 'RESOLVED':
        return const Color(0xFF1D8A4B);

      default:
        return inspectorCasesPrimaryColor;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color:
                    inspectorCasesPrimaryColor
                        .withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.folder_open_outlined,
                size: 31,
                color:
                    inspectorCasesPrimaryColor,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'No cases found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color:
                    inspectorCasesDarkTextColor,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try changing the search text or selected filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.4,
                color:
                    inspectorCasesSecondaryTextColor,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _selectedFilter = 'ALL';
                  _searchController.clear();
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    inspectorCasesPrimaryColor,
                side: BorderSide(
                  color:
                      inspectorCasesPrimaryColor
                          .withValues(alpha: 0.25),
                ),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(11),
                ),
              ),
              child: const Text(
                'CLEAR FILTERS',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InspectorCasesHeaderIcon
    extends StatelessWidget {
  const _InspectorCasesHeaderIcon();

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
        color: inspectorCasesPrimaryColor,
        size: 23,
      ),
    );
  }
}

class _InspectorCase {
  const _InspectorCase({
    required this.id,
    required this.product,
    required this.category,
    required this.issue,
    required this.risk,
    required this.status,
    required this.method,
    required this.assignedTo,
    required this.time,
  });

  final String id;
  final String product;
  final String category;
  final String issue;
  final String risk;
  final String status;
  final String method;
  final String assignedTo;
  final String time;
}