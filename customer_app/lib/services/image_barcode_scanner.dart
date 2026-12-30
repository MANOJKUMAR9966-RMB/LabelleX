import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:path_provider/path_provider.dart';

class ImageBarcodeScanner {
  const ImageBarcodeScanner._();

  static final BarcodeScanner _scanner = BarcodeScanner(
    formats: [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upca,
      BarcodeFormat.upce,
      BarcodeFormat.qrCode,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
    ],
  );

  /// Decodes clean barcode digits directly from an image buffer
  static Future<String?> scanImageBytes(Uint8List bytes) async {
    try {
      final Directory tempDir = await getTemporaryDirectory();
      final File tempFile = File(
        '${tempDir.path}/temp_bc_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(bytes, flush: true);

      final InputImage inputImage = InputImage.fromFile(tempFile);
      final List<Barcode> barcodes = await _scanner.processImage(inputImage);

      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}

      for (final Barcode barcode in barcodes) {
        final String? raw = barcode.rawValue?.trim();
        if (raw != null && raw.isNotEmpty) {
          debugPrint('ML Kit Barcode extracted directly from image: $raw');
          return raw;
        }
      }
    } catch (e) {
      debugPrint('ImageBarcodeScanner error: $e');
    }
    return null;
  }

  static void dispose() {
    _scanner.close();
  }
}