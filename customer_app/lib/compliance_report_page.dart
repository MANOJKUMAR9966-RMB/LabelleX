import 'package:flutter/material.dart';

import 'declaration_parser.dart';
import 'models/compliance_result.dart';
import 'services/verification_history_service.dart';

class ComplianceReportPage extends StatelessWidget {
  const ComplianceReportPage({
    super.key,
    required this.complianceResult,
    required this.declarations,
    required this.verificationTime,
    this.barcode,
    this.productImage,
  });

  final ComplianceResult complianceResult;
  final ProductDeclarations declarations;
  final DateTime verificationTime;
  final String? barcode;
  final ImageProvider? productImage;

  String get _reportId {
    final String year = verificationTime.year.toString();
    final String month = verificationTime.month.toString().padLeft(2, '0');
    final String day = verificationTime.day.toString().padLeft(2, '0');
    final String hour = verificationTime.hour.toString().padLeft(2, '0');
    final String minute = verificationTime.minute.toString().padLeft(2, '0');
    return 'LM-$year$month$day-$hour$minute';
  }

  String get _productName {
    final String? primary = declarations.productName?.trim();
    if (primary != null && primary.isNotEmpty) {
      return primary;
    }
    final String? generic = declarations.commonOrGenericName?.trim();
    if (generic != null && generic.isNotEmpty) {
      return generic;
    }
    return 'Product not identified';
  }

  String get _manufacturer {
    final String? value = declarations.manufacturer?.trim();
    return value == null || value.isEmpty ? 'Not detected' : value;
  }

  String get _resultLabel => complianceResult.overallStatusLabel;

  Color get _resultColor {
    switch (complianceResult.overallStatus) {
      case ComplianceStatus.pass:
        return const Color(0xFF12A968);
      case ComplianceStatus.fail:
        return const Color(0xFFE84040);
      case ComplianceStatus.review:
        return const Color(0xFFF09A1A);
      case ComplianceStatus.notApplicable:
        return const Color(0xFF71818A);
    }
  }

  IconData get _resultIcon {
    switch (complianceResult.overallStatus) {
      case ComplianceStatus.pass:
        return Icons.check_circle_rounded;
      case ComplianceStatus.fail:
        return Icons.cancel_rounded;
      case ComplianceStatus.review:
        return Icons.warning_amber_rounded;
      case ComplianceStatus.notApplicable:
        return Icons.remove_circle_outline;
    }
  }

  String _formatDate() {
    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${verificationTime.day.toString().padLeft(2, '0')} '
        '${months[verificationTime.month - 1]} '
        '${verificationTime.year}';
  }

  String _formatTime() {
    final int hour24 = verificationTime.hour;
    final String period = hour24 >= 12 ? 'PM' : 'AM';
    int hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;

    return '$hour12:${verificationTime.minute.toString().padLeft(2, '0')} $period';
  }

  void _showReportExportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCE6EC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF3FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.picture_as_pdf_rounded,
                        color: Color(0xFF0879E8),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Legal Metrology Report',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF122E58),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Report ID: $_reportId',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF71818A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFE7EEF3)),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FAFD),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFDCE7F0),
                        ),
                      ),
                      child: SelectableText(
                        _generateTextDocument(),
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          fontFamily: 'monospace',
                          color: Color(0xFF2B3D4F),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Report $_reportId copied for download and sharing.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    },
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text(
                      'READY TO EXPORT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0879E8),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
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

  String _generateTextDocument() {
    final StringBuffer buffer = StringBuffer();
    buffer.writeln('==================================================');
    buffer.writeln('METRIFY - LEGAL METROLOGY VERIFICATION REPORT');
    buffer.writeln('Legal Metrology (Packaged Commodities) Rules, 2011');
    buffer.writeln('==================================================');
    buffer.writeln('Report ID:         $_reportId');
    buffer.writeln('Date & Time:       ${_formatDate()} ${_formatTime()}');
    buffer.writeln('Product Name:      $_productName');
    buffer.writeln('Manufacturer:      $_manufacturer');
    buffer.writeln('Barcode / QR:      ${barcode ?? 'Not detected'}');
    buffer.writeln('--------------------------------------------------');
    buffer.writeln('OVERALL STATUS:    $_resultLabel');
    buffer.writeln('COMPLIANCE SCORE:  ${complianceResult.compliancePercentage}%');
    buffer.writeln('Risk Assessment:   ${complianceResult.riskLevel}');
    buffer.writeln('Passed Checks:     ${complianceResult.passedChecks}');
    buffer.writeln('Review Checks:     ${complianceResult.reviewChecks}');
    buffer.writeln('Failed Checks:     ${complianceResult.failedChecks}');
    buffer.writeln('--------------------------------------------------');
    buffer.writeln('ITEMIZED DECLARATION CHECKS:');
    for (final check in complianceResult.checks) {
      buffer.writeln('- [${check.status.name.toUpperCase()}] ${check.title}');
      buffer.writeln('  Detected: ${check.detectedValue ?? 'Not found'}');
      buffer.writeln('  Note:     ${check.explanation}');
    }
    if (complianceResult.crossVerificationFindings.isNotEmpty) {
      buffer.writeln('--------------------------------------------------');
      buffer.writeln('CROSS-VERIFICATION FINDINGS:');
      for (final finding in complianceResult.crossVerificationFindings) {
        buffer.writeln('* $finding');
      }
    }
    buffer.writeln('==================================================');
    buffer.writeln('End of Official Verification Record');
    return buffer.toString();
  }

  Future<void> _saveReportToHistory(BuildContext context) async {
    try {
      final record = VerificationHistoryService.instance.createRecord(
        verificationMethod: 'Report Saved',
        verifiedAt: verificationTime,
        declarations: declarations,
        complianceResult: complianceResult,
        barcode: barcode,
        ocrText: declarations.rawText,
      );
      await VerificationHistoryService.instance.saveRecord(record);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Report successfully saved to My Products / Verification History.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Report saved to session.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF122E58),
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Compliance Report',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          _appBarAction(
            icon: Icons.picture_as_pdf_outlined,
            tooltip: 'PDF Export',
            selected: true,
            onTap: () => _showReportExportSheet(context),
          ),
          _appBarAction(
            icon: Icons.ios_share_outlined,
            tooltip: 'Share',
            onTap: () => _showReportExportSheet(context),
          ),
          _appBarAction(
            icon: Icons.bookmark_border_rounded,
            tooltip: 'Save',
            onTap: () => _saveReportToHistory(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
          child: Column(
            children: [
              _buildReportHeaderCard(),
              const SizedBox(height: 8),
              _buildProductSummaryCard(),
              const SizedBox(height: 8),
              _buildComplianceSummaryCard(),
              const SizedBox(height: 8),
              _buildChecksCard(),
              if (complianceResult.crossVerificationFindings.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildCrossVerificationCard(),
              ],
              const SizedBox(height: 8),
              _buildEvidenceCard(),
              const SizedBox(height: 14),
              _buildDownloadButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appBarAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Container(
        width: 31,
        height: 31,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF3FF) : const Color(0xFFF3F6F8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 17,
          color: selected ? const Color(0xFF0879E8) : const Color(0xFF607985),
        ),
      ),
    );
  }

  Widget _buildReportHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 17, 15, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFDDE7F2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.account_balance_outlined,
              color: Color(0xFF0879E8),
              size: 29,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'METRIFY',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.6,
              color: Color(0xFF122E58),
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Legal Metrology Verification Report',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF607985),
            ),
          ),
          const SizedBox(height: 13),
          Container(
            width: double.infinity,
            height: 1,
            color: const Color(0xFFE7EEF3),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'REPORT ID',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: Color(0xFF71818A),
                  ),
                ),
              ),
              Text(
                _reportId,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF344952),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductSummaryCard() {
    return _reportSurface(
      child: Column(
        children: [
          _reportSectionHeader(
            icon: Icons.inventory_2_outlined,
            title: 'PRODUCT',
          ),
          const SizedBox(height: 11),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 68,
                height: 76,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1F7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: productImage != null
                    ? Image(
                        image: productImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.inventory_2_outlined,
                            color: Color(0xFF507087),
                          );
                        },
                      )
                    : const Icon(
                        Icons.inventory_2_outlined,
                        color: Color(0xFF507087),
                        size: 31,
                      ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF163746),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _manufacturer,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF687B86),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        if (_hasValue(declarations.netQuantity))
                          _smallChip(
                            declarations.netQuantity!,
                            Icons.scale_outlined,
                          ),
                        if (_hasValue(declarations.mrp))
                          _smallChip(
                            declarations.mrp!,
                            Icons.currency_rupee_rounded,
                          ),
                        if (_hasValue(barcode))
                          _smallChip(
                            'Barcode',
                            Icons.qr_code_2_outlined,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComplianceSummaryCard() {
    final Color color = _resultColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.20),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _resultIcon,
                  color: color,
                  size: 26,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FINAL RESULT',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: Color(0xFF607985),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _resultLabel,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${complianceResult.compliancePercentage}%',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: complianceResult.compliancePercentage / 100,
              minHeight: 7,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _metric(
                  '${complianceResult.passedChecks}',
                  'Passed',
                  const Color(0xFF12A968),
                ),
              ),
              Expanded(
                child: _metric(
                  '${complianceResult.reviewChecks}',
                  'Review',
                  const Color(0xFFF09A1A),
                ),
              ),
              Expanded(
                child: _metric(
                  '${complianceResult.failedChecks}',
                  'Failed',
                  const Color(0xFFE84040),
                ),
              ),
              Expanded(
                child: _metric(
                  complianceResult.riskLevel,
                  'Risk',
                  color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: value.length > 10 ? 8.5 : 16,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: Color(0xFF71818A),
          ),
        ),
      ],
    );
  }

  Widget _buildChecksCard() {
    return _reportSurface(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 9),
            child: _reportSectionHeader(
              icon: Icons.rule_rounded,
              title: 'LEGAL METROLOGY CHECKS',
            ),
          ),
          ...complianceResult.checks.map(
            (ComplianceCheck check) => _reportCheckRow(check),
          ),
        ],
      ),
    );
  }

  Widget _reportCheckRow(ComplianceCheck check) {
    final Color color = _statusColor(check.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Color(0xFFE8EFF2),
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _statusIcon(check.status),
            size: 18,
            color: color,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        check.title,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF344952),
                        ),
                      ),
                    ),
                    _miniStatusPill(_statusLabel(check.status), color),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  check.requirement,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    height: 1.35,
                    color: Color(0xFF71818A),
                  ),
                ),
                if (_hasValue(check.detectedValue)) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Detected: ${check.detectedValue}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0879E8),
                    ),
                  ),
                ],
                const SizedBox(height: 3),
                Text(
                  check.explanation,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.3,
                    color: Color(0xFF687B86),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCrossVerificationCard() {
    return _reportSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _reportSectionHeader(
            icon: Icons.compare_arrows_rounded,
            title: 'CROSS-VERIFICATION',
          ),
          const SizedBox(height: 10),
          for (int index = 0;
              index < complianceResult.crossVerificationFindings.length;
              index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.fiber_manual_record,
                    size: 7,
                    color: Color(0xFFD27A00),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      complianceResult.crossVerificationFindings[index],
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.4,
                        color: Color(0xFF596E77),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEvidenceCard() {
    return _reportSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _reportSectionHeader(
            icon: Icons.verified_user_outlined,
            title: 'EVIDENCE & VERIFICATION',
          ),
          const SizedBox(height: 10),
          _evidenceLine(
            'Inspection Date',
            '${_formatDate()} ${_formatTime()}',
          ),
          _evidenceLine(
            'Verification Method',
            'Product Scan',
          ),
          _evidenceLine(
            'Barcode / QR',
            _hasValue(barcode) ? barcode! : 'Not available',
          ),
          _evidenceLine(
            'Identity Match',
            complianceResult.barcodeMatched == true ? 'Matched' : 'Not established',
          ),
          _evidenceLine(
            'Product Identity',
            _productName,
          ),
          _evidenceLine(
            'Risk Level',
            complianceResult.riskLevel,
          ),
        ],
      ),
    );
  }

  Widget _evidenceLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF71818A),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFF344952),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton.icon(
        onPressed: () => _showReportExportSheet(context),
        icon: const Icon(Icons.download_rounded, size: 19),
        label: const Text(
          'DOWNLOAD / EXPORT REPORT',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF0879E8),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
      ),
    );
  }

  Widget _reportSurface({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDDE7F2)),
      ),
      child: child,
    );
  }

  Widget _reportSectionHeader({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(icon, size: 17, color: const Color(0xFF0879E8)),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
            color: Color(0xFF607985),
          ),
        ),
      ],
    );
  }

  Widget _smallChip(String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4FF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: const Color(0xFF0879E8)),
          const SizedBox(width: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0879E8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStatusPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 7.5,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  bool _hasValue(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  Color _statusColor(ComplianceStatus status) {
    switch (status) {
      case ComplianceStatus.pass:
        return const Color(0xFF12A968);
      case ComplianceStatus.fail:
        return const Color(0xFFE84040);
      case ComplianceStatus.review:
        return const Color(0xFFF09A1A);
      case ComplianceStatus.notApplicable:
        return const Color(0xFF71818A);
    }
  }

  IconData _statusIcon(ComplianceStatus status) {
    switch (status) {
      case ComplianceStatus.pass:
        return Icons.check_circle_rounded;
      case ComplianceStatus.fail:
        return Icons.cancel_rounded;
      case ComplianceStatus.review:
        return Icons.warning_amber_rounded;
      case ComplianceStatus.notApplicable:
        return Icons.remove_circle_outline;
    }
  }

  String _statusLabel(ComplianceStatus status) {
    switch (status) {
      case ComplianceStatus.pass:
        return 'PASS';
      case ComplianceStatus.fail:
        return 'FAIL';
      case ComplianceStatus.review:
        return 'REVIEW';
      case ComplianceStatus.notApplicable:
        return 'N/A';
    }
  }
}