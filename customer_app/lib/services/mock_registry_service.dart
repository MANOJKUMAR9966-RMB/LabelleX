class RegistryProduct {
  final String barcode;
  final String productName;
  final String manufacturer;
  final String genericName;
  final String netQuantity;
  final String countryOfOrigin;
  final double mrp;

  const RegistryProduct({
    required this.barcode,
    required this.productName,
    required this.manufacturer,
    required this.genericName,
    required this.netQuantity,
    required this.countryOfOrigin,
    required this.mrp,
  });
}

class MockRegistryService {
  const MockRegistryService._();

  static const List<RegistryProduct> _products = <RegistryProduct>[
    RegistryProduct(
      barcode: '8901234567890',
      productName: 'Premium Biscuit Pack',
      manufacturer: 'Metrify Foods',
      genericName: 'Biscuits',
      netQuantity: '100 g',
      countryOfOrigin: 'India',
      mrp: 50.0,
    ),
    RegistryProduct(
      barcode: '8901030896421',
      productName: 'Chocolate Biscuit',
      manufacturer: 'Demo Foods',
      genericName: 'Chocolate Biscuits',
      netQuantity: '100 g',
      countryOfOrigin: 'India',
      mrp: 40.0,
    ),
    RegistryProduct(
      barcode: '8901234567891',
      productName: 'Premium Rice Pack',
      manufacturer: 'Metrify Foods',
      genericName: 'Rice',
      netQuantity: '1 kg',
      countryOfOrigin: 'India',
      mrp: 85.0,
    ),
    RegistryProduct(
      barcode: '8901234567892',
      productName: 'Pure Wheat Flour',
      manufacturer: 'Metrify Foods',
      genericName: 'Wheat Flour',
      netQuantity: '1 kg',
      countryOfOrigin: 'India',
      mrp: 62.0,
    ),
    RegistryProduct(
      barcode: '8901234567893',
      productName: 'Salted Peanuts',
      manufacturer: 'Demo Foods',
      genericName: 'Salted Peanuts',
      netQuantity: '100 g',
      countryOfOrigin: 'India',
      mrp: 35.0,
    ),
    RegistryProduct(
      barcode: '8901234567894',
      productName: 'Badam Drink Mix',
      manufacturer: 'Metrify Beverages',
      genericName: 'Almond Drink Mix',
      netQuantity: '500 g',
      countryOfOrigin: 'India',
      mrp: 500.0,
    ),
    RegistryProduct(
      barcode: '8901234567895',
      productName: 'Herbal Shampoo',
      manufacturer: 'Metrify Care',
      genericName: 'Shampoo',
      netQuantity: '200 mL',
      countryOfOrigin: 'India',
      mrp: 180.0,
    ),
    RegistryProduct(
      barcode: '8901234567896',
      productName: 'Bath Soap',
      manufacturer: 'Metrify Care',
      genericName: 'Bathing Soap',
      netQuantity: '100 g',
      countryOfOrigin: 'India',
      mrp: 45.0,
    ),
  ];

  static RegistryProduct? lookup(String? barcode) {
    final String normalizedBarcode = _normalizeBarcode(barcode);

    if (normalizedBarcode.isEmpty) {
      return null;
    }

    for (final RegistryProduct product in _products) {
      if (product.barcode == normalizedBarcode) {
        return product;
      }
    }

    return null;
  }

  static List<RegistryProduct> get allProducts {
    return List<RegistryProduct>.unmodifiable(_products);
  }

  static bool contains(String? barcode) {
    return lookup(barcode) != null;
  }

  static String? productNameFor(String? barcode) {
    return lookup(barcode)?.productName;
  }

  static String? manufacturerFor(String? barcode) {
    return lookup(barcode)?.manufacturer;
  }

  static String? genericNameFor(String? barcode) {
    return lookup(barcode)?.genericName;
  }

  static String? quantityFor(String? barcode) {
    return lookup(barcode)?.netQuantity;
  }

  static String? countryOfOriginFor(String? barcode) {
    return lookup(barcode)?.countryOfOrigin;
  }

  static double? mrpFor(String? barcode) {
    return lookup(barcode)?.mrp;
  }

  static String _normalizeBarcode(String? barcode) {
    if (barcode == null) {
      return '';
    }

    return barcode
        .trim()
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll(RegExp(r'[^0-9A-Za-z]'), '');
  }
}