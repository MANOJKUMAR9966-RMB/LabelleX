import '../models/compliance_result.dart';

class PackagedCommodityRule {
  final String id;
  final String title;
  final String requirement;
  final String legalReference;
  final bool generallyRequired;
  final bool conditional;

  const PackagedCommodityRule({
    required this.id,
    required this.title,
    required this.requirement,
    required this.legalReference,
    required this.generallyRequired,
    required this.conditional,
  });
}

class PackagedCommodityRules {
  const PackagedCommodityRules._();

  static const String manufacturer = 'manufacturer';
  static const String countryOfOrigin = 'country_of_origin';
  static const String genericName = 'generic_name';
  static const String netQuantity = 'net_quantity';
  static const String manufactureDate = 'manufacture_date';
  static const String bestBeforeUseBy = 'best_before_use_by';
  static const String mrp = 'mrp';
  static const String consumerCare = 'consumer_care';
  static const String dimensions = 'dimensions';
  static const String unitSalePrice = 'unit_sale_price';
  static const String legibility = 'legibility';
  static const String principalDisplayPanel = 'principal_display_panel';

  static const PackagedCommodityRule manufacturerRule =
      PackagedCommodityRule(
    id: manufacturer,
    title: 'Manufacturer / Packer / Importer',
    requirement:
        'The package should identify the manufacturer, packer or importer '
        'and provide the applicable identifying information.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: true,
    conditional: false,
  );

  static const PackagedCommodityRule countryOfOriginRule =
      PackagedCommodityRule(
    id: countryOfOrigin,
    title: 'Country of Origin',
    requirement:
        'Country of origin should be declared where the applicable '
        'packaged commodity is imported.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: false,
    conditional: true,
  );

  static const PackagedCommodityRule genericNameRule =
      PackagedCommodityRule(
    id: genericName,
    title: 'Common / Generic Name',
    requirement:
        'The package should identify the common or generic name of the '
        'commodity in the applicable declaration area.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: true,
    conditional: false,
  );

  static const PackagedCommodityRule netQuantityRule =
      PackagedCommodityRule(
    id: netQuantity,
    title: 'Net Quantity',
    requirement:
        'The package should declare the net quantity of the commodity '
        'using the applicable metric unit.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: true,
    conditional: false,
  );

  static const PackagedCommodityRule manufactureDateRule =
      PackagedCommodityRule(
    id: manufactureDate,
    title: 'Manufacture / Packing / Import Date',
    requirement:
        'The applicable month and year information for manufacture, '
        'packing or import should be declared.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: true,
    conditional: false,
  );

  static const PackagedCommodityRule bestBeforeUseByRule =
      PackagedCommodityRule(
    id: bestBeforeUseBy,
    title: 'Best Before / Use By',
    requirement:
        'Best-before, use-by or expiry information should be declared '
        'where applicable to the commodity.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: false,
    conditional: true,
  );

  static const PackagedCommodityRule mrpRule =
      PackagedCommodityRule(
    id: mrp,
    title: 'Maximum Retail Price (MRP)',
    requirement:
        'The package should carry the applicable Maximum Retail Price '
        'declaration.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: true,
    conditional: false,
  );

  static const PackagedCommodityRule consumerCareRule =
      PackagedCommodityRule(
    id: consumerCare,
    title: 'Consumer Care Details',
    requirement:
        'Consumer care or grievance-contact information should be '
        'provided as applicable.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: true,
    conditional: false,
  );

  static const PackagedCommodityRule dimensionsRule =
      PackagedCommodityRule(
    id: dimensions,
    title: 'Dimensions',
    requirement:
        'Applicable declaration information relating to dimensions '
        'should be provided where required for the commodity.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: false,
    conditional: true,
  );

  static const PackagedCommodityRule unitSalePriceRule =
      PackagedCommodityRule(
    id: unitSalePrice,
    title: 'Unit Sale Price',
    requirement:
        'Applicable unit-sale-price information should be declared '
        'where required for the commodity.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: false,
    conditional: true,
  );

  static const PackagedCommodityRule legibilityRule =
      PackagedCommodityRule(
    id: legibility,
    title: 'Legibility',
    requirement:
        'Mandatory declarations should be clear, readable and capable '
        'of being reasonably identified from the package.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: true,
    conditional: false,
  );

  static const PackagedCommodityRule principalDisplayPanelRule =
      PackagedCommodityRule(
    id: principalDisplayPanel,
    title: 'Principal Display Panel',
    requirement:
        'Applicable declarations should be presented in the prescribed '
        'manner and display area for the packaged commodity.',
    legalReference:
        'Legal Metrology (Packaged Commodities) Rules, 2011',
    generallyRequired: true,
    conditional: false,
  );

  static const List<PackagedCommodityRule> rules =
      <PackagedCommodityRule>[
    manufacturerRule,
    countryOfOriginRule,
    genericNameRule,
    netQuantityRule,
    manufactureDateRule,
    bestBeforeUseByRule,
    mrpRule,
    consumerCareRule,
    dimensionsRule,
    unitSalePriceRule,
    legibilityRule,
    principalDisplayPanelRule,
  ];

  static PackagedCommodityRule? findById(String id) {
    final String normalizedId = id.trim().toLowerCase();

    for (final PackagedCommodityRule rule in rules) {
      if (rule.id.toLowerCase() == normalizedId) {
        return rule;
      }
    }

    return null;
  }

  static ComplianceCheck checkPresence({
    required PackagedCommodityRule rule,
    required String? detectedValue,
  }) {
    final String cleanedValue = _clean(detectedValue);

    if (cleanedValue.isNotEmpty) {
      return ComplianceCheck(
        ruleId: rule.id,
        title: rule.title,
        requirement: rule.requirement,
        status: ComplianceStatus.pass,
        severity: ComplianceSeverity.info,
        detectedValue: cleanedValue,
        explanation:
            'A readable declaration value was detected by the current '
            'automated extraction pipeline. Final legal verification may '
            'still require visual or contextual inspection.',
        confidence: 0.90,
      );
    }

    return ComplianceCheck(
      ruleId: rule.id,
      title: rule.title,
      requirement: rule.requirement,
      status: ComplianceStatus.review,
      severity: ComplianceSeverity.warning,
      detectedValue: null,
      explanation:
          'The current OCR/declaration extraction did not identify a '
          'usable value for this requirement. This is a review finding '
          'and does not by itself prove that the declaration is legally '
          'absent from the package.',
      confidence: 0.65,
    );
  }

  static ComplianceCheck conditionalCheck({
    required PackagedCommodityRule rule,
    required bool? applicable,
    required String? detectedValue,
  }) {
    if (applicable == false) {
      return ComplianceCheck(
        ruleId: rule.id,
        title: rule.title,
        requirement: rule.requirement,
        status: ComplianceStatus.notApplicable,
        severity: ComplianceSeverity.info,
        detectedValue: null,
        explanation:
            'This requirement has been explicitly marked as not '
            'applicable for the current product context.',
        confidence: 0.95,
      );
    }

    if (applicable == null) {
      final String cleanedValue = _clean(detectedValue);

      if (cleanedValue.isNotEmpty) {
        return ComplianceCheck(
          ruleId: rule.id,
          title: rule.title,
          requirement: rule.requirement,
          status: ComplianceStatus.review,
          severity: ComplianceSeverity.warning,
          detectedValue: cleanedValue,
          explanation:
              'A related declaration was detected, but the applicability '
              'of this conditional requirement has not been established '
              'from the available product context.',
          confidence: 0.72,
        );
      }

      return ComplianceCheck(
        ruleId: rule.id,
        title: rule.title,
        requirement: rule.requirement,
        status: ComplianceStatus.review,
        severity: ComplianceSeverity.warning,
        detectedValue: null,
        explanation:
            'The system could not determine whether this conditional '
            'requirement applies to the product from the available '
            'information.',
        confidence: 0.55,
      );
    }

    final String cleanedValue = _clean(detectedValue);

    if (cleanedValue.isNotEmpty) {
      return ComplianceCheck(
        ruleId: rule.id,
        title: rule.title,
        requirement: rule.requirement,
        status: ComplianceStatus.pass,
        severity: ComplianceSeverity.info,
        detectedValue: cleanedValue,
        explanation:
            'The requirement has been marked applicable and a usable '
            'declaration value was detected.',
        confidence: 0.90,
      );
    }

    return ComplianceCheck(
      ruleId: rule.id,
      title: rule.title,
      requirement: rule.requirement,
      status: ComplianceStatus.review,
      severity: ComplianceSeverity.warning,
      detectedValue: null,
      explanation:
          'The requirement has been marked applicable, but the current '
          'OCR/declaration extraction did not identify a usable value. '
          'Visual inspection is required before treating this as a '
          'confirmed legal violation.',
      confidence: 0.65,
    );
  }

  static String _clean(String? value) {
    if (value == null) {
      return '';
    }

    return value
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}