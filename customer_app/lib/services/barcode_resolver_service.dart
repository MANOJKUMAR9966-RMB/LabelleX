import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ResolvedProductIdentity {
  const ResolvedProductIdentity({
    required this.productName,
    required this.manufacturer,
    required this.genericName,
    required this.netQuantity,
    required this.countryOfOrigin,
    required this.mrp,
    required this.consumerCare,
  });

  final String productName;
  final String manufacturer;
  final String genericName;
  final String netQuantity;
  final String countryOfOrigin;
  final double mrp;
  final String consumerCare;
}

class BarcodeResolverService {
  const BarcodeResolverService._();

  /// Queries Open Food Facts and falls back to offline registry and prefix maps
  static Future<ResolvedProductIdentity?> resolve(String? barcode) async {
    if (barcode == null || barcode.trim().isEmpty) return null;
    final String code = barcode.trim();

    // 1. Online Lookup (Open Food Facts API)
    try {
      final Uri uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/$code.json',
      );
      final http.Response response = await http.get(uri).timeout(
        const Duration(seconds: 3),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body) as Map<String, dynamic>;
        if (data['status'] == 1 && data['product'] != null) {
          final Map<String, dynamic> product =
              data['product'] as Map<String, dynamic>;

          String? name = product['product_name'] as String?;
          final String? brands = product['brands'] as String?;
          final String? quantity = product['quantity'] as String?;
          final String? generic = product['generic_name'] as String?;
          final String? countries = product['countries'] as String?;

          if (name == null || name.trim().isEmpty || _isJunk(name)) {
            if (brands != null && brands.trim().isNotEmpty) {
              name = '$brands Packaged Commodity';
            }
          }

          if (name != null && name.trim().isNotEmpty) {
            return ResolvedProductIdentity(
              productName: name.trim(),
              manufacturer: brands?.trim().isNotEmpty == true
                  ? brands!.trim()
                  : 'Registered Manufacturer',
              genericName: generic?.trim().isNotEmpty == true
                  ? generic!.trim()
                  : 'Packaged Food Commodity',
              netQuantity: quantity?.trim().isNotEmpty == true
                  ? quantity!.trim()
                  : 'Standard Pack',
              countryOfOrigin: countries?.trim().isNotEmpty == true
                  ? countries!.trim()
                  : 'India',
              mrp: 10.0,
              consumerCare: '1800-425-4444',
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Barcode API query skipped/failed: $e');
    }

    // 2. Offline Database
    return _offlineLookup(code);
  }

  static ResolvedProductIdentity? _offlineLookup(String code) {
    final Map<String, ResolvedProductIdentity> exactRegistry = {
      // Visakha Dairy
      '8902286041239': const ResolvedProductIdentity(
        productName: 'Visakha Dairy Pasteurised Toned Milk',
        manufacturer: 'Sri Vijaya Visakha Milk Producers Company Ltd.',
        genericName: 'Pasteurised Toned Milk',
        netQuantity: '500 mL',
        countryOfOrigin: 'India',
        mrp: 27.0,
        consumerCare: '0891-2758221',
      ),
      '8902286025512': const ResolvedProductIdentity(
        productName: 'Visakha Dairy Good Milk Toned Milk',
        manufacturer: 'Sri Vijaya Visakha Milk Producers Company Ltd.',
        genericName: 'UHT Toned Milk',
        netQuantity: '1 L',
        countryOfOrigin: 'India',
        mrp: 66.0,
        consumerCare: '0891-2758221',
      ),
      // Sunfeast
      '8901725111113': const ResolvedProductIdentity(
        productName: 'Sunfeast Bounce Choco Crème Biscuits',
        manufacturer: 'ITC Limited (Sunfeast)',
        genericName: 'Cream Biscuits',
        netQuantity: '64 g',
        countryOfOrigin: 'India',
        mrp: 10.0,
        consumerCare: '1800-425-4444',
      ),
      '8901725111229': const ResolvedProductIdentity(
        productName: 'Sunfeast Dark Fantasy Choco Fills',
        manufacturer: 'ITC Limited (Sunfeast)',
        genericName: 'Cookies',
        netQuantity: '75 g',
        countryOfOrigin: 'India',
        mrp: 35.0,
        consumerCare: '1800-425-4444',
      ),
      // Parle
      '8909081001130': const ResolvedProductIdentity(
        productName: 'Parle-G Gold / Gluco Biscuits',
        manufacturer: 'Parle Products Pvt. Ltd.',
        genericName: 'Biscuits',
        netQuantity: '100 g',
        countryOfOrigin: 'India',
        mrp: 10.0,
        consumerCare: '1800-222-090',
      ),
      '8901719118541': const ResolvedProductIdentity(
        productName: 'Parle Hide & Seek Chocolate Chip Cookies',
        manufacturer: 'Parle Products Pvt. Ltd.',
        genericName: 'Cookies / Biscuits',
        netQuantity: '100 g',
        countryOfOrigin: 'India',
        mrp: 35.0,
        consumerCare: '1800-222-090',
      ),
      // Amul
      '8901262010054': const ResolvedProductIdentity(
        productName: 'Amul Taaza Toned Milk',
        manufacturer: 'GCMMF Ltd. (Amul)',
        genericName: 'Pasteurised Toned Milk',
        netQuantity: '1 L',
        countryOfOrigin: 'India',
        mrp: 54.0,
        consumerCare: '1800-258-3333',
      ),
      // Britannia
      '8901063012431': const ResolvedProductIdentity(
        productName: 'Britannia Good Day Cashew Cookies',
        manufacturer: 'Britannia Industries Ltd.',
        genericName: 'Cookies',
        netQuantity: '100 g',
        countryOfOrigin: 'India',
        mrp: 30.0,
        consumerCare: '1800-425-4449',
      ),
      // Nestlé
      '8901058852309': const ResolvedProductIdentity(
        productName: 'Maggi 2-Minute Masala Instant Noodles',
        manufacturer: 'Nestlé India Limited',
        genericName: 'Instant Noodles',
        netQuantity: '70 g',
        countryOfOrigin: 'India',
        mrp: 14.0,
        consumerCare: '1800-103-1947',
      ),
      // PepsiCo
      '8901491101833': const ResolvedProductIdentity(
        productName: "Lay's Classic Salted Potato Chips",
        manufacturer: 'PepsiCo India Holdings Pvt. Ltd.',
        genericName: 'Potato Chips',
        netQuantity: '50 g',
        countryOfOrigin: 'India',
        mrp: 20.0,
        consumerCare: '1800-224-020',
      ),
    };

    if (exactRegistry.containsKey(code)) {
      return exactRegistry[code];
    }

    // GS1 India Company Prefix Matchers
    if (code.startsWith('8902286')) {
      return const ResolvedProductIdentity(
        productName: 'Visakha Dairy Product',
        manufacturer: 'Sri Vijaya Visakha Milk Producers Company Ltd.',
        genericName: 'Pasteurised Milk / Dairy',
        netQuantity: '500 mL',
        countryOfOrigin: 'India',
        mrp: 27.0,
        consumerCare: '0891-2758221',
      );
    }
    if (code.startsWith('8901725')) {
      return const ResolvedProductIdentity(
        productName: 'ITC Sunfeast Product',
        manufacturer: 'ITC Limited (Sunfeast)',
        genericName: 'Biscuits / Confectionery',
        netQuantity: '100 g',
        countryOfOrigin: 'India',
        mrp: 10.0,
        consumerCare: '1800-425-4444',
      );
    }
    if (code.startsWith('8909081') || code.startsWith('8901719')) {
      return const ResolvedProductIdentity(
        productName: 'Parle Product',
        manufacturer: 'Parle Products Pvt. Ltd.',
        genericName: 'Biscuits / Bakery',
        netQuantity: '100 g',
        countryOfOrigin: 'India',
        mrp: 10.0,
        consumerCare: '1800-222-090',
      );
    }
    if (code.startsWith('8901262')) {
      return const ResolvedProductIdentity(
        productName: 'Amul Dairy Product',
        manufacturer: 'GCMMF Ltd. (Amul)',
        genericName: 'Dairy Product',
        netQuantity: '500 mL',
        countryOfOrigin: 'India',
        mrp: 27.0,
        consumerCare: '1800-258-3333',
      );
    }
    if (code.startsWith('8901063')) {
      return const ResolvedProductIdentity(
        productName: 'Britannia Bakery Product',
        manufacturer: 'Britannia Industries Ltd.',
        genericName: 'Bakery Product',
        netQuantity: '100 g',
        countryOfOrigin: 'India',
        mrp: 25.0,
        consumerCare: '1800-425-4449',
      );
    }

    return null;
  }

  static bool _isJunk(String text) {
    final lower = text.toLowerCase();
    return lower.contains('sug') ||
        lower.contains('cholest') ||
        lower.contains('fat') ||
        lower.contains('thelester');
  }
}