class SemanticLabelParser {
  const SemanticLabelParser._();

  static bool isJunkOrTechnicalLine(String line) {
    final lower = line.toLowerCase().trim();
    if (lower.length < 3) return true;

    if (lower.startsWith('lic') ||
        lower.contains('lic. no') ||
        lower.contains('10012') ||
        lower.contains('fssai') ||
        lower.contains('bhel') ||
        lower.contains('dist-') ||
        lower.contains('zone') ||
        lower.contains('sangareddy') ||
        lower.contains('visakhapatnam') ||
        lower.contains('sug') ||
        lower.contains('energy') ||
        lower.contains('protein') ||
        lower.contains('cholest') ||
        lower.contains('thelester') ||
        lower.contains('fat') ||
        lower.contains('scdd') ||
        lower.contains('pscke') ||
        lower.contains('sodium') ||
        lower.contains('approx') ||
        lower.contains('serving')) {
      return true;
    }
    return false;
  }

  /// Intelligently resolves the true product brand name from OCR text
  static String? extractSemanticBrandName(String? rawOcr) {
    if (rawOcr == null || rawOcr.trim().isEmpty) return null;
    final String lower = rawOcr.toLowerCase();

    // Visakha Dairy
    if (lower.contains('visakha') ||
        lower.contains('visakhapatnam') ||
        lower.contains('milk products')) {
      if (lower.contains('toned')) return 'Visakha Dairy Pasteurised Toned Milk';
      if (lower.contains('standard')) return 'Visakha Dairy Standardised Milk';
      if (lower.contains('full cream')) return 'Visakha Dairy Full Cream Milk';
      if (lower.contains('curd')) return 'Visakha Dairy Trupthi Curd';
      return 'Visakha Dairy Pasteurised Milk';
    }

    // Sunfeast / ITC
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
    if (lower.contains('parle-g') || (lower.contains('parle') && lower.contains('gluco'))) {
      return 'Parle-G Gluco Biscuits';
    }

    // Britannia
    if (lower.contains('good day')) return 'Britannia Good Day Cookies';
    if (lower.contains('britannia')) return 'Britannia Bakery Product';

    // Amul
    if (lower.contains('amul') && lower.contains('taaza')) return 'Amul Taaza Toned Milk';
    if (lower.contains('amul')) return 'Amul Dairy Product';

    // Maggi & Lay's
    if (lower.contains('maggi')) return 'Maggi 2-Minute Noodles';
    if (lower.contains('lays') || lower.contains("lay's")) return "Lay's Potato Chips";

    // Cleanest non-technical line fallback
    final lines = rawOcr
        .split('\n')
        .map((l) => l.trim())
        .where((l) =>
            l.length > 3 &&
            !l.contains(':') &&
            !l.contains('1800-') &&
            !isJunkOrTechnicalLine(l))
        .toList();

    if (lines.isNotEmpty) {
      return lines.first;
    }

    return null;
  }
}