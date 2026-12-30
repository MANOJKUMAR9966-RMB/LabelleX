import 'package:flutter/foundation.dart';
import 'package:qr_code_dart_decoder/qr_code_dart_decoder.dart';

class ImageCodeResult {
  const ImageCodeResult({
    required this.value,
    required this.format,
    required this.source,
  });

  final String value;
  final String format;
  final String source;
}

class ImageCodeService {
  const ImageCodeService();

  Future<ImageCodeResult?> detect(Uint8List imageBytes) async {
    if (imageBytes.isEmpty) {
      return null;
    }

    try {
      final QrCodeDartDecoder decoder = QrCodeDartDecoder(
        formats: <BarcodeFormat>[
          BarcodeFormat.qrCode,
          BarcodeFormat.aztec,
          BarcodeFormat.dataMatrix,
          BarcodeFormat.pdf417,
          BarcodeFormat.code39,
          BarcodeFormat.code93,
          BarcodeFormat.code128,
          BarcodeFormat.ean8,
          BarcodeFormat.ean13,
          BarcodeFormat.itf,
        ],
      );

      final ScanResult? result =
          await decoder.decodeFile(imageBytes);

      if (result == null) {
        return null;
      }

      final String value = result.text.trim();

      if (value.isEmpty) {
        return null;
      }

      return ImageCodeResult(
        value: value,
        format: _formatLabel(result.format),
        source: 'Uploaded image',
      );
    } catch (_) {
      return null;
    }
  }

  String _formatLabel(BarcodeFormat format) {
    switch (format) {
      case BarcodeFormat.qrCode:
        return 'QR Code';
      case BarcodeFormat.aztec:
        return 'Aztec';
      case BarcodeFormat.dataMatrix:
        return 'Data Matrix';
      case BarcodeFormat.pdf417:
        return 'PDF417';
      case BarcodeFormat.code39:
        return 'Code 39';
      case BarcodeFormat.code93:
        return 'Code 93';
      case BarcodeFormat.code128:
        return 'Code 128';
      case BarcodeFormat.ean8:
        return 'EAN-8';
      case BarcodeFormat.ean13:
        return 'EAN-13';
      case BarcodeFormat.itf:
        return 'ITF';
    }
  }
}