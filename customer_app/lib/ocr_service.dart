import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter_paddle_ocr/flutter_paddle_ocr.dart';

class OcrTextBlock {
  const OcrTextBlock({
    required this.text,
    required this.confidence,
    this.points = const [],
  });

  final String text;
  final double confidence;
  final List<List<double>> points;
}

class OcrTextResult {
  const OcrTextResult({
    required this.blocks,
    required this.fullText,
  });

  final List<OcrTextBlock> blocks;
  final String fullText;
}

class OcrService {
  OcrService();

  static Future<PaddleOcr>? _sharedWebOcrFuture;

  TextRecognizer? _mobileTextRecognizer;

  Future<PaddleOcr> get _webOcr {
    final Future<PaddleOcr>? existing =
        _sharedWebOcrFuture;

    if (existing != null) {
      return existing;
    }

    final Future<PaddleOcr> future =
        _createWebOcr();

    _sharedWebOcrFuture = future;

    return future.catchError(
      (
        Object error,
        StackTrace stackTrace,
      ) {
        if (identical(
          _sharedWebOcrFuture,
          future,
        )) {
          _sharedWebOcrFuture = null;
        }

        Error.throwWithStackTrace(
          error,
          stackTrace,
        );
      },
    );
  }

  Future<PaddleOcr> _createWebOcr() async {
    const ModelSource source =
        ModelSource.bundled(
      lang: 'ch',
      version: 'PP-OCRv5',
    );

    return PaddleOcr.create(
      source: source,
    );
  }

  TextRecognizer _getMobileTextRecognizer() {
    final TextRecognizer? existing =
        _mobileTextRecognizer;

    if (existing != null) {
      return existing;
    }

    final TextRecognizer recognizer =
        TextRecognizer(
      script: TextRecognitionScript.latin,
    );

    _mobileTextRecognizer = recognizer;

    return recognizer;
  }

  Future<void> warmUp() async {
    if (kIsWeb) {
      await _webOcr;
      return;
    }

    _getMobileTextRecognizer();
  }

  Future<OcrTextResult> recognizeBytes(
    Uint8List bytes,
  ) async {
    if (bytes.isEmpty) {
      throw ArgumentError(
        'OCR cannot process an empty image.',
      );
    }

    if (kIsWeb) {
      return _recognizeOnWeb(bytes);
    }

    return _recognizeOnMobile(bytes);
  }

  Future<OcrTextResult> _recognizeOnWeb(
    Uint8List bytes,
  ) async {
    final Uint8List preparedBytes =
        await _prepareImageForWebOcr(bytes);

    final PaddleOcr ocr =
        await _webOcr;

    final List<OcrResult> results =
        await ocr.recognize(
      preparedBytes,
      runClassification: false,
    );

    final List<OcrTextBlock> blocks = [];

    for (final OcrResult result in results) {
      final String text =
          result.text.trim();

      if (text.isEmpty) {
        continue;
      }

      final List<List<double>> points =
          result.points
              .map(
                (point) => <double>[
                  point.dx.toDouble(),
                  point.dy.toDouble(),
                ],
              )
              .toList();

      blocks.add(
        OcrTextBlock(
          text: text,
          confidence:
              result.confidence,
          points: points,
        ),
      );
    }

    final String fullText =
        blocks
            .map(
              (block) => block.text,
            )
            .join('\n')
            .trim();

    return OcrTextResult(
      blocks:
          List<OcrTextBlock>.unmodifiable(
        blocks,
      ),
      fullText: fullText,
    );
  }

  Future<OcrTextResult> _recognizeOnMobile(
    Uint8List bytes,
  ) async {
    final ui.Codec codec =
        await ui.instantiateImageCodec(
      bytes,
    );

    try {
      final ui.FrameInfo frame =
          await codec.getNextFrame();

      final ui.Image image =
          frame.image;

      try {
        final OcrTextResult original =
            await _recognizeBitmap(
          image,
          rotation: 0,
        );

        final int originalScore =
            _ocrEvidenceScore(
          original.fullText,
        );

        if (originalScore >= 12) {
          return original;
        }

        final List<int> rotations =
            <int>[
          90,
          270,
          180,
        ];

        OcrTextResult bestResult =
            original;

        int bestScore =
            originalScore;

        for (final int rotation
            in rotations) {
          final OcrTextResult candidate =
              await _recognizeBitmap(
            image,
            rotation: rotation,
          );

          final int candidateScore =
              _ocrEvidenceScore(
            candidate.fullText,
          );

          if (candidateScore > bestScore) {
            bestScore = candidateScore;
            bestResult = candidate;
          }
        }

        return bestResult;
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  Future<OcrTextResult> _recognizeBitmap(
    ui.Image image, {
    required int rotation,
  }) async {
    final ByteData? byteData =
        await image.toByteData(
      format:
          ui.ImageByteFormat.rawRgba,
    );

    if (byteData == null) {
      throw StateError(
        'Unable to convert the product image for mobile OCR.',
      );
    }

    final Uint8List bitmap =
        byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );

    final InputImage inputImage =
        InputImage.fromBitmap(
      bitmap: bitmap,
      width: image.width,
      height: image.height,
      rotation: rotation,
    );

    final TextRecognizer recognizer =
        _getMobileTextRecognizer();

    final RecognizedText recognizedText =
        await recognizer.processImage(
      inputImage,
    );

    final List<OcrTextBlock> blocks = [];

    for (final TextBlock block
        in recognizedText.blocks) {
      final String text =
          block.text.trim();

      if (text.isEmpty) {
        continue;
      }

      double confidence = 0;

      final List<double> lineConfidences =
          [];

      for (final TextLine line
          in block.lines) {
        final double? lineConfidence =
            line.confidence;

        if (lineConfidence != null) {
          lineConfidences.add(
            lineConfidence,
          );
        }
      }

      if (lineConfidences.isNotEmpty) {
        final double total =
            lineConfidences.fold(
          0,
          (
            double sum,
            double value,
          ) =>
              sum + value,
        );

        confidence =
            total /
                lineConfidences.length;
      }

      blocks.add(
        OcrTextBlock(
          text: text,
          confidence: confidence,
        ),
      );
    }

    return OcrTextResult(
      blocks:
          List<OcrTextBlock>.unmodifiable(
        blocks,
      ),
      fullText:
          recognizedText.text.trim(),
    );
  }

  int _ocrEvidenceScore(
    String text,
  ) {
    final String normalized =
        text.toLowerCase();

    if (normalized.trim().isEmpty) {
      return 0;
    }

    int score = 0;

    final List<String> declarationTerms =
        <String>[
      'mrp',
      'm.r.p',
      'maximum retail price',
      'net quantity',
      'net qty',
      'quantity',
      'manufactured',
      'manufacture',
      'mfg',
      'packed',
      'pack',
      'best before',
      'use by',
      'consumer care',
      'consumer complaint',
      'customer care',
      'country of origin',
      'country of manufacture',
      'importer',
      'manufactured by',
      'marketed by',
      'generic name',
      'ingredients',
      'batch',
      'batch no',
      'batch number',
      'lot no',
      'contact',
      'email',
      'www.',
    ];

    for (final String term
        in declarationTerms) {
      if (normalized.contains(term)) {
        score += 4;
      }
    }

    final RegExp rupeePattern =
        RegExp(r'(₹|rs\.?|inr)\s*\d');

    if (rupeePattern.hasMatch(normalized)) {
      score += 6;
    }

    final RegExp quantityPattern =
        RegExp(
      r'\b\d+(?:\.\d+)?\s*'
      r'(?:kg|g|mg|ml|l|litre|liter|pcs?|pieces?)\b',
    );

    if (quantityPattern.hasMatch(normalized)) {
      score += 6;
    }

    final RegExp datePattern =
        RegExp(
      r'\b\d{1,2}[\/\-\.]\d{1,2}[\/\-\.]\d{2,4}\b',
    );

    if (datePattern.hasMatch(normalized)) {
      score += 4;
    }

    final RegExp batchPattern =
        RegExp(
      r'\b(?:batch|lot)\s*(?:no\.?|number)?\s*[:\-]?\s*[a-z0-9]',
    );

    if (batchPattern.hasMatch(normalized)) {
      score += 4;
    }

    final RegExp barcodeLikePattern =
        RegExp(r'\b\d{8,14}\b');

    final int barcodeLikeMatches =
        barcodeLikePattern
            .allMatches(normalized)
            .length;

    score +=
        barcodeLikeMatches.clamp(0, 2) * 2;

    final int characterCount =
        normalized.replaceAll(
      RegExp(r'\s'),
      '',
    ).length;

    if (characterCount >= 80) {
      score += 3;
    }

    if (characterCount >= 180) {
      score += 3;
    }

    return score;
  }

  Future<Uint8List> _prepareImageForWebOcr(
    Uint8List sourceBytes,
  ) async {
    final ui.Codec codec =
        await ui.instantiateImageCodec(
      sourceBytes,
    );

    try {
      final ui.FrameInfo frame =
          await codec.getNextFrame();

      final ui.Image image =
          frame.image;

      try {
        final int width =
            image.width;

        final int height =
            image.height;

        const int maxSide = 1280;

        final int longestSide =
            width > height
                ? width
                : height;

        if (longestSide <= maxSide) {
          return sourceBytes;
        }

        final double scale =
            maxSide /
                longestSide;

        final int targetWidth =
            (width * scale).round();

        final int targetHeight =
            (height * scale).round();

        final ui.Codec resizedCodec =
            await ui.instantiateImageCodec(
          sourceBytes,
          targetWidth:
              targetWidth,
          targetHeight:
              targetHeight,
        );

        try {
          final ui.FrameInfo resizedFrame =
              await resizedCodec
                  .getNextFrame();

          final ui.Image resizedImage =
              resizedFrame.image;

          try {
            final ByteData? data =
                await resizedImage.toByteData(
              format:
                  ui.ImageByteFormat.png,
            );

            if (data == null) {
              return sourceBytes;
            }

            return data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
          } finally {
            resizedImage.dispose();
          }
        } finally {
          resizedCodec.dispose();
        }
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  Future<OcrTextResult> recognize(
    Uint8List bytes,
  ) {
    return recognizeBytes(bytes);
  }

  Future<void> dispose() async {
    final TextRecognizer? recognizer =
        _mobileTextRecognizer;

    _mobileTextRecognizer = null;

    if (recognizer != null) {
      await recognizer.close();
    }
  }
}