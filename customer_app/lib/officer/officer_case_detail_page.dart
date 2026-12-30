import 'package:flutter/material.dart';

class OfficerCaseDetailPage extends StatefulWidget {
  const OfficerCaseDetailPage({
    super.key,
    this.caseId = 'MTR-260905-001',
  });

  final String caseId;

  @override
  State<OfficerCaseDetailPage> createState() =>
      _OfficerCaseDetailPageState();
}

class _OfficerCaseDetailPageState
    extends State<OfficerCaseDetailPage> {
  static const Color primaryColor =
      Color(0xFF176B87);

  static const Color backgroundColor =
      Color(0xFFF5F9FB);

  static const Color darkTextColor =
      Color(0xFF163746);

  static const Color secondaryTextColor =
      Color(0xFF6B7B84);

  String _status = 'SUPERVISORY REVIEW';

  void _changeStatus() {
    const statuses = [
      'PENDING REVIEW',
      'ASSIGNED',
      'AWAITING EVIDENCE',
      'SUPERVISORY REVIEW',
      'RESOLVED',
      'ESCALATED',
    ];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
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
                  'Update case status',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: darkTextColor,
                  ),
                ),
                const SizedBox(height: 10),
                ...statuses.map(
                  (status) => ListTile(
                    contentPadding:
                        EdgeInsets.zero,
                    leading: Icon(
                      _status == status
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: _status == status
                          ? primaryColor
                          : secondaryTextColor,
                    ),
                    title: Text(
                      status,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: darkTextColor,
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
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showActionMessage(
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

  void _showAssignmentDialog() {
    final controller =
        TextEditingController(
      text: 'INS-1042',
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Assign inspector',
          ),
          content: TextField(
            controller: controller,
            decoration:
                const InputDecoration(
              labelText: 'Inspector ID',
              prefixIcon: Icon(
                Icons.person_outline_rounded,
              ),
            ),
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
                final inspector =
                    controller.text.trim();

                Navigator.of(
                  dialogContext,
                ).pop();

                _showActionMessage(
                  inspector.isEmpty
                      ? 'Inspector assignment was not changed.'
                      : 'Case assigned to $inspector.',
                );
              },
              child: const Text(
                'ASSIGN',
              ),
            ),
          ],
        );
      },
    ).then((_) {
      controller.dispose();
    });
  }

  void _showEscalationDialog() {
    final controller =
        TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Escalate case',
          ),
          content: TextField(
            controller: controller,
            maxLines: 4,
            decoration:
                const InputDecoration(
              labelText:
                  'Reason for escalation',
              hintText:
                  'Enter supervisory escalation reason',
              alignLabelWithHint: true,
            ),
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
                final reason =
                    controller.text.trim();

                Navigator.of(
                  dialogContext,
                ).pop();

                _showActionMessage(
                  reason.isEmpty
                      ? 'Escalation reason is required.'
                      : 'Case escalation recorded.',
                );
              },
              child: const Text(
                'ESCALATE',
              ),
            ),
          ],
        );
      },
    ).then((_) {
      controller.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: darkTextColor,
        elevation: 0,
        title: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Officer Case Detail',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: darkTextColor,
              ),
            ),
            Text(
              widget.caseId,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Change status',
            onPressed: _changeStatus,
            icon: const Icon(
              Icons.sync_alt_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.fromLTRB(
            16,
            8,
            16,
            32,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildRiskCard(),
              const SizedBox(height: 18),
              _sectionTitle(
                'Case overview',
                'Supervisory view of the inspection case',
              ),
              const SizedBox(height: 10),
              _buildOverviewCard(),
              const SizedBox(height: 18),
              _sectionTitle(
                'Inspector activity',
                'Current field inspection information',
              ),
              const SizedBox(height: 10),
              _buildInspectorCard(),
              const SizedBox(height: 18),
              _sectionTitle(
                'Automated screening',
                'Assistive signals available to the supervisory officer',
              ),
              const SizedBox(height: 10),
              _buildScreeningCard(),
              const SizedBox(height: 18),
              _sectionTitle(
                'Supervisory findings',
                'Issues requiring oversight',
              ),
              const SizedBox(height: 10),
              _finding(
                title: 'Quantity declaration',
                detail:
                    'Detected declaration requires confirmation against physical evidence.',
                severity: 'HIGH',
                icon:
                    Icons.inventory_2_outlined,
                color: Colors.red,
              ),
              const SizedBox(height: 10),
              _finding(
                title: 'Evidence completeness',
                detail:
                    'Image and OCR evidence are available. Physical inspection confirmation is pending.',
                severity: 'REVIEW',
                icon:
                    Icons.folder_open_outlined,
                color: Colors.orange,
              ),
              const SizedBox(height: 10),
              _finding(
                title: 'Barcode signal',
                detail:
                    'Barcode was detected as a supplementary verification signal.',
                severity: 'INFO',
                icon:
                    Icons.qr_code_2_rounded,
                color: primaryColor,
              ),
              const SizedBox(height: 18),
              _sectionTitle(
                'Supervisory actions',
                'Actions available at officer level',
              ),
              const SizedBox(height: 10),
              _buildActions(),
              const SizedBox(height: 18),
              _sectionTitle(
                'Case timeline',
                'Traceable supervisory events',
              ),
              const SizedBox(height: 10),
              _buildTimeline(),
              const SizedBox(height: 18),
              _buildAccountabilityNotice(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: primaryColor
                  .withValues(alpha: 0.08),
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.folder_special_outlined,
              size: 26,
              color: primaryColor,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Packaged Rice',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: darkTextColor,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Food Commodity',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          _statusBadge(),
        ],
      ),
    );
  }

  Widget _statusBadge() {
    final color = _status == 'ESCALATED'
        ? Colors.red
        : _status == 'RESOLVED'
            ? Colors.green
            : primaryColor;

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.08,
        ),
        borderRadius:
            BorderRadius.circular(999),
      ),
      child: Text(
        _status,
        style: TextStyle(
          fontSize: 7,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _buildRiskCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.red.withValues(
          alpha: 0.045,
        ),
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: Colors.red.withValues(
            alpha: 0.12,
          ),
        ),
      ),
      child: const Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.priority_high_rounded,
            color: Colors.red,
            size: 22,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'HIGH PRIORITY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: darkTextColor,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Multiple review signals require supervisory attention before final case closure.',
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.4,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: darkTextColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 10,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCard() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _infoRow(
            'Case ID',
            widget.caseId,
            Icons.tag_outlined,
          ),
          _infoRow(
            'Product',
            'Packaged Rice',
            Icons.inventory_2_outlined,
          ),
          _infoRow(
            'Category',
            'Food Commodity',
            Icons.category_outlined,
          ),
          _infoRow(
            'Source',
            'Customer Verification',
            Icons.person_search_outlined,
          ),
          _infoRow(
            'Created',
            '05 Sep 2026 • 09:12 AM',
            Icons.schedule_outlined,
          ),
          _infoRow(
            'Current status',
            _status,
            Icons.sync_alt_rounded,
            last: true,
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value,
    IconData icon, {
    bool last = false,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical: 10,
      ),
      decoration: last
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: secondaryTextColor
                      .withValues(
                    alpha: 0.07,
                  ),
                ),
              ),
            ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: secondaryTextColor,
          ),
          const SizedBox(width: 9),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: secondaryTextColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: darkTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primaryColor
                      .withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INS-1042',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            FontWeight.w900,
                        color: darkTextColor,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Assigned Inspector',
                      style: TextStyle(
                        fontSize: 9.5,
                        color:
                            secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.green
                      .withValues(alpha: 0.08),
                  borderRadius:
                      BorderRadius.circular(
                    999,
                  ),
                ),
                child: const Text(
                  'ACTIVE',
                  style: TextStyle(
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                    color: Colors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          const Row(
            children: [
              Expanded(
                child: _SmallMetric(
                  label: 'Evidence',
                  value: '04',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _SmallMetric(
                  label: 'Findings',
                  value: '03',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _SmallMetric(
                  label: 'Updates',
                  value: '06',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScreeningCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _signalRow(
            'OCR extraction',
            'AVAILABLE',
            Icons.document_scanner_outlined,
            primaryColor,
          ),
          _signalRow(
            'Declaration parser',
            'AVAILABLE',
            Icons.data_object_rounded,
            primaryColor,
          ),
          _signalRow(
            'Rule engine',
            'REVIEW',
            Icons.rule_outlined,
            Colors.orange,
          ),
          _signalRow(
            'Barcode signal',
            'DETECTED',
            Icons.qr_code_2_rounded,
            primaryColor,
          ),
          _signalRow(
            'Visual analysis',
            'REVIEW',
            Icons.image_search_outlined,
            Colors.orange,
            last: true,
          ),
        ],
      ),
    );
  }

  Widget _signalRow(
    String title,
    String value,
    IconData icon,
    Color color, {
    bool last = false,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical: 9,
      ),
      decoration: last
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: secondaryTextColor
                      .withValues(
                    alpha: 0.07,
                  ),
                ),
              ),
            ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: darkTextColor,
              ),
            ),
          ),
          Text(
            value,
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

  Widget _finding({
    required String title,
    required String detail,
    required String severity,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(
            alpha: 0.10,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: color.withValues(
                alpha: 0.07,
              ),
              borderRadius:
                  BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 19,
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight:
                              FontWeight.w900,
                          color: darkTextColor,
                        ),
                      ),
                    ),
                    Text(
                      severity,
                      style: TextStyle(
                        fontSize: 7,
                        fontWeight:
                            FontWeight.w900,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 9.5,
                    height: 1.4,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _actionButton(
                title: 'Assign Inspector',
                icon:
                    Icons.assignment_ind_outlined,
                onTap:
                    _showAssignmentDialog,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _actionButton(
                title: 'Escalate',
                icon:
                    Icons.trending_up_rounded,
                onTap:
                    _showEscalationDialog,
                danger: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              _showActionMessage(
                'Supervisory review recorded for ${widget.caseId}.',
              );
            },
            icon: const Icon(
              Icons.verified_outlined,
              size: 18,
            ),
            label: const Text(
              'RECORD SUPERVISORY REVIEW',
            ),
            style:
                OutlinedButton.styleFrom(
              minimumSize:
                  const Size.fromHeight(48),
              foregroundColor: primaryColor,
              side: const BorderSide(
                color: primaryColor,
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  13,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    final color =
        danger ? Colors.red : primaryColor;

    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 18,
      ),
      label: Text(
        title,
        textAlign: TextAlign.center,
      ),
      style:
          OutlinedButton.styleFrom(
        minimumSize:
            const Size.fromHeight(48),
        foregroundColor: color,
        side: BorderSide(
          color: color.withValues(
            alpha: 0.55,
          ),
        ),
        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(13),
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _timeline(
            time: '09:12 AM',
            title: 'Case created',
            detail:
                'Customer verification generated the inspection case.',
          ),
          _timeline(
            time: '09:13 AM',
            title: 'Automated screening',
            detail:
                'OCR and rule-based signals were generated.',
          ),
          _timeline(
            time: '09:14 AM',
            title: 'Inspector assigned',
            detail:
                'Case assigned to INS-1042.',
          ),
          _timeline(
            time: '10:06 AM',
            title: 'Inspector review',
            detail:
                'Evidence and findings submitted for supervisory oversight.',
          ),
          _timeline(
            time: 'Current',
            title: 'Supervisory review',
            detail:
                'Officer decision is pending.',
            last: true,
          ),
        ],
      ),
    );
  }

  Widget _timeline({
    required String time,
    required String title,
    required String detail,
    bool last = false,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 55,
          child: Text(
            time,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: secondaryTextColor,
            ),
          ),
        ),
        Column(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration:
                  const BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
              ),
            ),
            if (!last)
              Container(
                width: 1.5,
                height: 42,
                color: primaryColor
                    .withValues(
                  alpha: 0.14,
                ),
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding:
                const EdgeInsets.only(
              bottom: 10,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight:
                        FontWeight.w800,
                    color: darkTextColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.35,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountabilityNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primaryColor.withValues(
          alpha: 0.055,
        ),
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: primaryColor.withValues(
            alpha: 0.12,
          ),
        ),
      ),
      child: const Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.admin_panel_settings_outlined,
            size: 19,
            color: primaryColor,
          ),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Automated signals support supervisory review but do not replace authorized officer judgement. Final case disposition remains accountable to the appropriate authority.',
              style: TextStyle(
                fontSize: 9.5,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: secondaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallMetric extends StatelessWidget {
  const _SmallMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 9,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9FB),
        borderRadius:
            BorderRadius.circular(11),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFF163746),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 7.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7B84),
            ),
          ),
        ],
      ),
    );
  }
}