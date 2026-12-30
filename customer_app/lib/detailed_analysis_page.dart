import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'declaration_parser.dart';
import 'models/compliance_result.dart';
import 'services/visual_food_quality_service.dart';
import 'compliance_checks_page.dart';

class DetailedAnalysisPage extends StatefulWidget {
  const DetailedAnalysisPage({
    super.key,
    required this.declarations,
    required this.complianceResult,
    this.ocrText,
    this.barcode,
    this.productImageBytes,
    this.visualQualityResult,
  });

  final ProductDeclarations declarations;
  final ComplianceResult complianceResult;
  final String? ocrText;
  final String? barcode;
  final Uint8List? productImageBytes;
  final VisualFoodQualityResult? visualQualityResult;

  @override
  State<DetailedAnalysisPage> createState() =>
      _DetailedAnalysisPageState();
}

class _DetailedAnalysisPageState
    extends State<DetailedAnalysisPage> {
  int _selectedTab = 0;

  final List<String> _tabs = const [
    'Overview',
    'Declarations',
    'Scans',
    'Evidence',
  ];

  String _firstValue(List<String?> values) {
    for (final String? value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    return 'Not detected';
  }

  bool _hasValue(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  _FieldState _fieldState(
    String? value,
  ) {
    return _hasValue(value)
        ? _FieldState.present
        : _FieldState.missing;
  }

  void _continueToComplianceChecks() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ComplianceChecksPage(
          complianceResult: widget.complianceResult,
          declarations: widget.declarations,
          barcode: widget.barcode,
          visualQualityResult: widget.visualQualityResult,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF122E58),
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
        ),
        title: const Text(
          'Detailed Analysis',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildTabs(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  8,
                  8,
                  8,
                  22,
                ),
                child: Column(
                  children: [
                    _buildSelectedTab(),
                    const SizedBox(height: 14),
                    _buildNextStepCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextStepCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFDDE7F2),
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
                      'STEP 6 OF 8',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        color: Color(0xFF0879E8),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Continue to Compliance Checks',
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
            'Review the rule-engine checks and cross-verification evidence before opening the final report.',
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
              onPressed: _continueToComplianceChecks,
              icon: const Icon(
                Icons.fact_check_outlined,
                size: 18,
              ),
              label: const Text(
                'CONTINUE TO COMPLIANCE CHECKS',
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

  Widget _buildTabs() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(
        8,
        2,
        8,
        8,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
            _tabs.length,
            (int index) {
              final bool selected =
                  _selectedTab == index;

              return Padding(
                padding: EdgeInsets.only(
                  right: index == _tabs.length - 1
                      ? 0
                      : 6,
                ),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTab = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(
                      milliseconds: 150,
                    ),
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(
                              0xFF0879E8,
                            )
                          : const Color(
                              0xFFEAF3FF,
                            ),
                      borderRadius:
                          BorderRadius.circular(7),
                    ),
                    child: Text(
                      _tabs[index],
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight:
                            FontWeight.w800,
                        color: selected
                            ? Colors.white
                            : const Color(
                                0xFF365675,
                              ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedTab() {
    switch (_selectedTab) {
      case 0:
        return _buildOverviewTab();

      case 1:
        return _buildDeclarationsTab();

      case 2:
        return _buildScansTab();

      case 3:
        return _buildEvidenceTab();
    }

    return _buildOverviewTab();
  }

  Widget _buildOverviewTab() {
    final ProductDeclarations product =
        widget.declarations;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          'Product Information',
          Icons.inventory_2_outlined,
        ),
        _buildProductInformationCard(
          product,
        ),
        const SizedBox(height: 10),
        _buildSectionTitle(
          'Label Image with Detections',
          Icons.image_search_outlined,
        ),
        _buildDetectionImageCard(),
        const SizedBox(height: 10),
        _buildSummaryCard(),
      ],
    );
  }

  Widget _buildProductInformationCard(
    ProductDeclarations product,
  ) {
    final String productName =
        _firstValue([
          product.productName,
          product.commonOrGenericName,
        ]);

    final String manufacturer =
        _firstValue([
          product.manufacturer,
        ]);

    return _surface(
      child: Column(
        children: [
          _buildInfoRow(
            label: 'Brand',
            value: _extractBrand(productName),
            state: _FieldState.present,
          ),
          _buildDivider(),
          _buildInfoRow(
            label: 'Product',
            value: productName,
            state:
                _fieldState(
              productName ==
                      'Not detected'
                  ? null
                  : productName,
            ),
          ),
          _buildDivider(),
          _buildInfoRow(
            label: 'Net Quantity',
            value:
                _displayOrMissing(
              product.netQuantity,
            ),
            state:
                _fieldState(
              product.netQuantity,
            ),
          ),
          _buildDivider(),
          _buildInfoRow(
            label: 'MRP',
            value:
                _displayOrProblem(
              product.mrp,
              field: 'MRP',
            ),
            state:
                _fieldState(
              product.mrp,
            ),
          ),
          _buildDivider(),
          _buildInfoRow(
            label: 'Manufacturer',
            value: manufacturer,
            state:
                _fieldState(
              product.manufacturer,
            ),
          ),
          _buildDivider(),
          _buildInfoRow(
            label: 'Mfg. Date',
            value:
                _displayOrMissing(
              product.packedDate,
            ),
            state:
                _fieldState(
              product.packedDate,
            ),
          ),
          _buildDivider(),
          _buildInfoRow(
            label: 'Best Before',
            value:
                _displayOrMissing(
              product.bestBefore,
            ),
            state:
                _fieldState(
              product.bestBefore,
            ),
          ),
          _buildDivider(),
          _buildInfoRow(
            label: 'Consumer Care',
            value:
                _displayOrMissing(
              product.consumerCare,
            ),
            state:
                _fieldState(
              product.consumerCare,
            ),
          ),
          _buildDivider(),
          _buildInfoRow(
            label: 'Barcode',
            value:
                _displayOrMissing(
              widget.barcode,
            ),
            state:
                _fieldState(
              widget.barcode,
            ),
          ),
          _buildDivider(),
          _buildInfoRow(
            label: 'Category',
            value:
                _displayOrMissing(
              product.commonOrGenericName,
            ),
            state:
                _fieldState(
              product.commonOrGenericName,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionImageCard() {
    if (widget.productImageBytes == null ||
        widget.productImageBytes!.isEmpty) {
      return _surface(
        child: Container(
          width: double.infinity,
          height: 220,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF3F6),
            borderRadius:
                BorderRadius.circular(10),
          ),
          child: const Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image_not_supported_outlined,
                size: 42,
                color: Color(0xFF7A8E9B),
              ),
              SizedBox(height: 10),
              Text(
                'Original scan image is not available',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF607985),
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _surface(
      padding: const EdgeInsets.all(7),
      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(10),
        child: Stack(
          children: [
            Image.memory(
              widget.productImageBytes!,
              width: double.infinity,
              height: 235,
              fit: BoxFit.cover,
              errorBuilder:
                  (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                return Container(
                  height: 235,
                  color:
                      const Color(0xFFEFF3F6),
                  alignment:
                      Alignment.center,
                  child: const Icon(
                    Icons.broken_image_outlined,
                    size: 42,
                    color:
                        Color(0xFF7A8E9B),
                  ),
                );
              },
            ),
            ..._buildDetectionLabels(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDetectionLabels() {
    final List<Widget> labels = [];

    final ComplianceCheck? mrpCheck =
        _findCheck(
      contains: 'mrp',
    );

    final ComplianceCheck? bestBeforeCheck =
        _findCheck(
      contains: 'best',
    );

    if (mrpCheck != null &&
        mrpCheck.status !=
            ComplianceStatus.pass) {
      labels.add(
        Positioned(
          right: 12,
          top: 28,
          child: _detectionCallout(
            title: 'MRP',
            detail: _shortProblem(
              mrpCheck,
            ),
            color:
                const Color(0xFFE84040),
          ),
        ),
      );
    }

    if (bestBeforeCheck != null &&
        bestBeforeCheck.status !=
            ComplianceStatus.pass) {
      labels.add(
        Positioned(
          right: 8,
          bottom: 30,
          child: _detectionCallout(
            title: 'Best Before',
            detail: _shortProblem(
              bestBeforeCheck,
            ),
            color:
                const Color(0xFFE84040),
          ),
        ),
      );
    }

    return labels;
  }

  Widget _detectionCallout({
    required String title,
    required String detail,
    required Color color,
  }) {
    return Container(
      constraints:
          const BoxConstraints(
        maxWidth: 112,
      ),
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(7),
        border: Border.all(
          color: color,
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 9,
              fontWeight:
                  FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            maxLines: 2,
            overflow:
                TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 8.2,
              height: 1.2,
              fontWeight:
                  FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final ComplianceResult result =
        widget.complianceResult;

    final bool failed =
        result.overallStatus ==
            ComplianceStatus.fail;

    final bool review =
        result.overallStatus ==
            ComplianceStatus.review;

    final Color accent = failed
        ? const Color(0xFFE84040)
        : review
            ? const Color(0xFFF09A1A)
            : const Color(0xFF12B86A);

    final String title = failed
        ? 'Non-Compliant'
        : review
            ? 'Review Required'
            : 'Compliant';

    final IconData icon = failed
        ? Icons.cancel_rounded
        : review
            ? Icons.warning_amber_rounded
            : Icons.check_circle_rounded;

    return _surface(
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color:
                  accent.withValues(
                alpha: 0.10,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: accent,
              size: 25,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Overall verification',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Color(0xFF71818A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w900,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${result.compliancePercentage}%',
            style: TextStyle(
              fontSize: 17,
              fontWeight:
                  FontWeight.w900,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeclarationsTab() {
    final ProductDeclarations product =
        widget.declarations;

    final List<_DeclarationItem>
        items = [
      _DeclarationItem(
        'Common / Generic Name',
        product.commonOrGenericName,
        Icons.category_outlined,
      ),
      _DeclarationItem(
        'Net Quantity',
        product.netQuantity,
        Icons.scale_outlined,
      ),
      _DeclarationItem(
        'MRP',
        product.mrp,
        Icons.currency_rupee_rounded,
      ),
      _DeclarationItem(
        'Manufacturer / Packer',
        product.manufacturer,
        Icons.factory_outlined,
      ),
      _DeclarationItem(
        'Date / Packing',
        product.packedDate,
        Icons.calendar_month_outlined,
      ),
      _DeclarationItem(
        'Best Before / Use By',
        product.bestBefore,
        Icons.event_available_outlined,
      ),
      _DeclarationItem(
        'Country of Origin',
        product.countryOfOrigin,
        Icons.public_outlined,
      ),
      _DeclarationItem(
        'Consumer Care',
        product.consumerCare,
        Icons.support_agent_outlined,
      ),
      _DeclarationItem(
        'Importer',
        product.importer,
        Icons.local_shipping_outlined,
      ),
    ];

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          'Declarations',
          Icons.fact_check_outlined,
        ),
        _surface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ...items.asMap().entries.map(
                (
                  MapEntry<
                          int,
                          _DeclarationItem>
                      entry,
                ) {
                  return _DeclarationStatusRow(
                    item: entry.value,
                    showDivider:
                        entry.key !=
                            items.length - 1,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScansTab() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          'Scan Signals',
          Icons.qr_code_scanner_rounded,
        ),
        _surface(
          child: Column(
            children: [
              _signalRow(
                icon:
                    Icons.document_scanner_outlined,
                label: 'OCR',
                value:
                    widget.ocrText != null &&
                            widget.ocrText!
                                .trim()
                                .isNotEmpty
                        ? 'Text extracted'
                        : 'No OCR text',
                positive:
                    widget.ocrText != null &&
                    widget.ocrText!
                        .trim()
                        .isNotEmpty,
              ),
              _buildDivider(),
              _signalRow(
                icon:
                    Icons.qr_code_2_outlined,
                label: 'Barcode / QR',
                value:
                    _hasValue(
                      widget.barcode,
                    )
                        ? widget.barcode!
                        : 'Not detected',
                positive:
                    _hasValue(
                      widget.barcode,
                    ),
              ),
              _buildDivider(),
              _signalRow(
                icon:
                    Icons.rule_rounded,
                label:
                    'Compliance Engine',
                value:
                    '${widget.complianceResult.passedChecks} passed / '
                    '${widget.complianceResult.reviewChecks} review / '
                    '${widget.complianceResult.failedChecks} failed',
                positive:
                    widget.complianceResult.failedChecks ==
                        0,
              ),
              _buildDivider(),
              _signalRow(
                icon:
                    Icons.visibility_outlined,
                label:
                    'Visual Screening',
                value:
                    widget.visualQualityResult !=
                            null
                        ? widget.visualQualityResult!
                            .status
                        : 'No result',
                positive:
                    widget.visualQualityResult !=
                        null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEvidenceTab() {
    final ComplianceResult result =
        widget.complianceResult;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          'Evidence',
          Icons.verified_user_outlined,
        ),
        _surface(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _evidenceHeader(
                'Compliance Decision',
                result.overallStatusLabel,
                _statusColor(
                  result.overallStatus,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Each result below is based on the data currently extracted by Metrify from the submitted product image and scan signals.',
                style:
                    const TextStyle(
                  fontSize: 11.5,
                  height: 1.45,
                  color:
                      Color(0xFF687B86),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _surface(
          padding: EdgeInsets.zero,
          child: Column(
            children: result.checks.map(
              (ComplianceCheck check) {
                return _EvidenceCheckRow(
                  check: check,
                );
              },
            ).toList(),
          ),
        ),
        if (widget.ocrText != null &&
            widget.ocrText!
                .trim()
                .isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildOcrCard(),
        ],
      ],
    );
  }

  Widget _buildOcrCard() {
    return _surface(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            'Raw OCR Text',
            Icons.text_snippet_outlined,
            insideCard: true,
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            constraints:
                const BoxConstraints(
              maxHeight: 280,
            ),
            padding:
                const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color:
                  const Color(0xFFF6F9FB),
              borderRadius:
                  BorderRadius.circular(10),
              border: Border.all(
                color:
                    const Color(0xFFE0E9EF),
              ),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                widget.ocrText!,
                style:
                    const TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color:
                      Color(0xFF42565F),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String title,
    IconData icon, {
    bool insideCard = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        left: insideCard ? 0 : 2,
        bottom: 7,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color:
                const Color(0xFF0879E8),
          ),
          const SizedBox(width: 7),
          Text(
            title,
            style:
                const TextStyle(
              fontSize: 12,
              fontWeight:
                  FontWeight.w900,
              color:
                  Color(0xFF122E58),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    required _FieldState state,
  }) {
    final bool positive =
        state == _FieldState.present;

    final Color valueColor =
        positive
            ? const Color(0xFF344952)
            : const Color(0xFFE84040);

    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 5.5,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style:
                  const TextStyle(
                fontSize: 10.5,
                color:
                    Color(0xFF5D7380),
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 10.8,
                fontWeight:
                    FontWeight.w800,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _signalRow({
    required IconData icon,
    required String label,
    required String value,
    required bool positive,
  }) {
    final Color color = positive
        ? const Color(0xFF12A968)
        : const Color(0xFFE84040);

    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color:
                const Color(0xFF0879E8),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style:
                      const TextStyle(
                    fontSize: 11,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        Color(0xFF344952),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow:
                      TextOverflow.ellipsis,
                  style:
                      TextStyle(
                    fontSize: 10.5,
                    color: color,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            positive
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            size: 18,
            color: color,
          ),
        ],
      ),
    );
  }

  Widget _evidenceHeader(
    String label,
    String value,
    Color color,
  ) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            style:
                const TextStyle(
              fontSize: 11,
              fontWeight:
                  FontWeight.w800,
              color:
                  Color(0xFF607985),
            ),
          ),
        ),
        Container(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color:
                color.withValues(
              alpha: 0.10,
            ),
            borderRadius:
                BorderRadius.circular(7),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight:
                  FontWeight.w900,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _surface({
    required Widget child,
    EdgeInsetsGeometry padding =
        const EdgeInsets.all(12),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(11),
        border: Border.all(
          color:
              const Color(0xFFDDE7F2),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x07000000),
            blurRadius: 9,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      color: Color(0xFFE7EEF3),
    );
  }

  ComplianceCheck? _findCheck({
    required String contains,
  }) {
    for (final ComplianceCheck check
        in widget.complianceResult.checks) {
      if (check.title
          .toLowerCase()
          .contains(contains.toLowerCase())) {
        return check;
      }
    }

    return null;
  }

  String _shortProblem(
    ComplianceCheck check,
  ) {
    final String explanation =
        check.explanation.trim();

    if (explanation.isEmpty) {
      return 'Not Detected';
    }

    if (explanation.length <= 24) {
      return explanation;
    }

    return 'Not Detected';
  }

  String _displayOrMissing(
    String? value,
  ) {
    return _hasValue(value)
        ? value!.trim()
        : 'Not found';
  }

  String _displayOrProblem(
    String? value, {
    required String field,
  }) {
    if (_hasValue(value)) {
      return value!.trim();
    }

    final ComplianceCheck? check =
        _findCheck(
      contains: field,
    );

    if (check != null &&
        check.status ==
            ComplianceStatus.fail) {
      return check.explanation
          .trim()
          .isNotEmpty
          ? check.explanation.trim()
          : 'Not properly declared';
    }

    return 'Not properly declared';
  }

  String _extractBrand(
    String productName,
  ) {
    if (productName ==
        'Not detected') {
      return 'Not detected';
    }

    final List<String> words =
        productName.split(
      ' ',
    );

    if (words.length <= 1) {
      return productName;
    }

    return words.first;
  }

  Color _statusColor(
    ComplianceStatus status,
  ) {
    switch (status) {
      case ComplianceStatus.pass:
        return const Color(
          0xFF12A968,
        );

      case ComplianceStatus.fail:
        return const Color(
          0xFFE84040,
        );

      case ComplianceStatus.review:
        return const Color(
          0xFFF09A1A,
        );

      case ComplianceStatus.notApplicable:
        return const Color(
          0xFF71818A,
        );
    }
  }
}

enum _FieldState {
  present,
  missing,
}

class _DeclarationItem {
  const _DeclarationItem(
    this.label,
    this.value,
    this.icon,
  );

  final String label;
  final String? value;
  final IconData icon;
}

class _DeclarationStatusRow
    extends StatelessWidget {
  const _DeclarationStatusRow({
    required this.item,
    required this.showDivider,
  });

  final _DeclarationItem item;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final bool present =
        item.value != null &&
        item.value!.trim().isNotEmpty;

    final Color color = present
        ? const Color(0xFF12A968)
        : const Color(0xFFE84040);

    return Column(
      children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 9,
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Icon(
                item.icon,
                size: 18,
                color:
                    const Color(0xFF0879E8),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      item.label,
                      style:
                          const TextStyle(
                        fontSize: 10.5,
                        fontWeight:
                            FontWeight.w800,
                        color:
                            Color(0xFF42565F),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      present
                          ? item.value!
                          : 'Not found',
                      maxLines: 3,
                      overflow:
                          TextOverflow.ellipsis,
                      style:
                          TextStyle(
                        fontSize: 10.5,
                        height: 1.3,
                        fontWeight:
                            FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Icon(
                present
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                size: 17,
                color: color,
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            color:
                Color(0xFFE7EEF3),
          ),
      ],
    );
  }
}

class _EvidenceCheckRow
    extends StatelessWidget {
  const _EvidenceCheckRow({
    required this.check,
  });

  final ComplianceCheck check;

  @override
  Widget build(BuildContext context) {
    final Color color =
        _evidenceStatusColor(
      check.status,
    );

    final IconData icon =
        _evidenceStatusIcon(
      check.status,
    );

    return Column(
      children: [
        Padding(
          padding:
              const EdgeInsets.fromLTRB(
            12,
            10,
            12,
            10,
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 18,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            check.title,
                            style:
                                const TextStyle(
                              fontSize: 10.8,
                              fontWeight:
                                  FontWeight.w800,
                              color:
                                  Color(
                                0xFF344952,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          _statusLabel(
                            check.status,
                          ),
                          style:
                              TextStyle(
                            fontSize: 8.5,
                            fontWeight:
                                FontWeight.w900,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      check.explanation,
                      maxLines: 3,
                      overflow:
                          TextOverflow.ellipsis,
                      style:
                          const TextStyle(
                        fontSize: 10,
                        height: 1.35,
                        color:
                            Color(0xFF71818A),
                      ),
                    ),
                    if (check.detectedValue !=
                            null &&
                        check.detectedValue!
                            .trim()
                            .isNotEmpty)
                      Padding(
                        padding:
                            const EdgeInsets.only(
                          top: 4,
                        ),
                        child: Text(
                          'Detected: ${check.detectedValue}',
                          style:
                              const TextStyle(
                            fontSize: 9.5,
                            fontWeight:
                                FontWeight.w700,
                            color:
                                Color(
                              0xFF0879E8,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(
          height: 1,
          color: Color(0xFFE7EEF3),
        ),
      ],
    );
  }
}

Color _evidenceStatusColor(
  ComplianceStatus status,
) {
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

IconData _evidenceStatusIcon(
  ComplianceStatus status,
) {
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

String _statusLabel(
  ComplianceStatus status,
) {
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