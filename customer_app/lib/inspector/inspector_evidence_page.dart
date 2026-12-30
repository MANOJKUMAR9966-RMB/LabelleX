import 'package:flutter/material.dart';

const Color inspectorEvidencePrimaryColor =
    Color(0xFF176B87);

const Color inspectorEvidenceDarkTextColor =
    Color(0xFF163746);

const Color inspectorEvidenceSecondaryTextColor =
    Color(0xFF6B7B84);

const Color inspectorEvidenceBackgroundColor =
    Color(0xFFF5F9FB);

class InspectorEvidencePage extends StatefulWidget {
  const InspectorEvidencePage({
    super.key,
    this.caseId = 'MTR-260905-001',
  });

  final String caseId;

  @override
  State<InspectorEvidencePage> createState() =>
      _InspectorEvidencePageState();
}

class _InspectorEvidencePageState
    extends State<InspectorEvidencePage> {
  int _selectedEvidenceTab = 0;
  bool _showRawOcr = false;
  bool _showAllSignals = false;

  final List<_EvidenceCheck> _checks = const [
    _EvidenceCheck(
      title: 'Product / commodity',
      value: 'Packaged Rice',
      confidence: '98%',
      status: 'DETECTED',
    ),
    _EvidenceCheck(
      title: 'Net quantity',
      value: '5 kg',
      confidence: '96%',
      status: 'DETECTED',
    ),
    _EvidenceCheck(
      title: 'MRP',
      value: '₹420',
      confidence: '94%',
      status: 'DETECTED',
    ),
    _EvidenceCheck(
      title: 'Manufacturer / packer',
      value: 'ABC Foods Pvt. Ltd.',
      confidence: '91%',
      status: 'DETECTED',
    ),
    _EvidenceCheck(
      title: 'Date / batch',
      value: 'Batch text detected',
      confidence: '73%',
      status: 'REVIEW',
    ),
    _EvidenceCheck(
      title: 'Consumer care',
      value: '1800-XXX-XXXX',
      confidence: '89%',
      status: 'DETECTED',
    ),
  ];

  final List<_VisionSignal> _visionSignals = const [
    _VisionSignal(
      title: 'Label region detected',
      detail:
          'Primary declaration area was identified in the submitted package image.',
      state: 'SIGNAL',
      icon: Icons.crop_free_rounded,
    ),
    _VisionSignal(
      title: 'Text region coverage',
      detail:
          'Important text regions appear visually available for inspector review.',
      state: 'SIGNAL',
      icon: Icons.text_fields_rounded,
    ),
    _VisionSignal(
      title: 'Potential readability issue',
      detail:
          'Visual geometry should be checked physically before concluding whether character size or prominence is compliant.',
      state: 'REVIEW',
      icon: Icons.visibility_outlined,
    ),
    _VisionSignal(
      title: 'Tampering indicator',
      detail:
          'No automated tampering conclusion is produced by the current prototype.',
      state: 'LIMITED',
      icon: Icons.security_outlined,
    ),
  ];

  final List<_BarcodeSignal> _barcodeSignals = const [
    _BarcodeSignal(
      label: 'Code detected',
      value: '8901234567890',
      status: 'DETECTED',
    ),
    _BarcodeSignal(
      label: 'Format',
      value: '1D / retail code signal',
      status: 'AVAILABLE',
    ),
    _BarcodeSignal(
      label: 'Cross-reference',
      value: 'Supplementary verification',
      status: 'REVIEW',
    ),
  ];

  void _showEvidenceViewer() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding:
              const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 30,
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding:
                        const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize:
                          MainAxisSize.min,
                      children: [
                        Container(
                          width: 240,
                          height: 330,
                          decoration:
                              BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(
                              14,
                            ),
                          ),
                          child: const Column(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .center,
                            children: [
                              Icon(
                                Icons
                                    .inventory_2_outlined,
                                size: 76,
                                color:
                                    inspectorEvidencePrimaryColor,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'PACKAGE LABEL',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight:
                                      FontWeight.w900,
                                  color:
                                      inspectorEvidenceDarkTextColor,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Evidence preview',
                                style: TextStyle(
                                  fontSize: 11,
                                  color:
                                      inspectorEvidenceSecondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Tap the image area to inspect submitted evidence.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: IconButton(
                    onPressed: () {
                      Navigator.of(
                        dialogContext,
                      ).pop();
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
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
          margin:
              const EdgeInsets.fromLTRB(
            14,
            0,
            14,
            16,
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),
        ),
      );
  }

  void _showRawOcrViewer() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.fromLTRB(
              18,
              6,
              18,
              22,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Raw OCR output',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color:
                          inspectorEvidenceDarkTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Machine-extracted text shown for inspector reference.',
                    style: TextStyle(
                      fontSize: 10,
                      color:
                          inspectorEvidenceSecondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:
                          inspectorEvidenceBackgroundColor,
                      borderRadius:
                          BorderRadius.circular(
                        13,
                      ),
                    ),
                    child: const Text(
                      'ABC FOODS PVT. LTD.\n'
                      'PACKAGED RICE\n'
                      'NET QTY: 5 kg\n'
                      'MRP: ₹420\n'
                      'PKD / BATCH: AUG 2026\n'
                      'CUSTOMER CARE: 1800-XXX-XXXX\n'
                      '8901234567890',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.65,
                        fontWeight:
                            FontWeight.w600,
                        color:
                            inspectorEvidenceDarkTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(
                          sheetContext,
                        ).pop();
                      },
                      style:
                          FilledButton.styleFrom(
                        backgroundColor:
                            inspectorEvidencePrimaryColor,
                        minimumSize:
                            const Size.fromHeight(
                          44,
                        ),
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            10,
                          ),
                        ),
                      ),
                      child: const Text(
                        'CLOSE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                              FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
          inspectorEvidenceBackgroundColor,
      appBar: AppBar(
        backgroundColor:
            inspectorEvidenceBackgroundColor,
        foregroundColor:
            inspectorEvidenceDarkTextColor,
        elevation: 0,
        surfaceTintColor:
            inspectorEvidenceBackgroundColor,
        title: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Evidence',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color:
                    inspectorEvidenceDarkTextColor,
              ),
            ),
            Text(
              widget.caseId,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color:
                    inspectorEvidenceSecondaryTextColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Evidence options',
            onPressed: () {
              _showMessage(
                'Evidence options will be connected to the case workflow.',
              );
            },
            icon: const Icon(
              Icons.more_horiz_rounded,
              color:
                  inspectorEvidenceDarkTextColor,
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
            24,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildCaseStrip(),
              const SizedBox(height: 12),
              _buildEvidenceTabs(),
              const SizedBox(height: 12),
              if (_selectedEvidenceTab == 0)
                _buildImageEvidence()
              else if (_selectedEvidenceTab == 1)
                _buildOcrEvidence()
              else
                _buildSignalEvidence(),
              const SizedBox(height: 14),
              _buildDeclarationChecks(),
              const SizedBox(height: 14),
              _buildBarcodeSection(),
              const SizedBox(height: 14),
              _buildEvidenceDisclaimer(),
              const SizedBox(height: 14),
              _buildEvidenceActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCaseStrip() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFE2EAED),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 48,
            decoration: BoxDecoration(
              color:
                  inspectorEvidencePrimaryColor
                      .withValues(
                alpha: 0.08,
              ),
              borderRadius:
                  BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 23,
              color:
                  inspectorEvidencePrimaryColor,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  widget.caseId,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        inspectorEvidencePrimaryColor,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Packaged Rice',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        inspectorEvidenceDarkTextColor,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Customer submitted evidence',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight:
                        FontWeight.w600,
                    color:
                        inspectorEvidenceSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 7,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Colors.orange
                  .withValues(
                alpha: 0.10,
              ),
              borderRadius:
                  BorderRadius.circular(7),
            ),
            child: const Text(
              'REVIEW',
              style: TextStyle(
                fontSize: 7,
                fontWeight:
                    FontWeight.w900,
                color: Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceTabs() {
    const tabs = [
      (
        'Image',
        Icons.image_outlined,
      ),
      (
        'OCR',
        Icons.document_scanner_outlined,
      ),
      (
        'Signals',
        Icons.insights_outlined,
      ),
    ];

    return Container(
      padding:
          const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE3EAEE),
        ),
      ),
      child: Row(
        children: List.generate(
          tabs.length,
          (index) {
            final selected =
                _selectedEvidenceTab ==
                    index;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedEvidenceTab =
                        index;
                  });
                },
                child: AnimatedContainer(
                  duration:
                      const Duration(
                    milliseconds: 180,
                  ),
                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? inspectorEvidencePrimaryColor
                        : Colors.transparent,
                    borderRadius:
                        BorderRadius.circular(
                      9,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Icon(
                        tabs[index].$2,
                        size: 15,
                        color: selected
                            ? Colors.white
                            : inspectorEvidenceSecondaryTextColor,
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      Text(
                        tabs[index].$1,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight:
                              FontWeight.w900,
                          color: selected
                              ? Colors.white
                              : inspectorEvidenceDarkTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildImageEvidence() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'Package image',
          'Original submitted evidence',
        ),
        const SizedBox(height: 7),
        GestureDetector(
          onTap: _showEvidenceViewer,
          child: Container(
            width: double.infinity,
            height: 275,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(15),
              border: Border.all(
                color:
                    const Color(0xFFE1E8EB),
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration:
                            BoxDecoration(
                          color:
                              inspectorEvidencePrimaryColor
                                  .withValues(
                            alpha: 0.08,
                          ),
                          borderRadius:
                              BorderRadius.circular(
                            21,
                          ),
                        ),
                        child: const Icon(
                          Icons
                              .inventory_2_outlined,
                          size: 44,
                          color:
                              inspectorEvidencePrimaryColor,
                        ),
                      ),
                      const SizedBox(
                        height: 12,
                      ),
                      const Text(
                        'Evidence image preview',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              FontWeight.w900,
                          color:
                              inspectorEvidenceDarkTextColor,
                        ),
                      ),
                      const SizedBox(
                        height: 4,
                      ),
                      const Text(
                        'Tap to inspect submitted image',
                        style: TextStyle(
                          fontSize: 9,
                          color:
                              inspectorEvidenceSecondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black
                          .withValues(
                        alpha: 0.62,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        7,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons
                              .zoom_in_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                        SizedBox(width: 3),
                        Text(
                          'OPEN',
                          style: TextStyle(
                            fontSize: 7,
                            fontWeight:
                                FontWeight.w900,
                            color:
                                Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: _metadataTile(
                'SOURCE',
                'Customer upload',
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: _metadataTile(
                'CAPTURE',
                '05 Sep 2026 • 09:12 AM',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metadataTile(
    String label,
    String value,
  ) {
    return Container(
      padding:
          const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(11),
        border: Border.all(
          color: const Color(0xFFE3EAEE),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 6.8,
              fontWeight:
                  FontWeight.w900,
              letterSpacing: 0.5,
              color:
                  inspectorEvidenceSecondaryTextColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 2,
            overflow:
                TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight:
                  FontWeight.w800,
              color:
                  inspectorEvidenceDarkTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOcrEvidence() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'OCR extraction',
          'Structured text detected from package evidence',
        ),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 5,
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
              _ocrRow(
                'ABC FOODS PVT. LTD.',
                '97%',
              ),
              _ocrRow(
                'PACKAGED RICE',
                '98%',
              ),
              _ocrRow(
                'NET QTY: 5 kg',
                '96%',
              ),
              _ocrRow(
                'MRP: ₹420',
                '94%',
              ),
              _ocrRow(
                'PKD / BATCH: AUG 2026',
                '73%',
              ),
              _ocrRow(
                'CUSTOMER CARE: 1800-XXX-XXXX',
                '89%',
                last: true,
              ),
              const SizedBox(height: 5),
              SwitchListTile.adaptive(
                dense: true,
                contentPadding:
                    EdgeInsets.zero,
                title: const Text(
                  'Show raw OCR text',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight:
                        FontWeight.w800,
                    color:
                        inspectorEvidenceDarkTextColor,
                  ),
                ),
                subtitle: const Text(
                  'Useful for evidence inspection',
                  style: TextStyle(
                    fontSize: 8,
                    color:
                        inspectorEvidenceSecondaryTextColor,
                  ),
                ),
                value: _showRawOcr,
                activeThumbColor:
                    inspectorEvidencePrimaryColor,
                onChanged: (value) {
                  setState(() {
                    _showRawOcr = value;
                  });

                  if (value) {
                    _showRawOcrViewer();
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ocrRow(
    String text,
    String confidence, {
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
          const Icon(
            Icons.text_snippet_outlined,
            size: 14,
            color:
                inspectorEvidenceSecondaryTextColor,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight:
                    FontWeight.w700,
                color:
                    inspectorEvidenceDarkTextColor,
              ),
            ),
          ),
          Text(
            confidence,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight:
                  FontWeight.w900,
              color:
                  inspectorEvidencePrimaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignalEvidence() {
    final visibleSignals =
        _showAllSignals
            ? _visionSignals
            : _visionSignals.take(3).toList();

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'Computer-vision & rule signals',
          'Assistive signals requiring inspector interpretation',
        ),
        const SizedBox(height: 7),
        ...visibleSignals.map(
          _visionSignalCard,
        ),
        if (_visionSignals.length > 3)
          Center(
            child: TextButton(
              onPressed: () {
                setState(() {
                  _showAllSignals =
                      !_showAllSignals;
                });
              },
              child: Text(
                _showAllSignals
                    ? 'SHOW LESS'
                    : 'VIEW ALL SIGNALS',
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      inspectorEvidencePrimaryColor,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _visionSignalCard(
    _VisionSignal item,
  ) {
    final review =
        item.state == 'REVIEW';

    final color = review
        ? Colors.orange
        : inspectorEvidencePrimaryColor;

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 7,
      ),
      padding:
          const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFE3EAEE),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(
                alpha: 0.08,
              ),
              borderRadius:
                  BorderRadius.circular(10),
            ),
            child: Icon(
              item.icon,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style:
                            const TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              FontWeight.w900,
                          color:
                              inspectorEvidenceDarkTextColor,
                        ),
                      ),
                    ),
                    _signalBadge(
                      item.state,
                      review,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.detail,
                  style:
                      const TextStyle(
                    fontSize: 8.5,
                    height: 1.35,
                    color:
                        inspectorEvidenceSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _signalBadge(
    String text,
    bool review,
  ) {
    final color = review
        ? Colors.orange
        : inspectorEvidencePrimaryColor;

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.09,
        ),
        borderRadius:
            BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 6.5,
          fontWeight:
              FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _buildDeclarationChecks() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'Declaration checks',
          'Parser output linked to the evidence record',
        ),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(
            horizontal: 11,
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
            children: _checks
                .map(_declarationCheck)
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _declarationCheck(
    _EvidenceCheck item,
  ) {
    final review =
        item.status == 'REVIEW';

    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical: 9,
      ),
      decoration:
          const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFEAEFF2),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            review
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline_rounded,
            size: 17,
            color: review
                ? Colors.orange
                : Colors.green.shade700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style:
                      const TextStyle(
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w700,
                    color:
                        inspectorEvidenceSecondaryTextColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  style:
                      const TextStyle(
                    fontSize: 9.8,
                    fontWeight:
                        FontWeight.w900,
                    color:
                        inspectorEvidenceDarkTextColor,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.end,
            children: [
              Text(
                item.confidence,
                style:
                    const TextStyle(
                  fontSize: 8,
                  fontWeight:
                      FontWeight.w900,
                  color:
                      inspectorEvidencePrimaryColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.status,
                style: TextStyle(
                  fontSize: 6.5,
                  fontWeight:
                      FontWeight.w900,
                  color: review
                      ? Colors.orange.shade800
                      : Colors.green.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarcodeSection() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'Barcode / reference signal',
          'Supplementary machine-readable evidence',
        ),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.all(11),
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
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color:
                          inspectorEvidencePrimaryColor
                              .withValues(
                        alpha: 0.08,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                    ),
                    child: const Icon(
                      Icons.qr_code_2_rounded,
                      size: 24,
                      color:
                          inspectorEvidencePrimaryColor,
                    ),
                  ),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Machine-readable code detected',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight:
                                FontWeight.w900,
                            color:
                                inspectorEvidenceDarkTextColor,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Supplementary cross-verification evidence.',
                          style: TextStyle(
                            fontSize: 8,
                            color:
                                inspectorEvidenceSecondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ..._barcodeSignals.map(
                _barcodeRow,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _barcodeRow(
    _BarcodeSignal item,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        vertical: 8,
      ),
      decoration:
          const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Color(0xFFEAEFF2),
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              item.label,
              style:
                  const TextStyle(
                fontSize: 8,
                fontWeight:
                    FontWeight.w600,
                color:
                    inspectorEvidenceSecondaryTextColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              item.value,
              style:
                  const TextStyle(
                fontSize: 8.5,
                fontWeight:
                    FontWeight.w800,
                color:
                    inspectorEvidenceDarkTextColor,
              ),
            ),
          ),
          Text(
            item.status,
            style:
                const TextStyle(
              fontSize: 6.5,
              fontWeight:
                  FontWeight.w900,
              color:
                  inspectorEvidencePrimaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceDisclaimer() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color:
            inspectorEvidencePrimaryColor
                .withValues(
          alpha: 0.055,
        ),
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color:
              inspectorEvidencePrimaryColor
                  .withValues(
            alpha: 0.12,
          ),
        ),
      ),
      child: const Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 17,
            color:
                inspectorEvidencePrimaryColor,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Automated OCR, computer-vision and barcode signals are assistive evidence. Final inspection findings remain with the authorized inspector.',
              style: TextStyle(
                fontSize: 8,
                height: 1.4,
                fontWeight:
                    FontWeight.w600,
                color:
                    inspectorEvidenceSecondaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _showRawOcrViewer,
            icon: const Icon(
              Icons.text_snippet_outlined,
              size: 15,
            ),
            label: const Text(
              'VIEW OCR',
            ),
            style:
                OutlinedButton.styleFrom(
              minimumSize:
                  const Size.fromHeight(44),
              foregroundColor:
                  inspectorEvidenceDarkTextColor,
              side: const BorderSide(
                color:
                    inspectorEvidencePrimaryColor,
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(10),
              ),
              textStyle:
                  const TextStyle(
                fontSize: 8,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            onPressed: () {
              _showMessage(
                'Evidence accepted for inspector review.',
              );
            },
            icon: const Icon(
              Icons.fact_check_outlined,
              size: 15,
            ),
            label: const Text(
              'MARK REVIEWED',
            ),
            style:
                FilledButton.styleFrom(
              minimumSize:
                  const Size.fromHeight(44),
              backgroundColor:
                  inspectorEvidencePrimaryColor,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(10),
              ),
              textStyle:
                  const TextStyle(
                fontSize: 8,
                fontWeight:
                    FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionHeading(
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
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color:
                inspectorEvidenceDarkTextColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 8,
            color:
                inspectorEvidenceSecondaryTextColor,
          ),
        ),
      ],
    );
  }
}

class _EvidenceCheck {
  const _EvidenceCheck({
    required this.title,
    required this.value,
    required this.confidence,
    required this.status,
  });

  final String title;
  final String value;
  final String confidence;
  final String status;
}

class _VisionSignal {
  const _VisionSignal({
    required this.title,
    required this.detail,
    required this.state,
    required this.icon,
  });

  final String title;
  final String detail;
  final String state;
  final IconData icon;
}

class _BarcodeSignal {
  const _BarcodeSignal({
    required this.label,
    required this.value,
    required this.status,
  });

  final String label;
  final String value;
  final String status;
}