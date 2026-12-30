import '../models/compliance_result.dart';

class VerificationHistoryRecord {
  const VerificationHistoryRecord({
    required this.id,
    required this.verifiedAt,
    required this.verificationMethod,
    this.barcode,
    this.productName,
    this.manufacturer,
    this.countryOfOrigin,
    this.genericName,
    this.netQuantity,
    this.manufactureDate,
    this.bestBeforeUseBy,
    this.mrp,
    this.consumerCare,
    this.dimensions,
    this.unitSalePrice,
    this.importer,
    this.ocrText,
    this.registeredProductName,
    this.barcodeMatched,
    this.crossVerificationFindings =
        const <String>[],
    this.checks =
        const <VerificationHistoryCheck>[],
    this.visualQualityScore,
    this.visualQualityStatus,
    this.visualQualityConfidence,
    this.visualQualityObservations =
        const <String>[],
    this.visualQualityAnalyzedAt,
    this.visualQualityLimitation,
    required this.score,
    required this.overallStatus,
    required this.overallStatusLabel,
    required this.riskLevel,
    required this.passedChecks,
    required this.reviewChecks,
    required this.failedChecks,
  });

  final String id;
  final DateTime verifiedAt;
  final String verificationMethod;

  final String? barcode;

  final String? productName;
  final String? manufacturer;
  final String? countryOfOrigin;
  final String? genericName;
  final String? netQuantity;
  final String? manufactureDate;
  final String? bestBeforeUseBy;
  final String? mrp;
  final String? consumerCare;
  final String? dimensions;
  final String? unitSalePrice;
  final String? importer;

  final String? ocrText;

  final String? registeredProductName;
  final bool? barcodeMatched;

  final List<String> crossVerificationFindings;

  final List<VerificationHistoryCheck> checks;

  /// Visual Food Quality Screening evidence.
  ///
  /// These fields are nullable so previously saved history records remain
  /// fully compatible with the updated model.
  final double? visualQualityScore;
  final String? visualQualityStatus;
  final String? visualQualityConfidence;
  final List<String> visualQualityObservations;
  final DateTime? visualQualityAnalyzedAt;
  final String? visualQualityLimitation;

  final int score;
  final ComplianceStatus overallStatus;
  final String overallStatusLabel;
  final String riskLevel;

  final int passedChecks;
  final int reviewChecks;
  final int failedChecks;

  bool get hasBarcode =>
      barcode != null &&
      barcode!.trim().isNotEmpty;

  bool get hasOcrText =>
      ocrText != null &&
      ocrText!.trim().isNotEmpty;

  bool get hasCrossVerification =>
      crossVerificationFindings.isNotEmpty;

  bool get hasProductIdentity =>
      productName != null &&
      productName!.trim().isNotEmpty;

  bool get hasManufacturer =>
      manufacturer != null &&
      manufacturer!.trim().isNotEmpty;

  bool get hasVisualQualityScreening =>
      visualQualityStatus != null &&
      visualQualityStatus!.trim().isNotEmpty;

  bool get hasVisualQualityObservations =>
      visualQualityObservations.isNotEmpty;

  bool get hasViolation =>
      overallStatus == ComplianceStatus.fail ||
      failedChecks > 0;

  bool get needsHumanReview =>
      overallStatus == ComplianceStatus.review ||
      reviewChecks > 0;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'verifiedAt':
          verifiedAt.toIso8601String(),
      'verificationMethod':
          verificationMethod,
      'barcode': barcode,
      'productName': productName,
      'manufacturer': manufacturer,
      'countryOfOrigin': countryOfOrigin,
      'genericName': genericName,
      'netQuantity': netQuantity,
      'manufactureDate': manufactureDate,
      'bestBeforeUseBy': bestBeforeUseBy,
      'mrp': mrp,
      'consumerCare': consumerCare,
      'dimensions': dimensions,
      'unitSalePrice': unitSalePrice,
      'importer': importer,
      'ocrText': ocrText,
      'registeredProductName':
          registeredProductName,
      'barcodeMatched': barcodeMatched,
      'crossVerificationFindings':
          crossVerificationFindings,
      'checks': checks
          .map(
            (
              VerificationHistoryCheck check,
            ) =>
                check.toJson(),
          )
          .toList(),

      'visualQualityScore':
          visualQualityScore,
      'visualQualityStatus':
          visualQualityStatus,
      'visualQualityConfidence':
          visualQualityConfidence,
      'visualQualityObservations':
          visualQualityObservations,
      'visualQualityAnalyzedAt':
          visualQualityAnalyzedAt?.toIso8601String(),
      'visualQualityLimitation':
          visualQualityLimitation,

      'score': score,
      'overallStatus':
          overallStatus.name,
      'overallStatusLabel':
          overallStatusLabel,
      'riskLevel': riskLevel,
      'passedChecks': passedChecks,
      'reviewChecks': reviewChecks,
      'failedChecks': failedChecks,
    };
  }

  factory VerificationHistoryRecord.fromJson(
    Map<String, dynamic> json,
  ) {
    final Object? rawChecks =
        json['checks'];

    final List<VerificationHistoryCheck>
        checks =
        <VerificationHistoryCheck>[];

    if (rawChecks is List) {
      for (final Object? item in rawChecks) {
        if (item is Map) {
          try {
            checks.add(
              VerificationHistoryCheck.fromJson(
                Map<String, dynamic>.from(item),
              ),
            );
          } catch (_) {
            // Ignore malformed individual checks.
          }
        }
      }
    }

    final Object? rawFindings =
        json['crossVerificationFindings'];

    final List<String> findings =
        <String>[];

    if (rawFindings is List) {
      for (final Object? item in rawFindings) {
        if (item is String &&
            item.trim().isNotEmpty) {
          findings.add(item);
        }
      }
    }

    final Object? rawVisualObservations =
        json['visualQualityObservations'];

    final List<String>
        visualQualityObservations =
        <String>[];

    if (rawVisualObservations is List) {
      for (final Object? item
          in rawVisualObservations) {
        if (item is String &&
            item.trim().isNotEmpty) {
          visualQualityObservations.add(
            item,
          );
        }
      }
    }

    return VerificationHistoryRecord(
      id: _readString(
        json['id'],
        fallback: '',
      ),
      verifiedAt: _readDateTime(
        json['verifiedAt'],
      ),
      verificationMethod:
          _readString(
        json['verificationMethod'],
        fallback:
            'Product Verification',
      ),
      barcode:
          _readNullableString(
        json['barcode'],
      ),
      productName:
          _readNullableString(
        json['productName'],
      ),
      manufacturer:
          _readNullableString(
        json['manufacturer'],
      ),
      countryOfOrigin:
          _readNullableString(
        json['countryOfOrigin'],
      ),
      genericName:
          _readNullableString(
        json['genericName'],
      ),
      netQuantity:
          _readNullableString(
        json['netQuantity'],
      ),
      manufactureDate:
          _readNullableString(
        json['manufactureDate'],
      ),
      bestBeforeUseBy:
          _readNullableString(
        json['bestBeforeUseBy'],
      ),
      mrp:
          _readNullableString(
        json['mrp'],
      ),
      consumerCare:
          _readNullableString(
        json['consumerCare'],
      ),
      dimensions:
          _readNullableString(
        json['dimensions'],
      ),
      unitSalePrice:
          _readNullableString(
        json['unitSalePrice'],
      ),
      importer:
          _readNullableString(
        json['importer'],
      ),
      ocrText:
          _readNullableString(
        json['ocrText'],
      ),
      registeredProductName:
          _readNullableString(
        json['registeredProductName'],
      ),
      barcodeMatched:
          _readNullableBool(
        json['barcodeMatched'],
      ),
      crossVerificationFindings:
          List<String>.unmodifiable(
        findings,
      ),
      checks:
          List<VerificationHistoryCheck>.unmodifiable(
        checks,
      ),

      visualQualityScore:
          _readNullableDouble(
        json['visualQualityScore'],
      ),
      visualQualityStatus:
          _readNullableString(
        json['visualQualityStatus'],
      ),
      visualQualityConfidence:
          _readNullableString(
        json['visualQualityConfidence'],
      ),
      visualQualityObservations:
          List<String>.unmodifiable(
        visualQualityObservations,
      ),
      visualQualityAnalyzedAt:
          _readNullableDateTime(
        json['visualQualityAnalyzedAt'],
      ),
      visualQualityLimitation:
          _readNullableString(
        json['visualQualityLimitation'],
      ),

      score: _readInt(
        json['score'],
      ),
      overallStatus:
          _readComplianceStatus(
        json['overallStatus'],
      ),
      overallStatusLabel:
          _readString(
        json['overallStatusLabel'],
        fallback:
            'Review Recommended',
      ),
      riskLevel:
          _readString(
        json['riskLevel'],
        fallback: 'REVIEW',
      ),
      passedChecks:
          _readInt(
        json['passedChecks'],
      ),
      reviewChecks:
          _readInt(
        json['reviewChecks'],
      ),
      failedChecks:
          _readInt(
        json['failedChecks'],
      ),
    );
  }

  static String _readString(
    Object? value, {
    required String fallback,
  }) {
    if (value is String &&
        value.trim().isNotEmpty) {
      return value.trim();
    }

    return fallback;
  }

  static String? _readNullableString(
    Object? value,
  ) {
    if (value is String &&
        value.trim().isNotEmpty) {
      return value.trim();
    }

    return null;
  }

  static bool? _readNullableBool(
    Object? value,
  ) {
    if (value is bool) {
      return value;
    }

    return null;
  }

  static int _readInt(
    Object? value,
  ) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    if (value is String) {
      return int.tryParse(value) ?? 0;
    }

    return 0;
  }

  static double? _readNullableDouble(
    Object? value,
  ) {
    if (value is double) {
      return value;
    }

    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value);
    }

    return null;
  }

  static DateTime _readDateTime(
    Object? value,
  ) {
    if (value is String) {
      final DateTime? parsed =
          DateTime.tryParse(value);

      if (parsed != null) {
        return parsed;
      }
    }

    return DateTime.now();
  }

  static DateTime? _readNullableDateTime(
    Object? value,
  ) {
    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }

  static ComplianceStatus
      _readComplianceStatus(
    Object? value,
  ) {
    if (value is String) {
      for (
        final ComplianceStatus status
            in ComplianceStatus.values
      ) {
        if (status.name == value) {
          return status;
        }
      }
    }

    return ComplianceStatus.review;
  }
}

class VerificationHistoryCheck {
  const VerificationHistoryCheck({
    required this.ruleId,
    required this.title,
    required this.requirement,
    required this.status,
    required this.severity,
    this.detectedValue,
    required this.explanation,
    required this.confidence,
  });

  final String ruleId;
  final String title;
  final String requirement;

  final ComplianceStatus status;
  final ComplianceSeverity severity;

  final String? detectedValue;
  final String explanation;
  final double confidence;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'ruleId': ruleId,
      'title': title,
      'requirement': requirement,
      'status': status.name,
      'severity': severity.name,
      'detectedValue': detectedValue,
      'explanation': explanation,
      'confidence': confidence,
    };
  }

  factory VerificationHistoryCheck.fromJson(
    Map<String, dynamic> json,
  ) {
    return VerificationHistoryCheck(
      ruleId: _readString(
        json['ruleId'],
        'unknown',
      ),
      title: _readString(
        json['title'],
        'Compliance check',
      ),
      requirement: _readString(
        json['requirement'],
        '',
      ),
      status:
          _readComplianceStatus(
        json['status'],
      ),
      severity:
          _readComplianceSeverity(
        json['severity'],
      ),
      detectedValue:
          _readNullableString(
        json['detectedValue'],
      ),
      explanation:
          _readString(
        json['explanation'],
        '',
      ),
      confidence:
          _readDouble(
        json['confidence'],
      ),
    );
  }

  static String _readString(
    Object? value,
    String fallback,
  ) {
    if (value is String &&
        value.trim().isNotEmpty) {
      return value.trim();
    }

    return fallback;
  }

  static String? _readNullableString(
    Object? value,
  ) {
    if (value is String &&
        value.trim().isNotEmpty) {
      return value.trim();
    }

    return null;
  }

  static double _readDouble(
    Object? value,
  ) {
    if (value is double) {
      return value;
    }

    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value) ?? 0;
    }

    return 0;
  }

  static ComplianceStatus
      _readComplianceStatus(
    Object? value,
  ) {
    if (value is String) {
      for (
        final ComplianceStatus status
            in ComplianceStatus.values
      ) {
        if (status.name == value) {
          return status;
        }
      }
    }

    return ComplianceStatus.review;
  }

  static ComplianceSeverity
      _readComplianceSeverity(
    Object? value,
  ) {
    if (value is String) {
      for (
        final ComplianceSeverity severity
            in ComplianceSeverity.values
      ) {
        if (severity.name == value) {
          return severity;
        }
      }
    }

    return ComplianceSeverity.warning;
  }
}