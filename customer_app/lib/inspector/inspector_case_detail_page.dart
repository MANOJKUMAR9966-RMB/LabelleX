import 'package:flutter/material.dart';

import 'inspector_action_page.dart';
import 'inspector_evidence_page.dart';

const Color inspectorCaseDetailPrimaryColor =
    Color(0xFF176B87);

const Color inspectorCaseDetailDarkTextColor =
    Color(0xFF163746);

const Color inspectorCaseDetailSecondaryTextColor =
    Color(0xFF6B7B84);

const Color inspectorCaseDetailBackgroundColor =
    Color(0xFFF5F9FB);

class InspectorCaseDetailPage extends StatefulWidget {
  const InspectorCaseDetailPage({
    super.key,
    this.caseId = 'MTR-260905-001',
  });

  final String caseId;

  @override
  State<InspectorCaseDetailPage> createState() =>
      _InspectorCaseDetailPageState();
}

class _InspectorCaseDetailPageState
    extends State<InspectorCaseDetailPage> {
  String _status = 'PENDING REVIEW';

  final List<_ViolationItem> _violations = const [
    _ViolationItem(
      title: 'MRP declaration missing',
      severity: 'HIGH',
    ),
    _ViolationItem(
      title: 'Date of manufacture not found',
      severity: 'HIGH',
    ),
    _ViolationItem(
      title: 'Incomplete manufacturer address',
      severity: 'REVIEW',
    ),
  ];

  final List<_EvidenceItem> _evidence = const [
    _EvidenceItem(
      label: 'Front label',
      icon: Icons.inventory_2_outlined,
    ),
    _EvidenceItem(
      label: 'Back label',
      icon: Icons.image_outlined,
    ),
    _EvidenceItem(
      label: 'Barcode',
      icon: Icons.qr_code_2_rounded,
    ),
    _EvidenceItem(
      label: 'Label detail',
      icon: Icons.document_scanner_outlined,
    ),
  ];

  void _openEvidence() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectorEvidencePage(
          caseId: widget.caseId,
        ),
      ),
    );
  }

  void _openAction() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InspectorActionPage(
          caseId: widget.caseId,
        ),
      ),
    );
  }

  void _showStatusSheet() {
    const statuses = [
      'PENDING REVIEW',
      'ASSIGNED',
      'AWAITING EVIDENCE',
      'SUPERVISORY REVIEW',
      'RESOLVED',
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
                  'Case status',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorCaseDetailDarkTextColor,
                  ),
                ),
                const SizedBox(height: 12),
                ...statuses.map(
                  (status) {
                    final selected =
                        _status == status;

                    return ListTile(
                      contentPadding:
                          EdgeInsets.zero,
                      leading: Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected
                            ? inspectorCaseDetailPrimaryColor
                            : inspectorCaseDetailSecondaryTextColor,
                      ),
                      title: Text(
                        status,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight:
                              FontWeight.w700,
                          color:
                              inspectorCaseDetailDarkTextColor,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _status = status;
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

  void _addRemarks() {
    final controller =
        TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Inspector Remarks',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color:
                  inspectorCaseDetailDarkTextColor,
            ),
          ),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration:
                const InputDecoration(
              hintText:
                  'Enter inspection remark...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                controller.dispose();
                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () {
                controller.dispose();
                Navigator.of(
                  dialogContext,
                ).pop();

                _showMessage(
                  'Inspection remark recorded.',
                );
              },
              style:
                  FilledButton.styleFrom(
                backgroundColor:
                    inspectorCaseDetailPrimaryColor,
              ),
              child: const Text(
                'SAVE REMARK',
              ),
            ),
          ],
        );
      },
    );
  }

  void _markAsVerified() {
    setState(() {
      _status = 'RESOLVED';
    });

    _showMessage(
      'Case marked as verified.',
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
          margin:
              const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            92,
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),
        ),
      );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'RESOLVED':
        return const Color(0xFF1D8A4B);

      case 'SUPERVISORY REVIEW':
        return const Color(0xFFE99A00);

      case 'AWAITING EVIDENCE':
        return const Color(0xFFE99A00);

      case 'ASSIGNED':
        return const Color(0xFF1976D2);

      case 'PENDING REVIEW':
      default:
        return const Color(0xFFE53935);
    }
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'HIGH':
        return const Color(0xFFE53935);

      case 'REVIEW':
        return const Color(0xFFE99A00);

      default:
        return inspectorCaseDetailPrimaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          inspectorCaseDetailBackgroundColor,
      appBar: AppBar(
        backgroundColor:
            inspectorCaseDetailBackgroundColor,
        foregroundColor:
            inspectorCaseDetailDarkTextColor,
        elevation: 0,
        surfaceTintColor:
            inspectorCaseDetailBackgroundColor,
        centerTitle: true,
        title: const Text(
          'Case Details',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color:
                inspectorCaseDetailDarkTextColor,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Case status',
            onPressed: _showStatusSheet,
            icon: const Icon(
              Icons.bookmark_border_rounded,
              size: 22,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            12,
            2,
            12,
            118,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildCaseHeader(),
              const SizedBox(height: 12),
              _buildCaseMetadata(),
              const SizedBox(height: 16),
              _buildSectionLabel(
                'Detected Violations',
              ),
              const SizedBox(height: 7),
              _buildViolations(),
              const SizedBox(height: 16),
              _buildSectionLabel(
                'Evidence',
              ),
              const SizedBox(height: 7),
              _buildEvidenceGallery(),
              const SizedBox(height: 16),
              _buildInspectionWorkflow(),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          _buildBottomActions(),
    );
  }

  Widget _buildCaseHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        10,
        10,
        10,
        11,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE3EAEE),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _productVisual(),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  widget.caseId == 'MTR-260905-001'
                      ? 'LM-2026-00123'
                      : widget.caseId,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorCaseDetailDarkTextColor,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'XYZ Cooking Oil',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color:
                        inspectorCaseDetailDarkTextColor,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'ABC Foods Pvt. Ltd.',
                  style: TextStyle(
                    fontSize: 8.8,
                    fontWeight: FontWeight.w600,
                    color:
                        inspectorCaseDetailSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _statusBadge(),
        ],
      ),
    );
  }

  Widget _productVisual() {
    return Container(
      width: 44,
      height: 51,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6DE),
        borderRadius:
            BorderRadius.circular(11),
        border: Border.all(
          color: const Color(0xFFF2E6BF),
        ),
      ),
      child: const Icon(
        Icons.water_drop_outlined,
        size: 24,
        color: Color(0xFFB78200),
      ),
    );
  }

  Widget _statusBadge() {
    final color = _statusColor(_status);

    final label = _status == 'PENDING REVIEW'
        ? 'Non-Compliant'
        : _status == 'RESOLVED'
            ? 'Compliant'
            : 'Under Review';

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.10,
        ),
        borderRadius:
            BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 7.2,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _buildCaseMetadata() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE3EAEE),
        ),
      ),
      child: Column(
        children: [
          _metadataRow(
            'Date',
            '09 Sep 2026, 10:30 AM',
            Icons.calendar_today_outlined,
          ),
          _metadataRow(
            'Location',
            'Vijayawada, AP',
            Icons.location_on_outlined,
          ),
          _metadataRow(
            'Source',
            'Consumer Scan',
            Icons.qr_code_scanner_rounded,
          ),
          _metadataRow(
            'Status',
            _status == 'PENDING REVIEW'
                ? 'Under Inspection'
                : _status,
            Icons.sync_alt_rounded,
            last: true,
          ),
        ],
      ),
    );
  }

  Widget _metadataRow(
    String label,
    String value,
    IconData icon, {
    bool last = false,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      decoration: last
          ? null
          : const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Color(0xFFEAEFF2),
                ),
              ),
            ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 13,
            color:
                inspectorCaseDetailSecondaryTextColor,
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                color:
                    inspectorCaseDetailSecondaryTextColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 8.7,
                fontWeight: FontWeight.w800,
                color:
                    inspectorCaseDetailDarkTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w900,
        color:
            inspectorCaseDetailDarkTextColor,
      ),
    );
  }

  Widget _buildViolations() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F0),
        borderRadius:
            BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFFFDDDD),
        ),
      ),
      child: Column(
        children: _violations
            .map(_violationRow)
            .toList(),
      ),
    );
  }

  Widget _violationRow(
    _ViolationItem item,
  ) {
    final color =
        _severityColor(item.severity);

    return Padding(
      padding:
          const EdgeInsets.fromLTRB(
        9,
        6,
        9,
        6,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.severity == 'HIGH'
                  ? Icons.priority_high_rounded
                  : Icons.remove_rounded,
              color: Colors.white,
              size: 10,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              item.title,
              style: TextStyle(
                fontSize: 8.7,
                height: 1.2,
                fontWeight:
                    FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceGallery() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE3EAEE),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _evidenceTile(
              _evidence[0],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _evidenceTile(
              _evidence[1],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _evidenceTile(
              _evidence[2],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _evidenceOverflowTile(),
          ),
        ],
      ),
    );
  }

  Widget _evidenceTile(
    _EvidenceItem item,
  ) {
    return InkWell(
      onTap: _openEvidence,
      borderRadius:
          BorderRadius.circular(9),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F7),
          borderRadius:
              BorderRadius.circular(9),
          border: Border.all(
            color: const Color(0xFFE0E7EA),
          ),
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              item.icon,
              size: 21,
              color:
                  inspectorCaseDetailPrimaryColor,
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 6.5,
                fontWeight:
                    FontWeight.w700,
                color:
                    inspectorCaseDetailSecondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _evidenceOverflowTile() {
    return InkWell(
      onTap: _openEvidence,
      borderRadius:
          BorderRadius.circular(9),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFFE4E8EA),
          borderRadius:
              BorderRadius.circular(9),
        ),
        child: const Center(
          child: Text(
            '+2',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color:
                  inspectorCaseDetailSecondaryTextColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInspectionWorkflow() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE3EAEE),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color:
                      inspectorCaseDetailPrimaryColor
                          .withValues(
                    alpha: 0.09,
                  ),
                  borderRadius:
                      BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  size: 17,
                  color:
                      inspectorCaseDetailPrimaryColor,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inspection workflow',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight:
                            FontWeight.w900,
                        color:
                            inspectorCaseDetailDarkTextColor,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Review evidence and record the inspection decision.',
                      style: TextStyle(
                        fontSize: 7.8,
                        fontWeight:
                            FontWeight.w600,
                        color:
                            inspectorCaseDetailSecondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          InkWell(
            onTap: _openEvidence,
            borderRadius:
                BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color:
                    inspectorCaseDetailBackgroundColor,
                borderRadius:
                    BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.document_scanner_outlined,
                    size: 16,
                    color:
                        inspectorCaseDetailPrimaryColor,
                  ),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Review case evidence',
                      style: TextStyle(
                        fontSize: 8.7,
                        fontWeight:
                            FontWeight.w800,
                        color:
                            inspectorCaseDetailDarkTextColor,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color:
                        inspectorCaseDetailSecondaryTextColor,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 7),
          InkWell(
            onTap: _openAction,
            borderRadius:
                BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color:
                    inspectorCaseDetailBackgroundColor,
                borderRadius:
                    BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.fact_check_outlined,
                    size: 16,
                    color:
                        inspectorCaseDetailPrimaryColor,
                  ),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Record inspection action',
                      style: TextStyle(
                        fontSize: 8.7,
                        fontWeight:
                            FontWeight.w800,
                        color:
                            inspectorCaseDetailDarkTextColor,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color:
                        inspectorCaseDetailSecondaryTextColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          10,
          8,
          10,
          9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 16,
              offset: const Offset(0, -4),
              color:
                  Colors.black.withValues(
                alpha: 0.07,
              ),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _addRemarks,
                style:
                    OutlinedButton.styleFrom(
                  minimumSize:
                      const Size.fromHeight(45),
                  foregroundColor:
                      inspectorCaseDetailPrimaryColor,
                  side: const BorderSide(
                    color:
                        inspectorCaseDetailPrimaryColor,
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                ),
                child: const Text(
                  'Add Remarks',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight:
                        FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: _markAsVerified,
                style:
                    FilledButton.styleFrom(
                  minimumSize:
                      const Size.fromHeight(45),
                  backgroundColor:
                      inspectorCaseDetailPrimaryColor,
                  foregroundColor: Colors.white,
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                ),
                child: const Text(
                  'Mark as Verified',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight:
                        FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViolationItem {
  const _ViolationItem({
    required this.title,
    required this.severity,
  });

  final String title;
  final String severity;
}

class _EvidenceItem {
  const _EvidenceItem({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}