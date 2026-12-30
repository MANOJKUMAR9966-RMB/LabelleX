enum ComplianceStatus {
  pass,
  fail,
  review,
  notApplicable,
}

enum ComplianceSeverity {
  info,
  warning,
  violation,
}

class ComplianceCheck {
  final String ruleId;
  final String title;
  final String requirement;
  final ComplianceStatus status;
  final ComplianceSeverity severity;
  final String? detectedValue;
  final String explanation;
  final double confidence;

  const ComplianceCheck({
    required this.ruleId,
    required this.title,
    required this.requirement,
    required this.status,
    required this.severity,
    required this.detectedValue,
    required this.explanation,
    required this.confidence,
  });

  bool get passed => status == ComplianceStatus.pass;

  bool get failed => status == ComplianceStatus.fail;

  bool get needsReview => status == ComplianceStatus.review;

  bool get isNotApplicable =>
      status == ComplianceStatus.notApplicable;
}

class ComplianceResult {
  final List<ComplianceCheck> checks;
  final String? barcode;
  final String? productName;
  final String? registeredProductName;
  final bool? barcodeMatched;
  final List<String> crossVerificationFindings;
  final int score;

  const ComplianceResult({
    required this.checks,
    this.barcode,
    this.productName,
    this.registeredProductName,
    this.barcodeMatched,
    this.crossVerificationFindings = const [],
    required this.score,
  });

  int get passedCount => checks
      .where(
        (ComplianceCheck check) =>
            check.status == ComplianceStatus.pass,
      )
      .length;

  int get failedCount => checks
      .where(
        (ComplianceCheck check) =>
            check.status == ComplianceStatus.fail,
      )
      .length;

  int get reviewCount => checks
      .where(
        (ComplianceCheck check) =>
            check.status == ComplianceStatus.review,
      )
      .length;

  int get notApplicableCount => checks
      .where(
        (ComplianceCheck check) =>
            check.status == ComplianceStatus.notApplicable,
      )
      .length;

  int get passedChecks => passedCount;

  int get failedChecks => failedCount;

  int get reviewChecks => reviewCount;

  int get compliancePercentage => score.clamp(0, 100);

  ComplianceStatus get overallStatus {
    if (failedCount > 0) {
      return ComplianceStatus.fail;
    }

    if (reviewCount > 0 ||
        crossVerificationFindings.isNotEmpty) {
      return ComplianceStatus.review;
    }

    if (passedCount == 0 &&
        notApplicableCount == checks.length) {
      return ComplianceStatus.notApplicable;
    }

    return ComplianceStatus.pass;
  }

  String get overallStatusLabel {
    switch (overallStatus) {
      case ComplianceStatus.pass:
        return 'COMPLIANT';

      case ComplianceStatus.fail:
        return 'NON-COMPLIANT';

      case ComplianceStatus.review:
        return 'REVIEW NEEDED';

      case ComplianceStatus.notApplicable:
        return 'NOT APPLICABLE';
    }
  }

  bool get hasViolation => failedCount > 0;

  bool get needsHumanReview =>
      reviewCount > 0 ||
      crossVerificationFindings.isNotEmpty;

  String get riskLevel {
    if (failedCount >= 3) {
      return 'HIGH RISK';
    }

    if (failedCount > 0) {
      return 'ACTION REQUIRED';
    }

    if (reviewCount >= 3 ||
        crossVerificationFindings.isNotEmpty) {
      return 'REVIEW';
    }

    return 'LOW RISK';
  }

  String get statusLabel {
    if (failedCount > 0) {
      return 'NON-COMPLIANT';
    }

    if (reviewCount > 0 ||
        crossVerificationFindings.isNotEmpty) {
      return 'REVIEW NEEDED';
    }

    return 'COMPLIANT';
  }
}