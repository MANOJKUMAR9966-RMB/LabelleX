import 'package:flutter/material.dart';

class OfficerAssignmentsPage extends StatefulWidget {
  const OfficerAssignmentsPage({
    super.key,
  });

  @override
  State<OfficerAssignmentsPage> createState() =>
      _OfficerAssignmentsPageState();
}

class _OfficerAssignmentsPageState
    extends State<OfficerAssignmentsPage> {
  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color secondaryTextColor =
      Color(0xFF6B7B84);

  String _selectedFilter = 'ALL';

  final List<_Assignment> _assignments = [
    const _Assignment(
      inspectorId: 'INS-1042',
      name: 'Inspector 1042',
      zone: 'Zone A',
      openCases: 5,
      highPriority: 2,
      status: 'ACTIVE',
    ),
    const _Assignment(
      inspectorId: 'INS-1041',
      name: 'Inspector 1041',
      zone: 'Zone B',
      openCases: 4,
      highPriority: 1,
      status: 'ACTIVE',
    ),
    const _Assignment(
      inspectorId: 'INS-1038',
      name: 'Inspector 1038',
      zone: 'Zone C',
      openCases: 6,
      highPriority: 2,
      status: 'ACTIVE',
    ),
    const _Assignment(
      inspectorId: 'INS-1044',
      name: 'Inspector 1044',
      zone: 'Zone D',
      openCases: 2,
      highPriority: 0,
      status: 'AVAILABLE',
    ),
    const _Assignment(
      inspectorId: 'INS-1035',
      name: 'Inspector 1035',
      zone: 'Zone E',
      openCases: 1,
      highPriority: 0,
      status: 'AVAILABLE',
    ),
  ];

  List<_Assignment> get _visibleAssignments {
    switch (_selectedFilter) {
      case 'ACTIVE':
        return _assignments
            .where(
              (item) => item.status == 'ACTIVE',
            )
            .toList();

      case 'AVAILABLE':
        return _assignments
            .where(
              (item) => item.status == 'AVAILABLE',
            )
            .toList();

      case 'HIGH LOAD':
        return _assignments
            .where(
              (item) => item.openCases >= 5,
            )
            .toList();

      case 'ALL':
      default:
        return List<_Assignment>.from(
          _assignments,
        );
    }
  }

  void _showAssignmentDialog() {
    final caseController =
        TextEditingController(
      text: 'MTR-260905-001',
    );

    String selectedInspector =
        _assignments.first.inspectorId;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
            context,
            setDialogState,
          ) {
            return AlertDialog(
              title: const Text(
                'Assign inspection case',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: caseController,
                    decoration:
                        const InputDecoration(
                      labelText: 'Case ID',
                      prefixIcon: Icon(
                        Icons.folder_open_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue:
                        selectedInspector,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Inspector',
                      prefixIcon: Icon(
                        Icons.person_outline_rounded,
                      ),
                    ),
                    items: _assignments
                        .map(
                          (item) =>
                              DropdownMenuItem<
                                  String>(
                            value:
                                item.inspectorId,
                            child: Text(
                              item.inspectorId,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }

                      setDialogState(() {
                        selectedInspector =
                            value;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(
                      dialogContext,
                    ).pop();
                  },
                  child: const Text(
                    'CANCEL',
                  ),
                ),
                FilledButton(
                  onPressed: () {
                    final caseId =
                        caseController.text
                            .trim();

                    Navigator.of(
                      dialogContext,
                    ).pop();

                    _showMessage(
                      caseId.isEmpty
                          ? 'Case ID is required.'
                          : '$caseId assigned to $selectedInspector.',
                    );
                  },
                  child: const Text(
                    'ASSIGN',
                  ),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      caseController.dispose();
    });
  }

  void _showInspectorDetails(
    _Assignment assignment,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              4,
              20,
              24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: darkTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  assignment.inspectorId,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 18),
                _detailRow(
                  'Zone',
                  assignment.zone,
                  Icons.location_on_outlined,
                ),
                _detailRow(
                  'Open cases',
                  '${assignment.openCases}',
                  Icons.folder_open_outlined,
                ),
                _detailRow(
                  'High priority',
                  '${assignment.highPriority}',
                  Icons.priority_high_rounded,
                ),
                _detailRow(
                  'Availability',
                  assignment.status,
                  Icons.person_outline_rounded,
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(
                        sheetContext,
                      ).pop();

                      _showMessage(
                        'Assignment management opened for ${assignment.inspectorId}.',
                      );
                    },
                    child: const Text(
                      'MANAGE WORKLOAD',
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
    final assignments = _visibleAssignments;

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
              'Assignments',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Inspector workload management',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'New assignment',
            onPressed: _showAssignmentDialog,
            icon: const Icon(
              Icons.add_task_rounded,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildOverview(),
            _buildFilters(),
            Expanded(
              child: assignments.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding:
                          const EdgeInsets.fromLTRB(
                        16,
                        5,
                        16,
                        24,
                      ),
                      itemCount:
                          assignments.length,
                      separatorBuilder:
                          (_, _) =>
                              const SizedBox(
                        height: 10,
                      ),
                      itemBuilder:
                          (context, index) {
                        return _buildAssignmentCard(
                          assignments[index],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _showAssignmentDialog,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(
          Icons.assignment_turned_in_outlined,
        ),
        label: const Text(
          'ASSIGN CASE',
        ),
      ),
    );
  }

  Widget _buildOverview() {
    final active = _assignments
        .where(
          (item) => item.status == 'ACTIVE',
        )
        .length;

    final available = _assignments
        .where(
          (item) => item.status == 'AVAILABLE',
        )
        .length;

    final totalCases = _assignments.fold<int>(
      0,
      (sum, item) => sum + item.openCases,
    );

    final highPriority =
        _assignments.fold<int>(
      0,
      (sum, item) => sum + item.highPriority,
    );

    return SizedBox(
      height: 104,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsets.fromLTRB(
          16,
          5,
          16,
          10,
        ),
        children: [
          _summaryCard(
            value: '$active',
            label: 'Active',
            icon:
                Icons.groups_outlined,
            color: primaryColor,
          ),
          _summaryCard(
            value: '$available',
            label: 'Available',
            icon:
                Icons.person_add_alt_1_outlined,
            color: Colors.green,
          ),
          _summaryCard(
            value: '$totalCases',
            label: 'Open cases',
            icon:
                Icons.folder_open_outlined,
            color: Colors.indigo,
          ),
          _summaryCard(
            value: '$highPriority',
            label: 'High priority',
            icon:
                Icons.priority_high_rounded,
            color: Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 125,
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
              color: color.withValues(
                alpha: 0.08,
              ),
              borderRadius:
                  BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: color,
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
                  fontSize: 8,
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

  Widget _buildFilters() {
    const filters = [
      'ALL',
      'ACTIVE',
      'AVAILABLE',
      'HIGH LOAD',
    ];

    return SizedBox(
      height: 45,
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

  Widget _buildAssignmentCard(
    _Assignment assignment,
  ) {
    final isAvailable =
        assignment.status == 'AVAILABLE';

    final loadColor =
        assignment.openCases >= 5
            ? Colors.red
            : assignment.openCases >= 3
                ? Colors.orange
                : Colors.green;

    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(18),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(18),
        onTap: () {
          _showInspectorDetails(
            assignment,
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: primaryColor
                          .withValues(
                        alpha: 0.08,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          assignment.name,
                          style:
                              const TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                FontWeight.w900,
                            color: darkTextColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${assignment.inspectorId} • ${assignment.zone}',
                          style:
                              const TextStyle(
                            fontSize: 9,
                            fontWeight:
                                FontWeight.w600,
                            color:
                                secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration:
                        BoxDecoration(
                      color: isAvailable
                          ? Colors.green
                              .withValues(
                              alpha: 0.08,
                            )
                          : primaryColor
                              .withValues(
                              alpha: 0.08,
                            ),
                      borderRadius:
                          BorderRadius.circular(
                        999,
                      ),
                    ),
                    child: Text(
                      assignment.status,
                      style: TextStyle(
                        fontSize: 7,
                        fontWeight:
                            FontWeight.w900,
                        color: isAvailable
                            ? Colors.green
                            : primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: _workloadMetric(
                      label: 'Open cases',
                      value:
                          '${assignment.openCases}',
                      color: loadColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _workloadMetric(
                      label: 'High priority',
                      value:
                          '${assignment.highPriority}',
                      color: assignment
                                  .highPriority >
                              0
                          ? Colors.red
                          : Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _workloadMetric(
                      label: 'Zone',
                      value:
                          assignment.zone,
                      color: primaryColor,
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

  Widget _workloadMetric({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius:
            BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow:
                TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 7.5,
              fontWeight: FontWeight.w600,
              color: secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: secondaryTextColor,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: secondaryTextColor,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: darkTextColor,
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
              Icons.groups_outlined,
              size: 48,
              color: primaryColor,
            ),
            SizedBox(height: 12),
            Text(
              'No inspectors found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'There are no inspectors matching the selected filter.',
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

class _Assignment {
  const _Assignment({
    required this.inspectorId,
    required this.name,
    required this.zone,
    required this.openCases,
    required this.highPriority,
    required this.status,
  });

  final String inspectorId;
  final String name;
  final String zone;
  final int openCases;
  final int highPriority;
  final String status;
}