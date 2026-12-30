import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Result returned by the Metrify visual identity service.
class VisionIdentityResult {
  final String productName;
  final String brand;
  final String category;
  final String packagingType;
  final String identityConfidence;
  final List<String> visualEvidence;
  final List<String> supportingEvidenceUsed;
  final bool identityConflict;
  final String identityConflictReason;

  const VisionIdentityResult({
    required this.productName,
    required this.brand,
    required this.category,
    required this.packagingType,
    required this.identityConfidence,
    required this.visualEvidence,
    required this.supportingEvidenceUsed,
    required this.identityConflict,
    required this.identityConflictReason,
  });

  factory VisionIdentityResult.fromJson(
    Map<String, dynamic> json,
  ) {
    return VisionIdentityResult(
      productName:
          _readString(
            json['productName'],
          ) ??
          'Unknown product',
      brand:
          _readString(
            json['brand'],
          ) ??
          'Unknown brand',
      category:
          _readString(
            json['category'],
          ) ??
          'Unknown category',
      packagingType:
          _readString(
            json['packagingType'],
          ) ??
          'UNCLEAR',
      identityConfidence:
          _readString(
            json['identityConfidence'],
          ) ??
          'LOW',
      visualEvidence:
          _readStringList(
            json['visualEvidence'],
          ),
      supportingEvidenceUsed:
          _readStringList(
            json['supportingEvidenceUsed'],
          ),
      identityConflict:
          json['identityConflict'] == true,
      identityConflictReason:
          _readString(
            json['identityConflictReason'],
          ) ??
          '',
    );
  }

  static String? _readString(
    Object? value,
  ) {
    if (value is! String) {
      return null;
    }

    final String cleaned =
        value.trim();

    if (cleaned.isEmpty) {
      return null;
    }

    return cleaned;
  }

  static List<String> _readStringList(
    Object? value,
  ) {
    if (value is! List) {
      return const <String>[];
    }

    return value
        .whereType<String>()
        .map(
          (String item) =>
              item.trim(),
        )
        .where(
          (String item) =>
              item.isNotEmpty,
        )
        .toList(
          growable: false,
        );
  }
}

/// Error raised when visual identification
/// cannot be completed.
class VisionIdentityException
    implements Exception {
  final String message;

  const VisionIdentityException(
    this.message,
  );

  @override
  String toString() {
    return message;
  }
}

/// Metrify visual identity client.
///
/// Locked screening architecture:
///
/// Product / food photo
///       ↓
/// Flutter
///       ↓
/// Metrify backend
///       ↓
/// Vision-capable AI
///       ↓
/// Identity resolution
///       ↓
/// Product / food information
///
/// The AI API key is never stored inside
/// the Flutter application.
class VisionIdentityService {
  const VisionIdentityService();

  /// Backend URL is supplied through
  /// --dart-define.
  ///
  /// Android emulator:
  ///
  /// http://10.0.2.2:3000
  ///
  /// Physical Android device:
  ///
  /// http://YOUR-COMPUTER-LAN-IP:3000
  static const String _baseUrl =
      String.fromEnvironment(
    'METRIFY_VISION_BASE_URL',
    defaultValue:
        'http://10.0.2.2:3000',
  );

  static const Duration _timeout =
      Duration(
    seconds: 45,
  );

  Future<VisionIdentityResult> identify({
    required Uint8List imageBytes,
    String? mimeType,
    String? ocrText,
    String? barcode,
  }) async {
    if (imageBytes.isEmpty) {
      throw const VisionIdentityException(
        'No product or food image is available for visual identification.',
      );
    }

    final String resolvedMimeType =
        _resolveMimeType(
      mimeType,
    );

    final String imageBase64 =
        base64Encode(
      imageBytes,
    );

    final Map<String, dynamic>
        requestBody =
        <String, dynamic>{
      'imageBase64':
          imageBase64,
      'mimeType':
          resolvedMimeType,
      'ocrText':
          _cleanNullable(
        ocrText,
      ),
      'barcode':
          _cleanNullable(
        barcode,
      ),
    };

    final Uri endpoint =
        Uri.parse(
      '$_baseUrl/api/vision/identify',
    );

    http.Response response;

    try {
      response =
          await http
              .post(
                endpoint,
                headers:
                    const <
                        String,
                        String>{
                  'Content-Type':
                      'application/json',
                  'Accept':
                      'application/json',
                },
                body:
                    jsonEncode(
                  requestBody,
                ),
              )
              .timeout(
                _timeout,
              );
    } on TimeoutException {
      throw const VisionIdentityException(
        'Vision identification timed out. Check the network connection and try again.',
      );
    } on http.ClientException {
      throw const VisionIdentityException(
        'Metrify could not connect to the vision service.',
      );
    } catch (_) {
      throw const VisionIdentityException(
        'Metrify could not reach the vision service.',
      );
    }

    Map<String, dynamic>
        responseJson;

    try {
      final Object? decoded =
          jsonDecode(
        response.body,
      );

      if (decoded is! Map) {
        throw const FormatException();
      }

      responseJson =
          Map<String, dynamic>.from(
        decoded,
      );
    } catch (_) {
      throw VisionIdentityException(
        'The vision service returned an invalid response. '
        'HTTP ${response.statusCode}.',
      );
    }

    if (response.statusCode <
            200 ||
        response.statusCode >=
            300) {
      throw VisionIdentityException(
        _cleanNullable(
              responseJson['error'],
            ) ??
            'Vision identification failed.',
      );
    }

    if (responseJson['success'] !=
        true) {
      throw VisionIdentityException(
        _cleanNullable(
              responseJson['error'],
            ) ??
            'Vision identification was not successful.',
      );
    }

    return VisionIdentityResult
        .fromJson(
      responseJson,
    );
  }

  String _resolveMimeType(
    String? mimeType,
  ) {
    final String value =
        mimeType
                ?.trim()
                .toLowerCase() ??
            '';

    switch (value) {
      case 'image/png':
        return 'image/png';

      case 'image/webp':
        return 'image/webp';

      case 'image/gif':
        return 'image/gif';

      case 'image/jpeg':
      case 'image/jpg':
        return 'image/jpeg';

      default:
        return 'image/jpeg';
    }
  }

  String? _cleanNullable(
    Object? value,
  ) {
    if (value is! String) {
      return null;
    }

    final String cleaned =
        value.trim();

    if (cleaned.isEmpty) {
      return null;
    }

    return cleaned;
  }
}