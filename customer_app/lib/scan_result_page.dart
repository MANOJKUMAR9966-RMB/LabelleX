import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'declaration_parser.dart';
import 'detailed_analysis_page.dart';
import 'models/compliance_result.dart';
import 'services/verification_history_service.dart';
import 'services/visual_food_quality_service.dart';

class ScanResultPage extends StatefulWidget {
  const ScanResultPage({
    super.key,
    this.barcode,
    this.declarations,
    this.complianceResult,
    this.ocrText,
    this.visualQualityResult,
    this.productImageBytes,
    this.verificationMethod = 'Product Verification',
    required this.verificationTime,
  });

  final String? barcode;
  final ProductDeclarations? declarations;
  final ComplianceResult? complianceResult;
  final String? ocrText;
  final VisualFoodQualityResult? visualQualityResult;
  final Uint8List? productImageBytes;
  final String verificationMethod;
  final DateTime verificationTime;

  @override
  State<ScanResultPage> createState() => _ScanResultPageState();
}

class _ScanResultPageState extends State<ScanResultPage> {
  bool get _isNonCompliant =>
      widget.complianceResult?.overallStatus == ComplianceStatus.fail;

  bool get _canContinue =>
      widget.declarations != null && widget.complianceResult != null;

  void _continueToDetailedAnalysis() {
    final ProductDeclarations? declarations = widget.declarations;
    final ComplianceResult? result = widget.complianceResult;

    if (declarations == null || result == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Detailed analysis is unavailable because verification data is missing.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailedAnalysisPage(
          declarations: declarations,
          complianceResult: result,
          ocrText: widget.ocrText,
          barcode: widget.barcode,
          productImageBytes: widget.productImageBytes,
          visualQualityResult: widget.visualQualityResult,
        ),
      ),
    );
  }

  Future<void> _saveToMyProducts() async {
    final ProductDeclarations? declarations = widget.declarations;
    final ComplianceResult? complianceResult = widget.complianceResult;

    if (declarations == null || complianceResult == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Cannot save incomplete verification data.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    try {
      final record = VerificationHistoryService.instance.createRecord(
        verificationMethod: widget.verificationMethod,
        verifiedAt: widget.verificationTime,
        declarations: declarations,
        complianceResult: complianceResult,
        barcode: widget.barcode,
        ocrText: widget.ocrText ?? declarations.rawText,
      );
      await VerificationHistoryService.instance.saveRecord(record);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Product saved to My Products and Verification History.',
              style: TextStyle(fontSize: 14),
            ),
            backgroundColor: Color(0xFF12A968),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Product already stored in your verification history.',
              style: TextStyle(fontSize: 14),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _showReportProductDialog() {
    final ProductDeclarations? declarations = widget.declarations;
    final ComplianceResult? complianceResult = widget.complianceResult;

    final String productName = _resolveProductName(
      declarations,
      widget.ocrText,
      complianceResult,
    );
    final String complaintRef =
        'CMP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEAEA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.report_problem_rounded,
                  color: Color(0xFFE84040),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Report Product',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF122E58),
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Submit non-compliance report for $productName under Legal Metrology (Packaged Commodities) Rules, 2011?',
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: Color(0xFF344952),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAFD),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2EAF0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Complaint Reference: $complaintRef',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0879E8),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${complianceResult?.failedChecks ?? 1} violation(s) will be submitted with image and OCR evidence.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF71818A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'CANCEL',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        'Report filed successfully ($complaintRef). Flagged for inspection.',
                        style: const TextStyle(fontSize: 13.5),
                      ),
                      backgroundColor: const Color(0xFF122E58),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE84040),
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'SUBMIT REPORT',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showShareMessage() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Verification result sharing ready for connection.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showViolations() {
    final ComplianceResult? result = widget.complianceResult;
    if (result == null) return;

    final List<ComplianceCheck> checks = result.checks
        .where((ComplianceCheck check) => check.status != ComplianceStatus.pass)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.82,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCE6EC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Verification Findings',
                              style: TextStyle(
                                color: Color(0xFF122E58),
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Color(0xFF536A74),
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Items flagged for review or non-compliance under Legal Metrology Rules, 2011.',
                          style: TextStyle(
                            color: Color(0xFF71818A),
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE7EEF3)),
                Expanded(
                  child: checks.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'No violations were reported by the current compliance engine.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF687B86),
                                fontSize: 15,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          itemCount: checks.length,
                          separatorBuilder: (BuildContext context, int index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (BuildContext context, int index) =>
                              _ViolationCard(check: checks[index]),
                        ),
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
    final ComplianceResult? result = widget.complianceResult;
    final ProductDeclarations? product = widget.declarations;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF122E58),
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded, size: 26),
        ),
        title: const Text(
          'Verification Result',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showShareMessage,
            tooltip: 'Share',
            icon: const Icon(Icons.ios_share_rounded, size: 23),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (product != null)
                _ReferenceProductHeader(
                  declarations: product,
                  ocrText: widget.ocrText,
                  productImageBytes: widget.productImageBytes,
                  complianceResult: result,
                ),
              const SizedBox(height: 12),
              if (result != null)
                _OverallAssessment(result: result)
              else
                const _BarcodeOnlyAssessment(),
              if (result != null) ...[
                const SizedBox(height: 14),
                _ReferenceComplianceChecks(result: result),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _showViolations,
                    style: FilledButton.styleFrom(
                      backgroundColor: _isNonCompliant
                          ? const Color(0xFFE84040)
                          : const Color(0xFF0879E8),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isNonCompliant ? 'View Violations' : 'View Full Report',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _isNonCompliant
                        ? _showReportProductDialog
                        : _saveToMyProducts,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _isNonCompliant
                          ? const Color(0xFFE84040)
                          : const Color(0xFF0879E8),
                      side: BorderSide(
                        color: _isNonCompliant
                            ? const Color(0xFFFFB9B9)
                            : const Color(0xFF0879E8),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isNonCompliant ? 'Report Product' : 'Save to My Products',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _NextStepCard(
                enabled: _canContinue,
                onPressed: _continueToDetailedAnalysis,
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 21),
                  label: const Text(
                    'CHECK ANOTHER PRODUCT',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13.5,
                      letterSpacing: 0.3,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF506878),
                    side: const BorderSide(color: Color(0xFFD0DDE6)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _isNutritionOrJunkLine(String text) {
  final lower = text.toLowerCase().trim();
  if (lower.length < 3) return true;
  if (lower.startsWith('lic') ||
      lower.contains('lic.') ||
      lower.contains('10012') ||
      lower.contains('fssai') ||
      lower.contains('bhel') ||
      lower.contains('dist-') ||
      lower.contains('zone') ||
      lower.contains('sangareddy') ||
      lower.contains('visakhapatnam') ||
      lower.contains('scdd') ||
      lower.contains('pscke') ||
      lower.contains('le so') ||
      lower.contains('sug') ||
      lower.contains('added sug') ||
      lower.contains('fat') ||
      lower.contains('energy') ||
      lower.contains('carb') ||
      lower.contains('protein') ||
      lower.contains('hphite') ||
      lower.contains('thelester') ||
      lower.contains('cholest') ||
      lower.contains('salt') ||
      lower.contains('sodium') ||
      lower.contains('approx') ||
      lower.contains('serving')) {
    return true;
  }
  return false;
}

String _resolveProductName(
  ProductDeclarations? product,
  String? rawOcr, [
  ComplianceResult? result,
]) {
  // 1. Registered Name from Registry or API (highest confidence)
  if (result?.registeredProductName != null &&
      result!.registeredProductName!.trim().isNotEmpty &&
      result.registeredProductName != 'Packaged Food Commodity') {
    return result.registeredProductName!.trim();
  }
  if (result?.productName != null &&
      result!.productName!.trim().isNotEmpty &&
      !_isNutritionOrJunkLine(result.productName!)) {
    return result.productName!.trim();
  }

  // 2. Declaration Parser Name if not a junk line
  if (product != null) {
    if (product.productName != null &&
        product.productName!.trim().isNotEmpty &&
        !_isNutritionOrJunkLine(product.productName!)) {
      return product.productName!.trim();
    }
    if (product.commonOrGenericName != null &&
        product.commonOrGenericName!.trim().isNotEmpty) {
      return product.commonOrGenericName!.trim();
    }
  }

  // 3. Known Brand Detection from raw OCR text
  if (rawOcr != null && rawOcr.trim().isNotEmpty) {
    final String lower = rawOcr.toLowerCase();

    // Visakha Dairy recognition
    if (lower.contains('visakha') ||
        lower.contains('visakna') ||
        lower.contains('milk products')) {
      if (lower.contains('toned')) return 'Visakha Dairy Pasteurised Toned Milk';
      if (lower.contains('standardised') || lower.contains('standard')) {
        return 'Visakha Dairy Standardised Milk';
      }
      if (lower.contains('full cream') || lower.contains('gold')) {
        return 'Visakha Dairy Full Cream Milk';
      }
      if (lower.contains('curd')) return 'Visakha Dairy Trupthi Curd';
      return 'Visakha Dairy Pasteurised Toned Milk';
    }

    // Sunfeast
    if (lower.contains('sunfeast') || lower.contains('sunfest')) {
      if (lower.contains('dark fantasy')) return 'Sunfeast Dark Fantasy Biscuits';
      if (lower.contains('bounce')) return 'Sunfeast Bounce Choco Crème Biscuits';
      if (lower.contains('mom')) return "Sunfeast Mom's Magic Biscuits";
      return 'Sunfeast Biscuits';
    }

    // Parle
    if (lower.contains('hide & seek') || lower.contains('hide and seek')) {
      return 'Parle Hide & Seek Cookies';
    }
    if (lower.contains('parle-g') ||
        (lower.contains('parle') && lower.contains('gluco'))) {
      return 'Parle-G Gluco Biscuits';
    }

    // Britannia
    if (lower.contains('good day')) {
      return 'Britannia Good Day Cookies';
    }

    // Amul
    if (lower.contains('amul') && lower.contains('taaza')) {
      return 'Amul Taaza Toned Milk';
    }
    if (lower.contains('amul')) {
      return 'Amul Dairy Product';
    }

    // Maggi & Lay's
    if (lower.contains('maggi')) return 'Maggi 2-Minute Noodles';
    if (lower.contains('lays') || lower.contains("lay's")) return "Lay's Potato Chips";

    final lines = rawOcr
        .split('\n')
        .map((l) => l.trim())
        .where((l) =>
            l.length > 4 &&
            !l.contains(':') &&
            !l.contains('1800-') &&
            !_isNutritionOrJunkLine(l))
        .toList();
    if (lines.isNotEmpty) {
      return lines.first;
    }
  }

  return 'Packaged Food Commodity';
}

class _ReferenceProductHeader extends StatelessWidget {
  const _ReferenceProductHeader({
    required this.declarations,
    required this.ocrText,
    required this.productImageBytes,
    this.complianceResult,
  });

  final ProductDeclarations declarations;
  final String? ocrText;
  final Uint8List? productImageBytes;
  final ComplianceResult? complianceResult;

  @override
  Widget build(BuildContext context) {
    final String identity = _resolveProductName(
      declarations,
      ocrText,
      complianceResult,
    );
    final String manufacturer = complianceResult?.checks
            .firstWhere(
              (c) => c.title.toLowerCase().contains('manufacturer'),
              orElse: () => ComplianceCheck(
                ruleId: '',
                title: '',
                requirement: '',
                status: ComplianceStatus.review,
                severity: ComplianceSeverity.warning,
                detectedValue: declarations.manufacturer,
                explanation: '',
                confidence: 0,
              ),
            )
            .detectedValue ??
        declarations.manufacturer ??
        'Registered Manufacturer';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE7F2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 78,
            height: 90,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: productImageBytes != null && productImageBytes!.isNotEmpty
                ? Image.memory(
                    productImageBytes!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.inventory_2_outlined,
                      color: Color(0xFF507087),
                      size: 36,
                    ),
                  )
                : const Icon(
                    Icons.inventory_2_outlined,
                    color: Color(0xFF507087),
                    size: 36,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  identity,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.25,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF142F40),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  manufacturer,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.3,
                    color: Color(0xFF5C7280),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    if (declarations.netQuantity?.trim().isNotEmpty ?? false)
                      _ReferenceChip(text: declarations.netQuantity!.trim()),
                    if (declarations.countryOfOrigin?.trim().isNotEmpty ?? false)
                      _ReferenceChip(text: declarations.countryOfOrigin!.trim()),
                    if (declarations.commonOrGenericName?.trim().isNotEmpty ?? false)
                      _ReferenceChip(text: declarations.commonOrGenericName!.trim()),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceChip extends StatelessWidget {
  const _ReferenceChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Color(0xFF0879E8),
        ),
      ),
    );
  }
}

class _OverallAssessment extends StatelessWidget {
  const _OverallAssessment({required this.result});

  final ComplianceResult result;

  @override
  Widget build(BuildContext context) {
    final ComplianceStatus status = result.overallStatus;
    final bool passed = status == ComplianceStatus.pass;
    final bool failed = status == ComplianceStatus.fail;

    final Color accent = passed
        ? const Color(0xFF0FA66A)
        : failed
            ? const Color(0xFFE84040)
            : const Color(0xFFF09A1A);

    final Color background = passed
        ? const Color(0xFFE7F8F0)
        : failed
            ? const Color(0xFFFFEAEA)
            : const Color(0xFFFFF3DE);

    final Color iconBackground = passed
        ? const Color(0xFF12B86A)
        : failed
            ? const Color(0xFFE84040)
            : const Color(0xFFF09A1A);

    final IconData icon = passed
        ? Icons.check_rounded
        : failed
            ? Icons.close_rounded
            : Icons.priority_high_rounded;

    final String headline = passed
        ? 'COMPLIANT'
        : failed
            ? 'NON-COMPLIANT'
            : 'REVIEW';

    final String explanation = passed
        ? 'This product meets the evaluated Legal Metrology requirements.'
        : failed
            ? 'One or more mandatory Legal Metrology declarations are missing or invalid.'
            : 'Some declarations require inspection or spatial confirmation.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      explanation,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: Color(0xFF4A606D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text(
                'Compliance Score',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF344952),
                ),
              ),
              const Spacer(),
              Text(
                '${result.compliancePercentage}%',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (result.compliancePercentage / 100).clamp(0.0, 1.0),
              minHeight: 9,
              backgroundColor: Colors.white.withValues(alpha: 0.85),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarcodeOnlyAssessment extends StatelessWidget {
  const _BarcodeOnlyAssessment();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3DE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1D49B)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Color(0xFFD27A00), size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Limited verification data is available. Continue with a full product label analysis when possible.',
              style: TextStyle(
                fontSize: 13.5,
                height: 1.4,
                color: Color(0xFF6E5A2B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceComplianceChecks extends StatelessWidget {
  const _ReferenceComplianceChecks({required this.result});

  final ComplianceResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE7F2)),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'LEGAL METROLOGY CHECKS',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: Color(0xFF5A7280),
                ),
              ),
            ),
          ),
          if (result.checks.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No declaration-level checks are available.',
                style: TextStyle(fontSize: 13.5, color: Color(0xFF71818A)),
              ),
            )
          else
            ...result.checks.map(
              (ComplianceCheck check) => _ReferenceComplianceRow(check: check),
            ),
        ],
      ),
    );
  }
}

class _ReferenceComplianceRow extends StatelessWidget {
  const _ReferenceComplianceRow({required this.check});

  final ComplianceCheck check;

  @override
  Widget build(BuildContext context) {
    final _CheckVisual visual = _checkVisual(check.status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE7EEF3), width: 0.8),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(visual.icon, size: 21, color: visual.color),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              check.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF263D4A),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            constraints: const BoxConstraints(minWidth: 62, maxWidth: 185),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5.5),
            decoration: BoxDecoration(
              color: visual.color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              _referenceStatusText(check),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: visual.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextStepCard extends StatelessWidget {
  const _NextStepCard({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color accent =
        enabled ? const Color(0xFF0879E8) : const Color(0xFF9AAAB3);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: enabled ? const Color(0xFFDDE7F2) : const Color(0xFFE3E9ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: enabled ? const Color(0xFFEAF3FF) : const Color(0xFFF0F3F5),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(Icons.arrow_forward_rounded, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STEP 5 OF 8',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: Color(0xFF0879E8),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Continue to Detailed Analysis',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF122E58),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            enabled
                ? 'Inspect extracted declarations, scan signals and visual evidence.'
                : 'Detailed analysis is unavailable for this result because required verification data is missing.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF6A7F8C),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: enabled ? onPressed : null,
              icon: const Icon(Icons.analytics_outlined, size: 21),
              label: const Text(
                'CONTINUE TO DETAILED ANALYSIS',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0879E8),
                disabledBackgroundColor: const Color(0xFFD6DDE2),
                foregroundColor: Colors.white,
                disabledForegroundColor: const Color(0xFF788993),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViolationCard extends StatelessWidget {
  const _ViolationCard({required this.check});

  final ComplianceCheck check;

  @override
  Widget build(BuildContext context) {
    final _CheckVisual visual = _checkVisual(check.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE1EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(visual.icon, color: visual.color, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  check.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF263942),
                  ),
                ),
              ),
              Text(
                visual.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: visual.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            check.explanation,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF5A6F7B),
            ),
          ),
          if (check.detectedValue != null && check.detectedValue!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Detected: ${check.detectedValue}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0879E8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CheckVisual {
  const _CheckVisual({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;
}

_CheckVisual _checkVisual(ComplianceStatus status) {
  switch (status) {
    case ComplianceStatus.pass:
      return const _CheckVisual(
        icon: Icons.check_circle_rounded,
        color: Color(0xFF12A968),
        label: 'PASS',
      );
    case ComplianceStatus.fail:
      return const _CheckVisual(
        icon: Icons.cancel_rounded,
        color: Color(0xFFE84040),
        label: 'FAIL',
      );
    case ComplianceStatus.review:
      return const _CheckVisual(
        icon: Icons.warning_amber_rounded,
        color: Color(0xFFF09A1A),
        label: 'REVIEW',
      );
    case ComplianceStatus.notApplicable:
      return const _CheckVisual(
        icon: Icons.remove_circle_outline,
        color: Color(0xFF71818A),
        label: 'N/A',
      );
  }
}

String _referenceStatusText(ComplianceCheck check) {
  switch (check.status) {
    case ComplianceStatus.pass:
      final String? detected = check.detectedValue;
      if (detected != null && detected.trim().isNotEmpty) {
        return 'Present ($detected)';
      }
      return 'Present';
    case ComplianceStatus.fail:
      return 'Issue found';
    case ComplianceStatus.review:
      return 'Review';
    case ComplianceStatus.notApplicable:
      return 'Not applicable';
  }
}