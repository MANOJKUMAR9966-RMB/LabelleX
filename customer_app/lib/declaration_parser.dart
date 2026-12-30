class ProductDeclarations {
  const ProductDeclarations({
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
    required this.rawText,
  });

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
  final String rawText;

  String? get manufacturerAddress => manufacturer;

  String? get commonOrGenericName => genericName;

  String? get packedDate => manufactureDate;

  String? get bestBefore => bestBeforeUseBy;
}

class DeclarationParser {
  const DeclarationParser();

  static ProductDeclarations parse({
    required String ocrText,
    String? barcode,
  }) {
    const DeclarationParser parser = DeclarationParser();

    return parser._parse(
      ocrText: ocrText,
      barcode: barcode,
    );
  }

  ProductDeclarations _parse({
    required String ocrText,
    String? barcode,
  }) {
    final String normalizedText = _normalizeFullText(ocrText);

    if (normalizedText.isEmpty) {
      return const ProductDeclarations(
        rawText: '',
      );
    }

    final List<String> lines = _prepareLines(normalizedText);

    final String? genericName = _extractGenericName(lines);

    final String? manufacturer = _extractManufacturer(lines);

    final String? countryOfOrigin = _extractCountryOfOrigin(lines);

    final String? netQuantity = _extractNetQuantity(lines);

    final String? manufactureDate = _extractManufactureDate(lines);

    final String? bestBeforeUseBy = _extractBestBeforeUseBy(lines);

    final String? mrp = _extractMrp(lines);

    final String? consumerCare = _extractConsumerCare(lines);

    final String? dimensions = _extractDimensions(lines);

    final String? unitSalePrice = _extractUnitSalePrice(lines);

    final String? importer = _extractImporter(lines);

    final String? productName = _extractProductName(
      lines,
      genericName: genericName,
      manufacturer: manufacturer,
      barcode: barcode,
    );

    return ProductDeclarations(
      productName: productName,
      manufacturer: manufacturer,
      countryOfOrigin: countryOfOrigin,
      genericName: genericName,
      netQuantity: netQuantity,
      manufactureDate: manufactureDate,
      bestBeforeUseBy: bestBeforeUseBy,
      mrp: mrp,
      consumerCare: consumerCare,
      dimensions: dimensions,
      unitSalePrice: unitSalePrice,
      importer: importer,
      rawText: normalizedText,
    );
  }

  String _normalizeFullText(String value) {
    return value
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\u00A0', ' ')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  List<String> _prepareLines(String text) {
    final List<String> lines = <String>[];

    for (final String rawLine in text.split('\n')) {
      final String line = rawLine.replaceAll(RegExp(r'\s+'), ' ').trim();

      if (line.isEmpty) {
        continue;
      }

      lines.add(line);
    }

    return lines;
  }

  String? _extractGenericName(
    List<String> lines,
  ) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'^(?:common\s*(?:or|and)\s*)?generic\s*name\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^common\s*name\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^generic\s*name\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^common\s*(?:or|and)\s*generic\s*name\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^product\s*type\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in patterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String value = _cleanExtractedValue(match.group(1));

        if (_isUsefulDeclarationValue(value)) {
          return value;
        }
      }
    }

    return null;
  }

  String? _extractManufacturer(
    List<String> lines,
  ) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'^(?:manufactured\s+by|manufactured\s*&\s*packed\s+by|manufactured\s+and\s+packed\s+by|mfd\.?\s*by|mfg\.?\s*by|marketed\s+by)\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^manufacturer\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^manufactured\s+at\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^manufactured\s*&\s*marketed\s+by\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in patterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String value = _cleanExtractedValue(match.group(1));

        if (_isUsefulOrganizationValue(value)) {
          return value;
        }
      }
    }

    for (final String line in lines) {
      final String lower = line.toLowerCase();

      if (!_looksLikeOrganization(line)) {
        continue;
      }

      if (_looksLikeAddress(line) || _looksLikeImporter(line)) {
        continue;
      }

      return _cleanExtractedValue(line);
    }

    return null;
  }

  String? _extractCountryOfOrigin(
    List<String> lines,
  ) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'^country\s+of\s+origin\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^country\s+of\s+origin\s*[:\-]?\s*[-–]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^(?:made|manufactured)\s+in\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^origin\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in patterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String value = _cleanExtractedValue(match.group(1));

        if (_isUsefulDeclarationValue(value)) {
          return value;
        }
      }
    }

    for (final String line in lines) {
      if (line.toLowerCase().contains('india')) {
        return 'India';
      }
    }

    return null;
  }

  String? _extractNetQuantity(
    List<String> lines,
  ) {
    final List<RegExp> labeledPatterns = <RegExp>[
      RegExp(
        r'^(?:net\s*(?:quantity|qty|wt|weight)|quantity|net)\s*[:\-]?\s*([0-9]+(?:[.,][0-9]+)?)\s*(kg|g|gm|grams?|mg|l|ltr|litres?|liters?|ml|millilit(?:re|er)s?)\b',
        caseSensitive: false,
      ),
      RegExp(
        r'^(?:net\s*(?:quantity|qty|wt|weight))\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in labeledPatterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        if (match.groupCount >= 2 &&
            match.group(1) != null &&
            match.group(2) != null) {
          return _normalizeQuantity(
            match.group(1)!,
            match.group(2)!,
          );
        }

        final String value = _cleanExtractedValue(match.group(1));

        final String? quantity = _findQuantity(value);

        if (quantity != null) {
          return quantity;
        }
      }
    }

    for (final String line in lines) {
      final String? quantity = _findQuantity(line);
      if (quantity != null) {
        return quantity;
      }
    }

    return null;
  }

  String? _extractManufactureDate(
    List<String> lines,
  ) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'^(?:mfg|mfd|manufactur(?:ed|ing)|manufacture|date\s+of\s+manufacture|dom)\s*(?:date)?\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
      RegExp(
        r'^(?:packed|packing|pkd|date\s+of\s+packing)\s*(?:date)?\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in patterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String value = _cleanExtractedValue(match.group(1));

        final String? date = _findDate(value);

        if (date != null) {
          return date;
        }

        if (_isUsefulDeclarationValue(value)) {
          return value;
        }
      }
    }

    return null;
  }

  String? _extractBestBeforeUseBy(
    List<String> lines,
  ) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'^(?:best\s*before|best\s*by|use\s*by|expiry|exp(?:iry)?\.?)\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in patterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String value = _cleanExtractedValue(match.group(1));

        if (_isUsefulDeclarationValue(value)) {
          return value;
        }
      }
    }

    return null;
  }

  String? _extractMrp(
    List<String> lines,
  ) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'^(?:m\.?\s*r\.?\s*p\.?|mrp|maximum\s+retail\s+price)\s*[:\-]?\s*(?:rs\.?|inr|₹)?\s*([0-9]+(?:[.,][0-9]{1,2})?)',
        caseSensitive: false,
      ),
      RegExp(
        r'(?:m\.?\s*r\.?\s*p\.?|mrp|maximum\s+retail\s+price)\s*[:\-]?\s*(?:rs\.?|inr|₹)?\s*([0-9]+(?:[.,][0-9]{1,2})?)',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in patterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String value = match.group(1)?.trim() ?? '';

        if (value.isNotEmpty) {
          return '₹$value';
        }
      }
    }

    return null;
  }

  String? _extractConsumerCare(
    List<String> lines,
  ) {
    final List<RegExp> labelPatterns = <RegExp>[
      RegExp(
        r'^(?:consumer\s+care|customer\s+care|consumer\s+complaints?|customer\s+service|care\s+line|helpline|toll\s*free)\s*[:\-]?\s*(.*)$',
        caseSensitive: false,
      ),
    ];

    for (int index = 0; index < lines.length; index++) {
      final String line = lines[index];

      for (final RegExp pattern in labelPatterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String sameLine = _cleanExtractedValue(match.group(1));

        if (_containsContactInformation(sameLine)) {
          return sameLine;
        }

        if (index + 1 < lines.length) {
          final String nextLine = _cleanExtractedValue(
            lines[index + 1],
          );

          if (_containsContactInformation(nextLine)) {
            return nextLine;
          }
        }
      }
    }

    for (final String line in lines) {
      if (_containsContactInformation(line)) {
        return line;
      }
    }

    return null;
  }

  String? _extractDimensions(
    List<String> lines,
  ) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'^(?:dimensions?|size)\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in patterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String value = _cleanExtractedValue(match.group(1));

        if (_isUsefulDeclarationValue(value)) {
          return value;
        }
      }
    }

    return null;
  }

  String? _extractUnitSalePrice(
    List<String> lines,
  ) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'^(?:unit\s+sale\s+price|unit\s+price)\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in patterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String value = _cleanExtractedValue(match.group(1));

        if (_isUsefulDeclarationValue(value)) {
          return value;
        }
      }
    }

    return null;
  }

  String? _extractImporter(
    List<String> lines,
  ) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'^(?:imported\s+by|importer)\s*[:\-]?\s*(.+)$',
        caseSensitive: false,
      ),
    ];

    for (final String line in lines) {
      for (final RegExp pattern in patterns) {
        final RegExpMatch? match = pattern.firstMatch(line);

        if (match == null) {
          continue;
        }

        final String value = _cleanExtractedValue(match.group(1));

        if (_isUsefulOrganizationValue(value)) {
          return value;
        }
      }
    }

    return null;
  }

  String? _extractProductName(
    List<String> lines, {
    String? genericName,
    String? manufacturer,
    String? barcode,
  }) {
    if (_isUsefulProductName(genericName)) {
      return genericName;
    }
    return null;
  }

  String _cleanExtractedValue(
    String? value,
  ) {
    if (value == null) {
      return '';
    }

    return value
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(
          RegExp(r'^[\s:;\-]+'),
          '',
        )
        .replaceFirst(
          RegExp(r'[\s;]+$'),
          '',
        )
        .trim();
  }

  bool _isUsefulDeclarationValue(
    String value,
  ) {
    if (value.isEmpty || value.length < 2) {
      return false;
    }

    if (_looksLikeGarbage(value)) {
      return false;
    }

    return true;
  }

  bool _isUsefulOrganizationValue(
    String value,
  ) {
    if (!_isUsefulDeclarationValue(value)) {
      return false;
    }

    if (_looksLikeAddress(value)) {
      return false;
    }

    return true;
  }

  bool _isUsefulProductName(String? value) {
    if (value == null) {
      return false;
    }

    final String cleaned = _cleanExtractedValue(value);

    if (cleaned.length < 2) {
      return false;
    }

    return true;
  }

  bool _looksLikeOrganization(String value) {
    final String lower = value.toLowerCase();

    final List<String> markers = <String>[
      'pvt',
      'private',
      'ltd',
      'limited',
      'industries',
      'foods',
      'food',
      'beverages',
      'products',
      'enterprises',
      'company',
      'co.',
      'corporation',
      'producers',
    ];

    return markers.any(lower.contains);
  }

  bool _looksLikeAddress(String value) {
    final String lower = value.toLowerCase();

    final List<String> markers = <String>[
      'road',
      'street',
      'nagar',
      'colony',
      'district',
      'dist.',
      'pincode',
      'village',
      'mandal',
    ];

    return markers.any(lower.contains);
  }

  bool _looksLikeImporter(String value) {
    final String lower = value.toLowerCase();
    return lower.contains('imported by') || lower.contains('importer');
  }

  bool _containsContactInformation(String value) {
    final bool hasPhone = RegExp(
      r'(?:\+?91[\s\-]?)?[6-9]\d{9}',
    ).hasMatch(value);

    final bool hasEmail = RegExp(
      r'\b[A-Z0-9._%+\-]+@[A-Z0-9.\-]+\.[A-Z]{2,}\b',
      caseSensitive: false,
    ).hasMatch(value);

    final String lower = value.toLowerCase();

    return hasPhone ||
        hasEmail ||
        lower.contains('toll free') ||
        lower.contains('helpline') ||
        lower.contains('0891-');
  }

  bool _looksLikeGarbage(String value) {
    if (value.length < 2) {
      return true;
    }

    final int letters = RegExp(r'[A-Za-z]').allMatches(value).length;
    final int digits = RegExp(r'\d').allMatches(value).length;
    final int total = value.replaceAll(RegExp(r'\s'), '').length;

    if (total == 0) {
      return true;
    }

    return (letters + digits) / total < 0.35;
  }

  String? _findQuantity(String value) {
    final RegExpMatch? match = RegExp(
      r'([0-9]+(?:[.,][0-9]+)?)\s*(kg|g|gm|grams?|mg|l|ltr|litres?|liters?|ml|millilit(?:re|er)s?)\b',
      caseSensitive: false,
    ).firstMatch(value);

    if (match == null) {
      return null;
    }

    return _normalizeQuantity(
      match.group(1)!,
      match.group(2)!,
    );
  }

  String _normalizeQuantity(
    String number,
    String unit,
  ) {
    final String normalizedUnit = unit.toLowerCase();
    String finalUnit;

    if (normalizedUnit == 'kg') {
      finalUnit = 'kg';
    } else if (normalizedUnit == 'mg') {
      finalUnit = 'mg';
    } else if (normalizedUnit == 'l' ||
        normalizedUnit == 'ltr' ||
        normalizedUnit.startsWith('lit')) {
      finalUnit = 'L';
    } else if (normalizedUnit == 'ml' ||
        normalizedUnit.startsWith('millilit')) {
      finalUnit = 'mL';
    } else {
      finalUnit = 'g';
    }

    return '${number.trim()} $finalUnit';
  }

  String? _findDate(String value) {
    final List<RegExp> patterns = <RegExp>[
      RegExp(r'\b\d{1,2}[\/\-.]\d{1,2}[\/\-.]\d{2,4}\b'),
      RegExp(r'\b\d{1,2}[\/\-.]\d{2,4}\b'),
    ];

    for (final RegExp pattern in patterns) {
      final RegExpMatch? match = pattern.firstMatch(value);

      if (match != null) {
        return match.group(0);
      }
    }

    return null;
  }
}