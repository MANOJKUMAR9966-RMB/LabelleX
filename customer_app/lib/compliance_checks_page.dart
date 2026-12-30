import 'package:flutter/material.dart';

import 'compliance_report_page.dart';
import 'declaration_parser.dart';
import 'models/compliance_result.dart';
import 'services/visual_food_quality_service.dart';

class ComplianceChecksPage extends StatelessWidget {
  const ComplianceChecksPage({
    super.key,
    required this.complianceResult,
    this.declarations,
    this.barcode,
    this.visualQualityResult,
    this.productImage,
    this.verificationTime,
  });

  final ComplianceResult complianceResult;
  final ProductDeclarations? declarations;
  final String? barcode;
  final VisualFoodQualityResult? visualQualityResult;
  final ImageProvider? productImage;
  final DateTime? verificationTime;

  void _continueToReport(BuildContext context) {
    final ProductDeclarations activeDeclarations = declarations ??
        ProductDeclarations(
          productName: complianceResult.productName,
          rawText: '',
        );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ComplianceReportPage(
          complianceResult: complianceResult,
          declarations: activeDeclarations,
          verificationTime: verificationTime ?? DateTime.now(),
          barcode: barcode,
          productImage: productImage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<ComplianceCheck> legalChecks = complianceResult.checks;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        foregroundColor: const Color(0xFF122E58),
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Compliance Checks',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOverallBanner(),
              const SizedBox(height: 10),
              _buildLegalMetrologySection(legalChecks),
              const SizedBox(height: 10),
              _buildVisualSection(),
              const SizedBox(height: 10),
              _buildCrossVerificationSection(),
              const SizedBox(height: 12),
              _buildDecisionCard(),
              const SizedBox(height: 14),
              _buildNextStepCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverallBanner() {
    final ComplianceStatus status = complianceResult.overallStatus;
    final Color color = _statusColor(status);
    final IconData icon = _statusIcon(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OVERALL COMPLIANCE',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: Color(0xFF607985),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  complianceResult.overallStatusLabel,
                  style: TextStyle(
                    fontSize: 16,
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
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalMetrologySection(List<ComplianceCheck> checks) {
    return _SectionCard(
      title: 'Legal Metrology Rules',
      subtitle: '(Packaged Commodities) 2011',
      icon: Icons.account_balance_outlined,
      child: checks.isEmpty
          ? _emptyMessage('No declaration-level checks are currently available.')
          : Column(
              children: checks
                  .map((ComplianceCheck check) => _ExpandableCheck(check: check))
                  .toList(),
            ),
    );
  }

  Widget _buildVisualSection() {
    final VisualFoodQualityResult? visual = visualQualityResult;

    final List<_AnalysisCheck> checks = <_AnalysisCheck>[
      _AnalysisCheck(
        title: 'Text Readability',
        subtitle: visual != null ? visual.status : 'Requires image-level CV assessment',
        status: visual == null ? _AnalysisStatus.review : _AnalysisStatus.good,
      ),
      const _AnalysisCheck(
        title: 'Placement of Declarations',
        subtitle: 'Requires spatial / geometric evidence',
        status: _AnalysisStatus.review,
      ),
      const _AnalysisCheck(
        title: 'Font Size Assessment',
        subtitle: 'Requires image-level measurement',
        status: _AnalysisStatus.review,
      ),
      _AnalysisCheck(
        title: 'Image Quality',
        subtitle: visual != null
            ? 'Visual quality signal available'
            : 'No visual quality result available',
        status: visual != null ? _AnalysisStatus.good : _AnalysisStatus.review,
      ),
    ];

    return _SectionCard(
      title: 'Visual / Readability Analysis',
      subtitle: 'Image-level verification signals',
      icon: Icons.visibility_outlined,
      child: Column(
        children: checks
            .map((_AnalysisCheck check) => _AnalysisRow(check: check))
            .toList(),
      ),
    );
  }

  Widget _buildCrossVerificationSection() {
    final List<_AnalysisCheck> checks = <_AnalysisCheck>[
      _AnalysisCheck(
        title: 'Barcode vs Product',
        subtitle: barcode != null && barcode!.trim().isNotEmpty
            ? 'Barcode identity signal captured'
            : 'No barcode / QR identity signal',
        status: barcode != null && barcode!.trim().isNotEmpty
            ? _AnalysisStatus.good
            : _AnalysisStatus.review,
      ),
      _AnalysisCheck(
        title: 'Declared Quantity vs Reference',
        subtitle: declarations?.netQuantity != null &&
                declarations!.netQuantity!.trim().isNotEmpty
            ? 'Declared quantity available for validation'
            : 'Quantity declaration unavailable',
        status: declarations?.netQuantity != null &&
                declarations!.netQuantity!.trim().isNotEmpty
            ? _AnalysisStatus.good
            : _AnalysisStatus.review,
      ),
      _AnalysisCheck(
        title: 'Product Identity',
        subtitle: declarations?.productName != null &&
                declarations!.productName!.trim().isNotEmpty
            ? 'Product identity extracted'
            : 'Product identity not established',
        status: declarations?.productName != null &&
                declarations!.productName!.trim().isNotEmpty
            ? _AnalysisStatus.good
            : _AnalysisStatus.review,
      ),
    ];

    return _SectionCard(
      title: 'Cross-Verification',
      subtitle: 'OCR, barcode and declaration consistency',
      icon: Icons.compare_arrows_rounded,
      child: Column(
        children: checks
            .map((_AnalysisCheck check) => _AnalysisRow(check: check))
            .toList(),
      ),
    );
  }

  Widget _buildDecisionCard() {
    final ComplianceStatus status = complianceResult.overallStatus;
    final Color color = _statusColor(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDDE7F2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: Color(0xFF0879E8),
              ),
              SizedBox(width: 7),
              Text(
                'Decision basis',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF122E58),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const Text(
            'The final compliance result is derived from the available declaration checks and verification signals. Barcode data is treated as an identity signal rather than as the compliance decision itself.',
            style: TextStyle(
              fontSize: 11,
              height: 1.45,
              color: Color(0xFF687B86),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Text(
                'Final status',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF71818A),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  complianceResult.overallStatusLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNextStepCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDDE7F2)),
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
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 17,
                  color: Color(0xFF0879E8),
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STEP 7 OF 8',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        color: Color(0xFF0879E8),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Continue to Compliance Report',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF122E58),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const Text(
            'Generate and inspect the complete formal Legal Metrology Verification Report.',
            style: TextStyle(
              fontSize: 10.5,
              height: 1.4,
              color: Color(0xFF71818A),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton.icon(
              onPressed: () => _continueToReport(context),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text(
                'CONTINUE TO COMPLIANCE REPORT',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.15,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0879E8),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyMessage(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          message,
          style: const TextStyle(
            fontSize: 11,
            height: 1.4,
            color: Color(0xFF71818A),
          ),
        ),
      ),
    );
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
        return Icons.check_rounded;
      case ComplianceStatus.fail:
        return Icons.close_rounded;
      case ComplianceStatus.review:
        return Icons.warning_amber_rounded;
      case ComplianceStatus.notApplicable:
        return Icons.remove_rounded;
    }
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDDE7F2)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 13, 12, 11),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FF),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, color: const Color(0xFF0879E8), size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF122E58),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: Color(0xFF71818A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE7EEF3)),
          child,
        ],
      ),
    );
  }
}

class _ExpandableCheck extends StatelessWidget {
  const _ExpandableCheck({required this.check});

  final ComplianceCheck check;

  @override
  Widget build(BuildContext context) {
    final Color color = _checkColor(check.status);
    final IconData icon = _checkIcon(check.status);

    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        splashColor: const Color(0x100879E8),
        highlightColor: const Color(0x080879E8),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
        childrenPadding: const EdgeInsets.fromLTRB(50, 0, 12, 12),
        leading: Icon(icon, color: color, size: 18),
        title: Text(
          check.title,
          style: const TextStyle(
            fontSize: 10.8,
            fontWeight: FontWeight.w800,
            color: Color(0xFF344952),
          ),
        ),
        subtitle: Text(
          _compactStatus(check),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9,
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            _statusLabel(check.status),
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
        children: [
          _detailLine(
            'Detected value',
            check.detectedValue == null || check.detectedValue!.trim().isEmpty
                ? 'Not available'
                : check.detectedValue!,
          ),
          const SizedBox(height: 6),
          _detailLine(
            'Assessment',
            check.explanation.trim().isEmpty
                ? 'No additional explanation available.'
                : check.explanation,
          ),
        ],
      ),
    );
  }

  Widget _detailLine(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF71818A),
            ),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 10,
              height: 1.35,
              color: Color(0xFF42565F),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _AnalysisCheck {
  const _AnalysisCheck({
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final String title;
  final String subtitle;
  final _AnalysisStatus status;
}

enum _AnalysisStatus {
  good,
  review,
  failed,
  notApplicable,
}

class _AnalysisRow extends StatelessWidget {
  const _AnalysisRow({required this.check});

  final _AnalysisCheck check;

  @override
  Widget build(BuildContext context) {
    final Color color = _analysisColor(check.status);
    final IconData icon = _analysisIcon(check.status);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      check.title,
                      style: const TextStyle(
                        fontSize: 10.8,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF344952),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      check.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        height: 1.3,
                        color: Color(0xFF71818A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _analysisLabel(check.status),
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFE7EEF3)),
      ],
    );
  }
}

Color _checkColor(ComplianceStatus status) {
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

IconData _checkIcon(ComplianceStatus status) {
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
      return 'COMPLIANT';
    case ComplianceStatus.fail:
      return 'NON-COMPLIANT';
    case ComplianceStatus.review:
      return 'REVIEW';
    case ComplianceStatus.notApplicable:
      return 'N/A';
  }
}

String _compactStatus(ComplianceCheck check) {
  switch (check.status) {
    case ComplianceStatus.pass:
      return 'Requirement satisfied';
    case ComplianceStatus.fail:
      return check.explanation.trim().isEmpty
          ? 'Requirement failed'
          : check.explanation;
    case ComplianceStatus.review:
      return 'Requires review';
    case ComplianceStatus.notApplicable:
      return 'Requirement not applicable';
  }
}

Color _analysisColor(_AnalysisStatus status) {
  switch (status) {
    case _AnalysisStatus.good:
      return const Color(0xFF12A968);
    case _AnalysisStatus.review:
      return const Color(0xFFF09A1A);
    case _AnalysisStatus.failed:
      return const Color(0xFFE84040);
    case _AnalysisStatus.notApplicable:
      return const Color(0xFF71818A);
  }
}

IconData _analysisIcon(_AnalysisStatus status) {
  switch (status) {
    case _AnalysisStatus.good:
      return Icons.check_circle_rounded;
    case _AnalysisStatus.review:
      return Icons.warning_amber_rounded;
    case _AnalysisStatus.failed:
      return Icons.cancel_rounded;
    case _AnalysisStatus.notApplicable:
      return Icons.remove_circle_outline;
  }
}

String _analysisLabel(_AnalysisStatus status) {
  switch (status) {
    case _AnalysisStatus.good:
      return 'GOOD';
    case _AnalysisStatus.review:
      return 'REVIEW';
    case _AnalysisStatus.failed:
      return 'FAILED';
    case _AnalysisStatus.notApplicable:
      return 'N/A';
  }
}