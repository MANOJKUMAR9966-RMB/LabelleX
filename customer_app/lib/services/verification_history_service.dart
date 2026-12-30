import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../declaration_parser.dart';
import '../models/compliance_result.dart';
import '../models/verification_history_record.dart';
import 'visual_food_quality_service.dart';

class VerificationHistoryService {
  VerificationHistoryService._();

  static final VerificationHistoryService instance =
      VerificationHistoryService._();

  static const String _storageKey =
      'metrify_verification_history_v1';

  Future<List<VerificationHistoryRecord>> getRecords() async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    final String? stored =
        preferences.getString(_storageKey);

    if (stored == null || stored.trim().isEmpty) {
      return const <VerificationHistoryRecord>[];
    }

    try {
      final Object? decoded = jsonDecode(stored);

      if (decoded is! List) {
        return const <VerificationHistoryRecord>[];
      }

      final List<VerificationHistoryRecord> records =
          <VerificationHistoryRecord>[];

      for (final Object? item in decoded) {
        if (item is! Map) {
          continue;
        }

        try {
          records.add(
            VerificationHistoryRecord.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        } catch (_) {
          // Ignore a corrupted record and preserve
          // all other usable history records.
        }
      }

      records.sort(
        (
          VerificationHistoryRecord a,
          VerificationHistoryRecord b,
        ) =>
            b.verifiedAt.compareTo(a.verifiedAt),
      );

      return List<VerificationHistoryRecord>.unmodifiable(
        records,
      );
    } catch (_) {
      return const <VerificationHistoryRecord>[];
    }
  }

  Future<void> saveRecord(
    VerificationHistoryRecord record,
  ) async {
    final List<VerificationHistoryRecord> records =
        await getRecords();

    final List<VerificationHistoryRecord> updated =
        <VerificationHistoryRecord>[
      record,
      ...records.where(
        (
          VerificationHistoryRecord existing,
        ) =>
            existing.id != record.id,
      ),
    ];

    final String encoded = jsonEncode(
      updated
          .map(
            (
              VerificationHistoryRecord item,
            ) =>
                item.toJson(),
          )
          .toList(),
    );

    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    await preferences.setString(
      _storageKey,
      encoded,
    );
  }

  Future<void> deleteRecord(
    String id,
  ) async {
    final List<VerificationHistoryRecord> records =
        await getRecords();

    final List<VerificationHistoryRecord> updated =
        records
            .where(
              (
                VerificationHistoryRecord record,
              ) =>
                  record.id != id,
            )
            .toList();

    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    await preferences.setString(
      _storageKey,
      jsonEncode(
        updated
            .map(
              (
                VerificationHistoryRecord item,
              ) =>
                  item.toJson(),
            )
            .toList(),
      ),
    );
  }

  Future<void> clearAll() async {
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();

    await preferences.remove(_storageKey);
  }

  Future<VerificationHistoryRecord?>
      getRecordById(
    String id,
  ) async {
    final List<VerificationHistoryRecord> records =
        await getRecords();

    for (final VerificationHistoryRecord record
        in records) {
      if (record.id == id) {
        return record;
      }
    }

    return null;
  }

  VerificationHistoryRecord createRecord({
    required String verificationMethod,
    required DateTime verifiedAt,
    required ProductDeclarations declarations,
    required ComplianceResult complianceResult,
    String? barcode,
    String? ocrText,
  }) {
    final String id =
        _createRecordId(verifiedAt);

    final List<VerificationHistoryCheck> checks =
        complianceResult.checks
            .map(
              (
                ComplianceCheck check,
              ) =>
                  VerificationHistoryCheck(
                ruleId: check.ruleId,
                title: check.title,
                requirement: check.requirement,
                status: check.status,
                severity: check.severity,
                detectedValue:
                    check.detectedValue,
                explanation:
                    check.explanation,
                confidence:
                    check.confidence,
              ),
            )
            .toList();

    return VerificationHistoryRecord(
      id: id,
      verifiedAt: verifiedAt,
      verificationMethod:
          verificationMethod,
      barcode: barcode,
      productName:
          declarations.productName,
      manufacturer:
          declarations.manufacturer,
      countryOfOrigin:
          declarations.countryOfOrigin,
      genericName:
          declarations.commonOrGenericName,
      netQuantity:
          declarations.netQuantity,
      manufactureDate:
          declarations.packedDate,
      bestBeforeUseBy:
          declarations.bestBefore,
      mrp:
          declarations.mrp,
      consumerCare:
          declarations.consumerCare,
      dimensions:
          declarations.dimensions,
      unitSalePrice:
          declarations.unitSalePrice,
      importer:
          declarations.importer,
      ocrText: ocrText,
      registeredProductName:
          complianceResult.registeredProductName,
      barcodeMatched:
          complianceResult.barcodeMatched,
      crossVerificationFindings:
          List<String>.unmodifiable(
        complianceResult.crossVerificationFindings,
      ),
      checks:
          List<VerificationHistoryCheck>.unmodifiable(
        checks,
      ),
      score:
          complianceResult.compliancePercentage,
      overallStatus:
          complianceResult.overallStatus,
      overallStatusLabel:
          complianceResult.overallStatusLabel,
      riskLevel:
          complianceResult.riskLevel,
      passedChecks:
          complianceResult.passedChecks,
      reviewChecks:
          complianceResult.reviewChecks,
      failedChecks:
          complianceResult.failedChecks,
    );
  }

  VerificationHistoryRecord
      createVisualFoodQualityRecord({
    required VisualFoodQualityResult result,
  }) {
    final String id =
        _createRecordId(result.analyzedAt);

    final List<String> findings =
        <String>[
      ...result.observations,
      'Confidence: ${result.confidence}',
      'Limitation: ${result.limitation}',
    ];

    return VerificationHistoryRecord(
      id: id,
      verifiedAt: result.analyzedAt,
      verificationMethod:
          'Visual Food Quality',
      barcode: null,
      productName:
          'Visual Food Quality Screening',
      manufacturer: null,
      countryOfOrigin: null,
      genericName:
          result.status,
      netQuantity: null,
      manufactureDate: null,
      bestBeforeUseBy: null,
      mrp: null,
      consumerCare: null,
      dimensions: null,
      unitSalePrice: null,
      importer: null,
      ocrText: null,
      registeredProductName: null,
      barcodeMatched: null,
      crossVerificationFindings:
          List<String>.unmodifiable(
        findings,
      ),
      checks:
          const <VerificationHistoryCheck>[],
      score:
          result.score.round(),
      overallStatus:
          ComplianceStatus.review,
      overallStatusLabel:
          result.status,
      riskLevel:
          result.confidence,
      passedChecks: 0,
      reviewChecks: 0,
      failedChecks: 0,
    );
  }

  String _createRecordId(
    DateTime time,
  ) {
    return 'verification_${time.microsecondsSinceEpoch}';
  }
}