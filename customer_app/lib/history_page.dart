import 'package:flutter/material.dart';

import 'models/compliance_result.dart';
import 'models/verification_history_record.dart';
import 'services/verification_history_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({
    super.key,
  });

  @override
  State<HistoryPage> createState() =>
      _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final VerificationHistoryService _historyService =
      VerificationHistoryService.instance;

  List<VerificationHistoryRecord> _records =
      const <VerificationHistoryRecord>[];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final List<VerificationHistoryRecord> records =
          await _historyService.getRecords();

      if (!mounted) {
        return;
      }

      setState(() {
        _records = records;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _records =
            const <VerificationHistoryRecord>[];
        _loading = false;
      });
    }
  }

  Future<void> _deleteRecord(
    VerificationHistoryRecord record,
  ) async {
    await _historyService.deleteRecord(
      record.id,
    );

    await _loadHistory();
  }

  Future<void> _clearHistory() async {
    if (_records.isEmpty) {
      return;
    }

    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (
        BuildContext dialogContext,
      ) {
        return AlertDialog(
          title: const Text(
            'Clear verification history?',
          ),
          content: const Text(
            'All saved verification records on this device will be removed.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(false);
              },
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(true);
              },
              child: const Text('CLEAR'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await _historyService.clearAll();

    await _loadHistory();
  }

  void _openRecord(
    VerificationHistoryRecord record,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            HistoricalVerificationPage(
          record: record,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0879E8),
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 4,
        title: const Text(
          'Verification History',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          if (_records.isNotEmpty)
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
              ),
              onSelected: (
                String value,
              ) {
                if (value == 'clear') {
                  _clearHistory();
                }
              },
              itemBuilder: (
                BuildContext context,
              ) =>
                  const [
                PopupMenuItem<String>(
                  value: 'clear',
                  child: Text(
                    'Clear history',
                  ),
                ),
              ],
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        color: const Color(0xFF0879E8),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF0879E8),
        ),
      );
    }

    if (_records.isEmpty) {
      return ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          24,
          60,
          24,
          30,
        ),
        children: const [
          _EmptyHistoryState(),
        ],
      );
    }

    return ListView(
      physics:
          const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        28,
      ),
      children: [
        _HistoryHeader(
          count: _records.length,
        ),
        const SizedBox(height: 16),
        ..._records.map(
          (
            VerificationHistoryRecord record,
          ) =>
              Padding(
            padding:
                const EdgeInsets.only(bottom: 12),
            child: _HistoryCard(
              record: record,
              onTap: () {
                _openRecord(record);
              },
              onDelete: () {
                _deleteRecord(record);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader({
    required this.count,
  });

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        18,
        18,
        18,
        17,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFDDE7F2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius:
                  BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.history_rounded,
              color: Color(0xFF0879E8),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Verification history',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF263942),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$count saved verification${count == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF71818A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.record,
    required this.onTap,
    required this.onDelete,
  });

  final VerificationHistoryRecord record;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final _HistoryVisual visual =
        _historyVisualForRecord(record);

    final String identity =
        _firstAvailable([
              record.productName,
              record.genericName,
              record.manufacturer,
            ]) ??
            'Product identity not detected';

    final String secondary =
        record.barcode != null &&
                record.barcode!.trim().isNotEmpty
            ? 'Code ${record.barcode}'
            : record.verificationMethod;

    return Dismissible(
      key: ValueKey<String>(
        record.id,
      ),
      direction:
          DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding:
            const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEDEC),
          borderRadius:
              BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Color(0xFFC0392B),
        ),
      ),
      child: Material(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius:
              BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(16),
              border: Border.all(
                color:
                    const Color(0xFFDDE7F2),
              ),
            ),
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color:
                        visual.backgroundColor,
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                  child: Icon(
                    visual.icon,
                    color: visual.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        identity,
                        maxLines: 2,
                        overflow:
                            TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.25,
                          fontWeight:
                              FontWeight.w800,
                          color:
                              Color(0xFF263942),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        secondary,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color:
                              Color(0xFF71818A),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _MiniTag(
                            icon: Icons
                                .schedule_outlined,
                            text:
                                _formatDateTime(
                              record.verifiedAt,
                            ),
                          ),
                          _MiniTag(
                            icon: Icons
                                .verified_outlined,
                            text:
                                record.verificationMethod,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _StatusBadge(
                  label: _isVisualFoodQualityRecord(
                          record)
                      ? _visualHistoryStatusLabel(
                          record,
                        )
                      : _historyStatusLabel(
                          record,
                        ),
                  color: visual.color,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints:
          const BoxConstraints(maxWidth: 190),
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F8FB),
        borderRadius:
            BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color:
                const Color(0xFF71818A),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight:
                    FontWeight.w700,
                color:
                    Color(0xFF647780),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color:
            color.withValues(alpha: 0.10),
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}

class _EmptyHistoryState
    extends StatelessWidget {
  const _EmptyHistoryState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF3FF),
            borderRadius:
                BorderRadius.circular(28),
          ),
          child: const Icon(
            Icons.history_rounded,
            size: 46,
            color: Color(0xFF0879E8),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'No verification history yet',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: Color(0xFF263942),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Completed product verifications will appear here automatically.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            height: 1.45,
            color: Color(0xFF71818A),
          ),
        ),
      ],
    );
  }
}

class HistoricalVerificationPage
    extends StatelessWidget {
  const HistoricalVerificationPage({
    super.key,
    required this.record,
  });

  final VerificationHistoryRecord record;

  @override
  Widget build(BuildContext context) {
    if (_isVisualFoodQualityRecord(record)) {
      return _VisualHistoricalVerificationPage(
        record: record,
      );
    }

    final _HistoryVisual visual =
        _historyVisual(record.overallStatus);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0879E8),
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 4,
        title: const Text(
          'Historical Verification',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          28,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: visual.backgroundColor,
                borderRadius:
                    BorderRadius.circular(18),
                border: Border.all(
                  color: visual.borderColor,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white.withValues(
                        alpha: 0.75,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                              14),
                    ),
                    child: Icon(
                      visual.icon,
                      color: visual.color,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RECORDED ASSESSMENT',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight:
                                FontWeight.w900,
                            letterSpacing: 1,
                            color:
                                Color(0xFF71818A),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          record.overallStatusLabel,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight:
                                FontWeight.w900,
                            color: visual.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _HistoricalCard(
              title: 'Product',
              icon:
                  Icons.inventory_2_outlined,
              children: [
                _HistoricalRow(
                  label: 'Product name',
                  value:
                      _displayValue(
                    record.productName,
                  ),
                ),
                _HistoricalRow(
                  label: 'Generic name',
                  value:
                      _displayValue(
                    record.genericName,
                  ),
                ),
                _HistoricalRow(
                  label: 'Manufacturer',
                  value:
                      _displayValue(
                    record.manufacturer,
                  ),
                ),
                _HistoricalRow(
                  label: 'Country of origin',
                  value:
                      _displayValue(
                    record.countryOfOrigin,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _HistoricalCard(
              title: 'Verification',
              icon:
                  Icons.verified_outlined,
              children: [
                _HistoricalRow(
                  label: 'Method',
                  value:
                      record.verificationMethod,
                ),
                _HistoricalRow(
                  label: 'Date & time',
                  value:
                      _formatDateTime(
                    record.verifiedAt,
                  ),
                ),
                _HistoricalRow(
                  label: 'Barcode',
                  value:
                      _displayValue(
                    record.barcode,
                  ),
                ),
                _HistoricalRow(
                  label: 'Evidence coverage',
                  value:
                      '${record.score}%',
                ),
                _HistoricalRow(
                  label: 'Risk',
                  value:
                      record.riskLevel,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _HistoricalCard(
              title: 'Declarations',
              icon:
                  Icons.description_outlined,
              children: [
                _HistoricalRow(
                  label: 'Net quantity',
                  value:
                      _displayValue(
                    record.netQuantity,
                  ),
                ),
                _HistoricalRow(
                  label: 'MRP',
                  value:
                      _displayValue(
                    record.mrp,
                  ),
                ),
                _HistoricalRow(
                  label:
                      'Manufactured / packed',
                  value:
                      _displayValue(
                    record.manufactureDate,
                  ),
                ),
                _HistoricalRow(
                  label:
                      'Best before / use by',
                  value:
                      _displayValue(
                    record.bestBeforeUseBy,
                  ),
                ),
                _HistoricalRow(
                  label: 'Consumer care',
                  value:
                      _displayValue(
                    record.consumerCare,
                  ),
                ),
                _HistoricalRow(
                  label: 'Importer',
                  value:
                      _displayValue(
                    record.importer,
                  ),
                ),
                _HistoricalRow(
                  label: 'Dimensions',
                  value:
                      _displayValue(
                    record.dimensions,
                  ),
                ),
                _HistoricalRow(
                  label: 'Unit sale price',
                  value:
                      _displayValue(
                    record.unitSalePrice,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _HistoricalCard(
              title: 'Check summary',
              icon: Icons.rule_rounded,
              children: [
                _HistoricalRow(
                  label: 'Passed',
                  value:
                      '${record.passedChecks}',
                ),
                _HistoricalRow(
                  label: 'Review',
                  value:
                      '${record.reviewChecks}',
                ),
                _HistoricalRow(
                  label: 'Failed',
                  value:
                      '${record.failedChecks}',
                ),
              ],
            ),
            if (record
                .crossVerificationFindings
                .isNotEmpty) ...[
              const SizedBox(height: 14),
              _HistoricalCard(
                title: 'Cross-verification',
                icon:
                    Icons.compare_arrows_rounded,
                children: [
                  ...record
                      .crossVerificationFindings
                      .map(
                    (
                      String finding,
                    ) =>
                        Padding(
                      padding:
                          const EdgeInsets.only(
                        bottom: 9,
                      ),
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          const Icon(
                            Icons
                                .fiber_manual_record,
                            size: 7,
                            color:
                                Color(0xFF71818A),
                          ),
                          const SizedBox(
                            width: 9,
                          ),
                          Expanded(
                            child: Text(
                              finding,
                              style:
                                  const TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                color:
                                    Color(
                                  0xFF596E77,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (record.hasOcrText) ...[
              const SizedBox(height: 14),
              _HistoricalCard(
                title: 'OCR evidence',
                icon:
                    Icons.text_snippet_outlined,
                children: [
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(13),
                    decoration:
                        BoxDecoration(
                      color:
                          const Color(0xFFF7FAFB),
                      borderRadius:
                          BorderRadius.circular(
                              12),
                    ),
                    child: SelectableText(
                      record.ocrText!,
                      style:
                          const TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color:
                            Color(0xFF455A64),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            _HistoricalCard(
              title: 'Compliance checks',
              icon:
                  Icons.fact_check_outlined,
              children: [
                ...record.checks.map(
                  (
                    VerificationHistoryCheck check,
                  ) =>
                      _HistoricalCheckRow(
                    check: check,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

bool _isVisualFoodQualityRecord(
  VerificationHistoryRecord record,
) {
  return record.verificationMethod ==
      'Visual Food Quality';
}

_HistoryVisual _historyVisualForRecord(
  VerificationHistoryRecord record,
) {
  if (!_isVisualFoodQualityRecord(record)) {
    return _historyVisual(
      record.overallStatus,
    );
  }

  final String label =
      record.overallStatusLabel.toLowerCase();

  if (label.contains('good')) {
    return const _HistoryVisual(
      color: Color(0xFF168A62),
      backgroundColor: Color(0xFFEAF7F2),
      borderColor: Color(0xFFBFE5D5),
      icon: Icons.check_circle_rounded,
    );
  }

  if (label.contains('degradation')) {
    return const _HistoryVisual(
      color: Color(0xFFC0392B),
      backgroundColor: Color(0xFFFFEDEC),
      borderColor: Color(0xFFF0C5C2),
      icon: Icons.warning_amber_rounded,
    );
  }

  return const _HistoryVisual(
    color: Color(0xFFD27A00),
    backgroundColor: Color(0xFFFFF5E4),
    borderColor: Color(0xFFF0D29A),
    icon: Icons.visibility_outlined,
  );
}

String _visualHistoryStatusLabel(
  VerificationHistoryRecord record,
) {
  final String label =
      record.overallStatusLabel.toLowerCase();

  if (label.contains('good')) {
    return 'LOOKS GOOD';
  }

  if (label.contains('degradation')) {
    return 'CHECK NEEDED';
  }

  return 'REVIEW';
}

class _VisualHistoricalVerificationPage
    extends StatelessWidget {
  const _VisualHistoricalVerificationPage({
    required this.record,
  });

  final VerificationHistoryRecord record;

  @override
  Widget build(BuildContext context) {
    final _HistoryVisual visual =
        _historyVisualForRecord(record);

    final List<String> observations =
        record.crossVerificationFindings
            .where(
              (String value) =>
                  !value.startsWith('Confidence:') &&
                  !value.startsWith('Limitation:'),
            )
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0879E8),
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 4,
        title: const Text(
          'Visual Food Quality',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          28,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                18,
                18,
                18,
                17,
              ),
              decoration: BoxDecoration(
                color: visual.backgroundColor,
                borderRadius:
                    BorderRadius.circular(18),
                border: Border.all(
                  color: visual.borderColor,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white.withValues(
                        alpha: 0.75,
                      ),
                      borderRadius:
                          BorderRadius.circular(
                              14),
                    ),
                    child: Icon(
                      visual.icon,
                      color: visual.color,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'VISUAL CHECK',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight:
                                FontWeight.w900,
                            letterSpacing: 1,
                            color:
                                Color(0xFF71818A),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _visualHeadline(record),
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight:
                                FontWeight.w900,
                            color: visual.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _HistoricalCard(
              title: 'Check details',
              icon:
                  Icons.visibility_outlined,
              children: [
                _HistoricalRow(
                  label: 'Visual score',
                  value:
                      '${record.score} / 100',
                ),
                _HistoricalRow(
                  label: 'Confidence',
                  value:
                      _humanizeValue(
                    record.riskLevel,
                  ),
                ),
                _HistoricalRow(
                  label: 'Checked on',
                  value:
                      _formatDateTime(
                    record.verifiedAt,
                  ),
                ),
              ],
            ),
            if (observations.isNotEmpty) ...[
              const SizedBox(height: 14),
              _HistoricalCard(
                title: 'What we noticed',
                icon:
                    Icons.remove_red_eye_outlined,
                children: [
                  ...observations.map(
                    (
                      String observation,
                    ) =>
                        Padding(
                      padding:
                          const EdgeInsets.only(
                        bottom: 9,
                      ),
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          const Padding(
                            padding:
                                EdgeInsets.only(
                              top: 6,
                            ),
                            child: Icon(
                              Icons.circle,
                              size: 7,
                              color:
                                  Color(0xFF0879E8),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              _friendlyObservation(
                                observation,
                              ),
                              style:
                                  const TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                color:
                                    Color(
                                  0xFF596E77,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            _HistoricalCard(
              title: 'Important',
              icon:
                  Icons.info_outline_rounded,
              children: [
                const Text(
                  'This photo check only looks for visible signs. It cannot confirm food safety, freshness, expiry, or spoilage. A physical check is needed for a definite assessment.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: Color(0xFF596E77),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _visualHeadline(
  VerificationHistoryRecord record,
) {
  final String label =
      record.overallStatusLabel.toLowerCase();

  if (label.contains('good')) {
    return 'Looks good in this photo';
  }

  if (label.contains('degradation')) {
    return 'Some visible concerns found';
  }

  return 'Another look is recommended';
}

String _friendlyObservation(String value) {
  final String lower =
      value.toLowerCase();

  if (lower.contains('overall illumination') &&
      lower.contains('suitable')) {
    return 'The photo has enough light for a basic check.';
  }

  if (lower.contains('very dark regions')) {
    return 'No unusual dark areas were seen.';
  }

  if (lower.contains('very bright regions')) {
    return 'No unusual bright areas were seen.';
  }

  if (lower.contains(
      'consistent visual characteristics')) {
    return 'The visible appearance looks fairly consistent.';
  }

  if (lower.contains('colour information')) {
    return 'The photo has enough colour information for a basic check.';
  }

  if (lower.contains(
      'strong visual degradation indicators')) {
    return 'No strong visible quality concerns were found.';
  }

  return value;
}

String _humanizeValue(String value) {
  final String cleaned =
      value.trim().toLowerCase();

  if (cleaned == 'moderate') {
    return 'Moderate';
  }

  if (cleaned == 'limited') {
    return 'Limited';
  }

  if (cleaned == 'low') {
    return 'Low';
  }

  return value;
}

class _HistoricalCard
    extends StatelessWidget {
  const _HistoricalCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        13,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFDDE7F2),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: const Color(0xFF0879E8),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF263942),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          ...children,
        ],
      ),
    );
  }
}

class _HistoricalRow
    extends StatelessWidget {
  const _HistoricalRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 6,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 124,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF71818A),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF344952),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoricalCheckRow
    extends StatelessWidget {
  const _HistoricalCheckRow({
    required this.check,
  });

  final VerificationHistoryCheck check;

  @override
  Widget build(BuildContext context) {
    final _HistoryVisual visual =
        _historyVisual(
      check.status,
    );

    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 7,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            visual.icon,
            size: 18,
            color: visual.color,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  check.title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight:
                        FontWeight.w700,
                    color:
                        Color(0xFF344952),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  check.explanation,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color:
                        Color(0xFF71818A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _statusLabel(check.status),
            style: TextStyle(
              fontSize: 9,
              fontWeight:
                  FontWeight.w900,
              color: visual.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryVisual {
  const _HistoryVisual({
    required this.color,
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
  });

  final Color color;
  final Color backgroundColor;
  final Color borderColor;
  final IconData icon;
}

_HistoryVisual _historyVisual(
  ComplianceStatus status,
) {
  switch (status) {
    case ComplianceStatus.pass:
      return const _HistoryVisual(
        color: Color(0xFF168A62),
        backgroundColor:
            Color(0xFFEAF7F2),
        borderColor:
            Color(0xFFBFE5D5),
        icon: Icons.check_circle_rounded,
      );

    case ComplianceStatus.fail:
      return const _HistoryVisual(
        color: Color(0xFFC0392B),
        backgroundColor:
            Color(0xFFFFEDEC),
        borderColor:
            Color(0xFFF0C5C2),
        icon: Icons.cancel_rounded,
      );

    case ComplianceStatus.review:
      return const _HistoryVisual(
        color: Color(0xFFD27A00),
        backgroundColor:
            Color(0xFFFFF5E4),
        borderColor:
            Color(0xFFF0D29A),
        icon:
            Icons.warning_amber_rounded,
      );

    case ComplianceStatus.notApplicable:
      return const _HistoryVisual(
        color: Color(0xFF71818A),
        backgroundColor:
            Color(0xFFF3F6F7),
        borderColor:
            Color(0xFFDCE5E9),
        icon:
            Icons.remove_circle_outline,
      );
  }
}

String _historyStatusLabel(
  VerificationHistoryRecord record,
) {
  switch (record.overallStatus) {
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

String? _firstAvailable(
  List<String?> values,
) {
  for (final String? value in values) {
    if (value != null &&
        value.trim().isNotEmpty) {
      return value.trim();
    }
  }

  return null;
}

String _displayValue(
  String? value,
) {
  if (value == null ||
      value.trim().isEmpty) {
    return 'Not available';
  }

  return value.trim();
}

String _formatDateTime(
  DateTime value,
) {
  final String day =
      value.day.toString().padLeft(2, '0');

  final String month =
      value.month.toString().padLeft(2, '0');

  final String year =
      value.year.toString();

  final String hour =
      value.hour.toString().padLeft(2, '0');

  final String minute =
      value.minute.toString().padLeft(2, '0');

  return '$day/$month/$year  $hour:$minute';
}