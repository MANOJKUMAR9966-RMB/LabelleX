import 'package:flutter/material.dart';

const Color inspectorActionPrimaryColor =
    Color(0xFF176B87);

const Color inspectorActionDarkTextColor =
    Color(0xFF163746);

const Color inspectorActionSecondaryTextColor =
    Color(0xFF6B7B84);

const Color inspectorActionBackgroundColor =
    Color(0xFFF5F9FB);

class InspectorActionPage extends StatefulWidget {
  const InspectorActionPage({
    super.key,
    this.caseId = 'MTR-260905-001',
  });

  final String caseId;

  @override
  State<InspectorActionPage> createState() =>
      _InspectorActionPageState();
}

class _InspectorActionPageState
    extends State<InspectorActionPage> {
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final TextEditingController _observationController =
      TextEditingController();

  final TextEditingController _actionController =
      TextEditingController();

  String _decision = 'REVIEW REQUIRED';
  String _actionType = 'No enforcement action';
  bool _physicalInspectionCompleted = false;
  bool _evidenceReviewed = true;
  bool _confirmSubmission = false;

  final List<String> _decisions = const [
    'COMPLIANT',
    'REVIEW REQUIRED',
    'NON-COMPLIANT',
    'ESCALATE',
  ];

  final List<String> _actionTypes = const [
    'No enforcement action',
    'Record observation',
    'Request additional evidence',
    'Issue inspection direction',
    'Escalate to supervisory officer',
  ];

  @override
  void dispose() {
    _observationController.dispose();
    _actionController.dispose();
    super.dispose();
  }

  void _submitDecision() {
    FocusManager.instance.primaryFocus?.unfocus();

    final valid =
        _formKey.currentState?.validate() ?? false;

    if (!valid) {
      return;
    }

    if (!_evidenceReviewed) {
      _showMessage(
        'Complete evidence review before submitting the decision.',
      );
      return;
    }

    if (!_physicalInspectionCompleted) {
      _showMessage(
        'Confirm whether the required physical inspection has been completed.',
      );
      return;
    }

    if (!_confirmSubmission) {
      _showConfirmationDialog();
      return;
    }

    _showSuccessDialog();
  }

  void _showConfirmationDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Submit inspection decision?',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: inspectorActionDarkTextColor,
            ),
          ),
          content: Text(
            'Case ${widget.caseId} will be recorded with the decision "$_decision".',
            style: const TextStyle(
              height: 1.45,
              color:
                  inspectorActionSecondaryTextColor,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();

                setState(() {
                  _confirmSubmission = true;
                });

                _showSuccessDialog();
              },
              style: FilledButton.styleFrom(
                backgroundColor:
                    inspectorActionPrimaryColor,
              ),
              child: const Text('CONFIRM'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.green.withValues(
                alpha: 0.10,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_outline_rounded,
              color: Colors.green,
              size: 34,
            ),
          ),
          title: const Text(
            'Decision recorded',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: inspectorActionDarkTextColor,
            ),
          ),
          content: const Text(
            'The inspector decision and supporting observations have been added to the case record.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color:
                  inspectorActionSecondaryTextColor,
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              style: FilledButton.styleFrom(
                backgroundColor:
                    inspectorActionPrimaryColor,
                minimumSize:
                    const Size.fromHeight(44),
              ),
              child: const Text('DONE'),
            ),
          ],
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

  void _showDecisionSheet() {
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
                  'Inspection decision',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color:
                        inspectorActionDarkTextColor,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Select the current inspector conclusion.',
                  style: TextStyle(
                    fontSize: 11,
                    color:
                        inspectorActionSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: 12),
                ..._decisions.map(
                  (decision) {
                    final selected =
                        _decision == decision;

                    return ListTile(
                      contentPadding:
                          EdgeInsets.zero,
                      leading: Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected
                            ? inspectorActionPrimaryColor
                            : inspectorActionSecondaryTextColor,
                      ),
                      title: Text(
                        decision,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight:
                              FontWeight.w700,
                          color:
                              inspectorActionDarkTextColor,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _decision = decision;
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

  void _showActionTypeSheet() {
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
                  'Action / follow-up',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color:
                        inspectorActionDarkTextColor,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose the follow-up recorded against this case.',
                  style: TextStyle(
                    fontSize: 11,
                    color:
                        inspectorActionSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: 12),
                ..._actionTypes.map(
                  (action) {
                    final selected =
                        _actionType == action;

                    return ListTile(
                      contentPadding:
                          EdgeInsets.zero,
                      leading: Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected
                            ? inspectorActionPrimaryColor
                            : inspectorActionSecondaryTextColor,
                      ),
                      title: Text(
                        action,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              FontWeight.w700,
                          color:
                              inspectorActionDarkTextColor,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _actionType = action;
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
    return Scaffold(
      backgroundColor:
          inspectorActionBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Inspection Action',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color:
                    inspectorActionDarkTextColor,
              ),
            ),
            Text(
              widget.caseId,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color:
                    inspectorActionSecondaryTextColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Decision guidance',
            onPressed: _showGuidance,
            icon: const Icon(
              Icons.info_outline_rounded,
              color:
                  inspectorActionDarkTextColor,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              120,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                _buildCaseSummary(),
                const SizedBox(height: 16),
                _buildReadinessCard(),
                const SizedBox(height: 18),
                _buildSectionTitle(
                  'Inspector decision',
                  'Record the accountable conclusion for this inspection.',
                ),
                const SizedBox(height: 10),
                _buildDecisionCard(),
                const SizedBox(height: 18),
                _buildSectionTitle(
                  'Inspection observation',
                  'Capture what the inspector observed or verified.',
                ),
                const SizedBox(height: 10),
                _buildObservationCard(),
                const SizedBox(height: 18),
                _buildSectionTitle(
                  'Follow-up action',
                  'Record the operational action associated with the case.',
                ),
                const SizedBox(height: 10),
                _buildActionCard(),
                const SizedBox(height: 18),
                _buildSectionTitle(
                  'Submission checks',
                  'Confirm the required review conditions before recording the decision.',
                ),
                const SizedBox(height: 10),
                _buildSubmissionChecks(),
                const SizedBox(height: 18),
                _buildAuditNotice(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar:
          _buildBottomAction(),
    );
  }

  Widget _buildCaseSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color:
                  inspectorActionPrimaryColor
                      .withValues(alpha: 0.09),
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.fact_check_outlined,
              color:
                  inspectorActionPrimaryColor,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Packaged Rice',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color:
                        inspectorActionDarkTextColor,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Food Commodity • High-risk review',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color:
                        inspectorActionSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color:
                  Colors.orange.withValues(
                alpha: 0.10,
              ),
              borderRadius:
                  BorderRadius.circular(999),
            ),
            child: const Text(
              'ACTION',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w900,
                color: Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadinessCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color:
            inspectorActionPrimaryColor
                .withValues(alpha: 0.055),
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color:
              inspectorActionPrimaryColor
                  .withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.rule_rounded,
            color:
                inspectorActionPrimaryColor,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Evidence package ready for decision',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color:
                        inspectorActionDarkTextColor,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'OCR, declaration parsing, rule signals and barcode evidence are available for inspector review.',
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.4,
                    color:
                        inspectorActionSecondaryTextColor,
                  ),
                ),
              ],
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
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color:
                inspectorActionDarkTextColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 10.5,
            height: 1.35,
            color:
                inspectorActionSecondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDecisionCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius:
                BorderRadius.circular(14),
            onTap: _showDecisionSheet,
            child: Container(
              padding:
                  const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color:
                    inspectorActionBackgroundColor,
                borderRadius:
                    BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color:
                          inspectorActionPrimaryColor
                              .withValues(
                        alpha: 0.09,
                      ),
                      borderRadius:
                          BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.gavel_outlined,
                      size: 21,
                      color:
                          inspectorActionPrimaryColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Decision',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight:
                                FontWeight.w900,
                            color:
                                inspectorActionSecondaryTextColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _decision,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight:
                                FontWeight.w800,
                            color:
                                inspectorActionDarkTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color:
                        inspectorActionSecondaryTextColor,
                  ),
                ],
              ),
            ),
          ),
          if (_decision == 'NON-COMPLIANT') ...[
            const SizedBox(height: 12),
            _warningBox(
              icon: Icons.warning_amber_rounded,
              title:
                  'Non-compliance recorded',
              text:
                  'Ensure the decision is supported by the applicable rule and inspection evidence before submission.',
            ),
          ],
          if (_decision == 'ESCALATE') ...[
            const SizedBox(height: 12),
            _warningBox(
              icon: Icons.escalator_warning_outlined,
              title:
                  'Supervisory escalation',
              text:
                  'The case will require supervisory review before closure.',
            ),
          ],
        ],
      ),
    );
  }

  Widget _warningBox({
    required IconData icon,
    required String title,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            Colors.orange.withValues(alpha: 0.07),
        borderRadius:
            BorderRadius.circular(13),
        border: Border.all(
          color:
              Colors.orange.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color: Colors.orange,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color:
                        inspectorActionDarkTextColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.4,
                    color:
                        inspectorActionSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildObservationCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Observation',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color:
                  inspectorActionDarkTextColor,
            ),
          ),
          const SizedBox(height: 7),
          TextFormField(
            controller:
                _observationController,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText:
                  'Record package condition, declarations checked, physical observations or other relevant facts...',
              alignLabelWithHint: true,
            ),
            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return 'Enter an inspection observation.';
              }
              return null;
            },
          ),
          const SizedBox(height: 7),
          const Text(
            'Avoid unsupported conclusions. Record observable facts and evidence references.',
            style: TextStyle(
              fontSize: 9.5,
              height: 1.35,
              color:
                  inspectorActionSecondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius:
                BorderRadius.circular(14),
            onTap: _showActionTypeSheet,
            child: Container(
              padding:
                  const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color:
                    inspectorActionBackgroundColor,
                borderRadius:
                    BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color:
                          inspectorActionPrimaryColor
                              .withValues(
                        alpha: 0.09,
                      ),
                      borderRadius:
                          BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.assignment_outlined,
                      size: 21,
                      color:
                          inspectorActionPrimaryColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Follow-up action',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight:
                                FontWeight.w900,
                            color:
                                inspectorActionSecondaryTextColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _actionType,
                          maxLines: 2,
                          overflow:
                              TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight:
                                FontWeight.w800,
                            color:
                                inspectorActionDarkTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color:
                        inspectorActionSecondaryTextColor,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _actionController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText:
                  'Optional action details, reference number or follow-up instruction...',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionChecks() {
    return Container(
      padding:
          const EdgeInsets.fromLTRB(
        14,
        6,
        14,
        8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _checkTile(
            title: 'Evidence reviewed',
            subtitle:
                'OCR, rule and supplementary signals reviewed',
            value: _evidenceReviewed,
            onChanged: (value) {
              setState(() {
                _evidenceReviewed = value;
              });
            },
          ),
          _checkTile(
            title:
                'Physical inspection completed',
            subtitle:
                'Confirm the required physical inspection step',
            value:
                _physicalInspectionCompleted,
            onChanged: (value) {
              setState(() {
                _physicalInspectionCompleted =
                    value;
              });
            },
          ),
          _checkTile(
            title:
                'Ready to record decision',
            subtitle:
                'I have reviewed the case evidence and observation',
            value: _confirmSubmission,
            onChanged: (value) {
              setState(() {
                _confirmSubmission = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _checkTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile.adaptive(
      contentPadding: const EdgeInsets.symmetric(
        vertical: 2,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color:
              inspectorActionDarkTextColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 9.5,
          height: 1.3,
          color:
              inspectorActionSecondaryTextColor,
        ),
      ),
      value: value,
      activeThumbColor:
          inspectorActionPrimaryColor,
      onChanged: onChanged,
    );
  }

  Widget _buildAuditNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            inspectorActionPrimaryColor
                .withValues(alpha: 0.055),
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color:
              inspectorActionPrimaryColor
                  .withValues(alpha: 0.12),
        ),
      ),
      child: const Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 19,
            color:
                inspectorActionPrimaryColor,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'The inspector remains the accountable decision-maker. Automated analysis provides evidence and screening signals; the recorded decision must be supported by the applicable inspection evidence.',
              style: TextStyle(
                fontSize: 10,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color:
                    inspectorActionSecondaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          16,
          10,
          16,
          12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              offset: const Offset(0, -5),
              color: Colors.black.withValues(
                alpha: 0.07,
              ),
            ),
          ],
        ),
        child: SizedBox(
          height: 50,
          child: FilledButton.icon(
            onPressed: _submitDecision,
            icon: const Icon(
              Icons.save_outlined,
              size: 19,
            ),
            label: const Text(
              'RECORD INSPECTION DECISION',
            ),
            style: FilledButton.styleFrom(
              backgroundColor:
                  inspectorActionPrimaryColor,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showGuidance() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return const SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              8,
              22,
              28,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Decision guidance',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color:
                        inspectorActionDarkTextColor,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Use the evidence package to support the inspection workflow. OCR, computer vision, barcode signals and rule-engine outputs are not substitutes for the inspector’s accountable determination.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color:
                        inspectorActionSecondaryTextColor,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Record observable facts, applicable findings and the action taken so the case remains auditable.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color:
                        inspectorActionSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}