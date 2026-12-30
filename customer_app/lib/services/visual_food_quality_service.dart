import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:tflite_flutter/tflite_flutter.dart';

/// Result produced by the Visual Food Quality Screening capability.
///
/// This is a photo-based screening result. It identifies visible patterns
/// that may deserve attention, but it does not establish food safety,
/// freshness, expiry, spoilage, or microbial contamination.
class VisualFoodQualityResult {
  final double score;
  final String status;
  final String confidence;
  final List<String> observations;
  final DateTime analyzedAt;
  final String limitation;

  /// Food category identified by the Food-101 model or OCR evidence.
  final String foodType;

  /// Confidence level of the food-category prediction.
  final String foodRecognitionConfidence;

  /// Raw Food-101 label returned by the classifier.
  final String? foodModelLabel;

  /// Exact model confidence from 0.0 to 1.0.
  final double foodModelConfidence;

  const VisualFoodQualityResult({
    required this.score,
    required this.status,
    required this.confidence,
    required this.observations,
    required this.analyzedAt,
    required this.limitation,
    this.foodType =
        'Food item not confidently identified',
    this.foodRecognitionConfidence = 'LOW',
    this.foodModelLabel,
    this.foodModelConfidence = 0,
  });
}

/// Visual Food Quality Screening service.
///
/// Pipeline:
///
/// Photo
///   ↓
/// Image preparation
///   ↓
/// OCR-supported packaged-food identification
///   ↓
/// Food-101 classification fallback
///   ↓
/// Visible visual screening
///   ↓
/// Conservative result
///
/// The Food-101 model contains 101 food categories. It is not a universal
/// food recognizer. When the classifier is uncertain, the application does
/// not invent an identification.
///
/// OCR can provide a stronger identity signal for packaged food because
/// product names printed on packaging are often more useful than a generic
/// food-classification model for this particular use case.
///
/// The visual screening looks for observable image patterns such as:
///
/// - unusable lighting
/// - unusually dark local patches
/// - unusually bright local patches
/// - unusual green/cool-colour patches
/// - strong colour outliers
/// - local surface variation
///
/// This is not a freshness detector or a food-safety diagnostic system.
class VisualFoodQualityService {
  const VisualFoodQualityService();

  static const String _modelAsset =
      'assets/ml/food101.tflite';

  static const String _limitation =
      'This is a photo-based visual screening only. '
      'It cannot confirm food safety, freshness, expiry, or spoilage. '
      'A physical inspection is needed for a definite assessment.';

  /// Canonical Food-101 class order used by the downloaded model.
  static const List<String> _food101Labels =
      <String>[
    'apple_pie',
    'baby_back_ribs',
    'baklava',
    'beef_carpaccio',
    'beef_tartare',
    'beet_salad',
    'beignets',
    'bibimbap',
    'bread_pudding',
    'breakfast_burrito',
    'bruschetta',
    'caesar_salad',
    'cannoli',
    'caprese_salad',
    'carrot_cake',
    'ceviche',
    'cheesecake',
    'cheese_plate',
    'chicken_curry',
    'chicken_quesadilla',
    'chicken_wings',
    'chocolate_cake',
    'chocolate_mousse',
    'churros',
    'clam_chowder',
    'club_sandwich',
    'crab_cakes',
    'creme_brulee',
    'croque_madame',
    'cup_cakes',
    'deviled_eggs',
    'donuts',
    'dumplings',
    'edamame',
    'eggs_benedict',
    'escargots',
    'falafel',
    'filet_mignon',
    'fish_and_chips',
    'foie_gras',
    'french_fries',
    'french_onion_soup',
    'french_toast',
    'fried_calamari',
    'fried_rice',
    'frozen_yogurt',
    'garlic_bread',
    'gnocchi',
    'greek_salad',
    'grilled_cheese_sandwich',
    'grilled_salmon',
    'guacamole',
    'gyoza',
    'hamburger',
    'hot_and_sour_soup',
    'hot_dog',
    'huevos_rancheros',
    'hummus',
    'ice_cream',
    'lasagna',
    'lobster_bisque',
    'lobster_roll_sandwich',
    'macaroni_and_cheese',
    'macarons',
    'miso_soup',
    'mussels',
    'nachos',
    'onion_rings',
    'oysters',
    'pad_thai',
    'paella',
    'pancakes',
    'panna_cotta',
    'peking_duck',
    'pho',
    'pizza',
    'pork_chop',
    'poutine',
    'prime_rib',
    'pulled_pork_sandwich',
    'ramen',
    'ravioli',
    'red_velvet_cake',
    'risotto',
    'samosa',
    'sashimi',
    'scallops',
    'seaweed_salad',
    'shrimp_and_grits',
    'spaghetti_bolognese',
    'spaghetti_carbonara',
    'spring_rolls',
    'steak',
    'strawberry_shortcake',
    'sushi',
    'tacos',
    'takoyaki',
    'tiramisu',
    'tuna_tartare',
    'waffles',
  ];

  /// Performs visual screening on the supplied image.
  ///
  /// Optional OCR text can be supplied from the existing Metrify OCR
  /// pipeline. For packaged commodities, a confident product-name match
  /// from OCR is preferred over a generic Food-101 prediction.
  Future<VisualFoodQualityResult> analyze(
    Uint8List imageBytes, {
    String? ocrText,
  }) async {
    final DateTime analyzedAt =
        DateTime.now();

    if (imageBytes.isEmpty) {
      return VisualFoodQualityResult(
        score: 0,
        status: 'IMAGE NOT CLEAR',
        confidence: 'LOW',
        observations: const [
          'No image was provided.',
          'Take a clear photo with the food clearly visible.',
        ],
        analyzedAt: analyzedAt,
        limitation: _limitation,
      );
    }

    ui.Codec? codec;
    ui.Image? image;

    try {
      codec =
          await ui.instantiateImageCodec(
        imageBytes,
        targetWidth: 640,
      );

      final ui.FrameInfo frame =
          await codec.getNextFrame();

      image = frame.image;

      final int width =
          image.width;

      final int height =
          image.height;

      if (width < 64 ||
          height < 64) {
        return VisualFoodQualityResult(
          score: 15,
          status: 'IMAGE NOT CLEAR',
          confidence: 'LOW',
          observations: const [
            'The photo is too small for a useful visual check.',
            'Take a closer photo with the food clearly visible.',
          ],
          analyzedAt: analyzedAt,
          limitation: _limitation,
        );
      }

      final ByteData? byteData =
          await image.toByteData(
        format:
            ui.ImageByteFormat.rawRgba,
      );

      if (byteData == null) {
        return VisualFoodQualityResult(
          score: 15,
          status: 'IMAGE NOT CLEAR',
          confidence: 'LOW',
          observations: const [
            'The photo could not be read properly.',
            'Take the photo again in good lighting.',
          ],
          analyzedAt: analyzedAt,
          limitation: _limitation,
        );
      }

      final Uint8List pixels =
          byteData.buffer.asUint8List();

      final _FoodRecognition modelRecognition =
          await _recognizeFood(
        pixels: pixels,
        width: width,
        height: height,
      );

      final _FoodRecognition ocrRecognition =
          _recognizeFoodFromOcr(ocrText);

      final _FoodRecognition recognition =
          ocrRecognition.isConfident
              ? ocrRecognition
              : modelRecognition;

      final _ImageAnalysis analysis =
          _analyzeImage(
        pixels: pixels,
        width: width,
        height: height,
      );

      if (analysis.sampleCount < 100) {
        final List<String>
            observations =
            <String>[
          if (recognition.isConfident)
            'Food identified as ${recognition.displayName}.'
          else
            'The food type could not be identified confidently from this photo.',
          'There is not enough visible food area for a useful visual check.',
          'Move the food closer and keep it near the centre of the photo.',
        ];

        return VisualFoodQualityResult(
          score: 15,
          status: 'IMAGE NOT CLEAR',
          confidence: 'LOW',
          observations:
              List<String>.unmodifiable(
            observations,
          ),
          analyzedAt: analyzedAt,
          limitation: _limitation,
          foodType:
              recognition.displayName,
          foodRecognitionConfidence:
              recognition.confidenceLabel,
          foodModelLabel:
              recognition.modelLabel,
          foodModelConfidence:
              recognition.confidence,
        );
      }

      return _buildResult(
        analysis: analysis,
        recognition: recognition,
        analyzedAt: analyzedAt,
      );
    } catch (_) {
      return VisualFoodQualityResult(
        score: 0,
        status: 'ANALYSIS UNAVAILABLE',
        confidence: 'LOW',
        observations: const [
          'The food recognition model could not be started.',
          'Please try the photo again.',
        ],
        analyzedAt: analyzedAt,
        limitation: _limitation,
      );
    } finally {
      image?.dispose();
      codec?.dispose();
    }
  }

  _FoodRecognition _recognizeFoodFromOcr(
    String? ocrText,
  ) {
    if (ocrText == null ||
        ocrText.trim().isEmpty) {
      return const _FoodRecognition(
        displayName:
            'Food item not confidently identified',
        confidenceLabel: 'LOW',
        confidence: 0,
        isConfident: false,
        modelLabel: null,
        category:
            _FoodCategory.unknown,
      );
    }

    final String normalized =
        ocrText
            .toLowerCase()
            .replaceAll(
              RegExp(r'[^a-z0-9]+'),
              ' ',
            )
            .replaceAll(
              RegExp(r'\s+'),
              ' ',
            )
            .trim();

    if (normalized.isEmpty) {
      return const _FoodRecognition(
        displayName:
            'Food item not confidently identified',
        confidenceLabel: 'LOW',
        confidence: 0,
        isConfident: false,
        modelLabel: null,
        category:
            _FoodCategory.unknown,
      );
    }

    const List<_OcrFoodMatch> matches =
        <_OcrFoodMatch>[
      _OcrFoodMatch(
        [
          'milk bikis',
          'milk bikis biscuits',
          'milk biscuit',
        ],
        'Milk Bikis biscuit',
        _FoodCategory.biscuit,
        0.92,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'parle g',
          'parle g gold',
          'parle g biscuits',
        ],
        'Parle-G biscuit',
        _FoodCategory.biscuit,
        0.92,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'good day',
          'good day biscuits',
        ],
        'Good Day biscuit',
        _FoodCategory.biscuit,
        0.92,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'bourbon',
          'bourbon biscuits',
        ],
        'Bourbon biscuit',
        _FoodCategory.biscuit,
        0.92,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'hide seek',
          'hide and seek',
        ],
        'Hide & Seek biscuit',
        _FoodCategory.biscuit,
        0.92,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'dark fantasy',
        ],
        'Dark Fantasy biscuit',
        _FoodCategory.biscuit,
        0.92,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'marie',
          'marie biscuit',
          'marie biscuits',
        ],
        'Marie biscuit',
        _FoodCategory.biscuit,
        0.88,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'biscuit',
          'biscuits',
          'cookie',
          'cookies',
          'cracker',
          'crackers',
        ],
        'Biscuit',
        _FoodCategory.biscuit,
        0.84,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'sweet corn',
          'sweetcorn',
          'corn kernels',
        ],
        'Sweet corn',
        _FoodCategory.corn,
        0.88,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'corn',
          'maize',
        ],
        'Corn',
        _FoodCategory.corn,
        0.78,
        'MODERATE',
      ),
      _OcrFoodMatch(
        [
          'whole wheat bread',
          'brown bread',
          'white bread',
          'bread',
          'bun',
          'rusk',
        ],
        'Bread',
        _FoodCategory.bread,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'basmati rice',
          'brown rice',
          'rice',
        ],
        'Rice',
        _FoodCategory.rice,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'atta',
          'wheat flour',
          'whole wheat flour',
          'flour',
          'maida',
        ],
        'Flour',
        _FoodCategory.generalFood,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'full cream milk',
          'toned milk',
          'double toned milk',
          'milk',
        ],
        'Milk',
        _FoodCategory.dairy,
        0.80,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'curd',
          'dahi',
          'yogurt',
          'yoghurt',
        ],
        'Curd / Yogurt',
        _FoodCategory.dairy,
        0.84,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'cheese',
          'paneer',
        ],
        'Dairy product',
        _FoodCategory.dairy,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'ghee',
        ],
        'Ghee',
        _FoodCategory.dairy,
        0.86,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'cooking oil',
          'sunflower oil',
          'groundnut oil',
          'mustard oil',
          'rice bran oil',
          'vegetable oil',
          'edible oil',
        ],
        'Edible oil',
        _FoodCategory.generalFood,
        0.84,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'iodized salt',
          'table salt',
          'salt',
        ],
        'Salt',
        _FoodCategory.generalFood,
        0.78,
        'MODERATE',
      ),
      _OcrFoodMatch(
        [
          'sugar',
        ],
        'Sugar',
        _FoodCategory.generalFood,
        0.78,
        'MODERATE',
      ),
      _OcrFoodMatch(
        [
          'dal',
          'dhal',
          'lentils',
          'pulses',
        ],
        'Dal / Pulses',
        _FoodCategory.generalFood,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'chilli powder',
          'chili powder',
          'red chilli',
          'red chili',
          'turmeric',
          'cumin',
          'coriander powder',
          'spice powder',
          'masala',
          'spices',
        ],
        'Spice product',
        _FoodCategory.generalFood,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'instant noodles',
          'noodles',
        ],
        'Noodles',
        _FoodCategory.generalFood,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'pasta',
          'macaroni',
          'spaghetti',
        ],
        'Pasta',
        _FoodCategory.generalFood,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'tomato ketchup',
          'tomato sauce',
          'ketchup',
          'sauce',
        ],
        'Sauce / Ketchup',
        _FoodCategory.generalFood,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'fruit jam',
          'jam',
        ],
        'Jam',
        _FoodCategory.generalFood,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'potato chips',
          'chips',
          'namkeen',
        ],
        'Chips / Namkeen',
        _FoodCategory.generalFood,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'milk chocolate',
          'dark chocolate',
          'chocolate',
        ],
        'Chocolate',
        _FoodCategory.dessert,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'fruit juice',
          'juice',
        ],
        'Fruit juice',
        _FoodCategory.fruit,
        0.82,
        'HIGH',
      ),
      _OcrFoodMatch(
        [
          'green tea',
          'black tea',
          'tea',
        ],
        'Tea',
        _FoodCategory.generalFood,
        0.78,
        'MODERATE',
      ),
      _OcrFoodMatch(
        [
          'instant coffee',
          'coffee',
        ],
        'Coffee',
        _FoodCategory.generalFood,
        0.78,
        'MODERATE',
      ),
    ];

    for (
      final _OcrFoodMatch match
          in matches
    ) {
      for (
        final String term
            in match.terms
      ) {
        if (_containsOcrTerm(
          normalized,
          term,
        )) {
          return _FoodRecognition(
            displayName:
                match.displayName,
            confidenceLabel:
                match.confidenceLabel,
            confidence:
                match.confidence,
            isConfident: true,
            modelLabel: null,
            category:
                match.category,
          );
        }
      }
    }

    return const _FoodRecognition(
      displayName:
          'Food item not confidently identified',
      confidenceLabel: 'LOW',
      confidence: 0,
      isConfident: false,
      modelLabel: null,
      category:
          _FoodCategory.unknown,
    );
  }

  bool _containsOcrTerm(
    String normalized,
    String term,
  ) {
    final String normalizedTerm =
        term
            .toLowerCase()
            .replaceAll(
              RegExp(r'[^a-z0-9]+'),
              ' ',
            )
            .replaceAll(
              RegExp(r'\s+'),
              ' ',
            )
            .trim();

    if (normalizedTerm.isEmpty) {
      return false;
    }

    return normalized
        .split(' ')
        .join(' ')
        .contains(normalizedTerm);
  }

  Future<_FoodRecognition> _recognizeFood({
    required Uint8List pixels,
    required int width,
    required int height,
  }) async {
    Interpreter? interpreter;

    try {
      interpreter =
          await Interpreter.fromAsset(
        _modelAsset,
      );

      final Tensor inputTensor =
          interpreter.getInputTensor(0);

      final Tensor outputTensor =
          interpreter.getOutputTensor(0);

      final List<int> inputShape =
          inputTensor.shape;

      if (inputShape.length != 4 ||
          inputShape[0] != 1 ||
          inputShape[1] != 224 ||
          inputShape[2] != 224 ||
          inputShape[3] != 3) {
        return const _FoodRecognition(
          displayName:
              'Food item not confidently identified',
          confidenceLabel: 'LOW',
          confidence: 0,
          isConfident: false,
          modelLabel: null,
          category:
              _FoodCategory.unknown,
        );
      }

      final int outputElements =
          outputTensor.numElements();

      if (outputElements <
          _food101Labels.length) {
        return const _FoodRecognition(
          displayName:
              'Food item not confidently identified',
          confidenceLabel: 'LOW',
          confidence: 0,
          isConfident: false,
          modelLabel: null,
          category:
              _FoodCategory.unknown,
        );
      }

      final Uint8List resizedRgb =
          await _resizeForModel(
        pixels: pixels,
        width: width,
        height: height,
      );

      final Object input =
          _buildModelInput(
        rgbPixels: resizedRgb,
        tensor: inputTensor,
      );

      final Object output =
          _createOutputBuffer(
        outputTensor,
      );

      interpreter.run(
        input,
        output,
      );

      final List<double> scores =
          _decodeOutputScores(
        output: output,
        tensor: outputTensor,
      );

      if (scores.length <
          _food101Labels.length) {
        return const _FoodRecognition(
          displayName:
              'Food item not confidently identified',
          confidenceLabel: 'LOW',
          confidence: 0,
          isConfident: false,
          modelLabel: null,
          category:
              _FoodCategory.unknown,
        );
      }

      final List<double>
          probabilities =
          _probabilitiesFromScores(
        scores,
      );

      int bestIndex = 0;

      for (
        int i = 1;
        i < probabilities.length;
        i++
      ) {
        if (probabilities[i] >
            probabilities[bestIndex]) {
          bestIndex = i;
        }
      }

      final double confidence =
          probabilities[bestIndex];

      final String modelLabel =
          _food101Labels[bestIndex];

      final String displayName =
          _friendlyFoodName(
        modelLabel,
      );

      final _FoodCategory category =
          _classifyFoodLabel(
        modelLabel,
      );

      final bool isConfident =
          confidence >= 0.45;

      return _FoodRecognition(
        displayName: isConfident
            ? displayName
            : 'Food item not confidently identified',
        confidenceLabel:
            _recognitionConfidenceLabel(
          confidence,
        ),
        confidence:
            confidence,
        isConfident:
            isConfident,
        modelLabel:
            modelLabel,
        category:
            category,
      );
    } catch (_) {
      return const _FoodRecognition(
        displayName:
            'Food item not confidently identified',
        confidenceLabel: 'LOW',
        confidence: 0,
        isConfident: false,
        modelLabel: null,
        category:
            _FoodCategory.unknown,
      );
    } finally {
      interpreter?.close();
    }
  }

  Object _buildModelInput({
    required Uint8List rgbPixels,
    required Tensor tensor,
  }) {
    final List<int> shape =
        tensor.shape;

    if (shape.length != 4 ||
        shape[0] != 1 ||
        shape[1] != 224 ||
        shape[2] != 224 ||
        shape[3] != 3) {
      throw StateError(
        'Food-101 model input must be [1, 224, 224, 3].',
      );
    }

    switch (tensor.type) {
      case TensorType.float32:
        final List<List<List<double>>>
            image =
            List<List<List<double>>>.generate(
          224,
          (int y) =>
              List<List<double>>.generate(
            224,
            (int x) {
              final int base =
                  ((y * 224) + x) * 3;

              return <double>[
                _normalizeRgb(
                  rgbPixels[base],
                ),
                _normalizeRgb(
                  rgbPixels[base + 1],
                ),
                _normalizeRgb(
                  rgbPixels[base + 2],
                ),
              ];
            },
          ),
        );

        return <List<List<List<double>>>>[
          image,
        ];

      case TensorType.int8:
        final QuantizationParams params =
            tensor.params;

        final double scale =
            params.scale == 0
                ? 1 / 127.5
                : params.scale;

        final int zeroPoint =
            params.zeroPoint;

        final List<List<List<int>>>
            image =
            List<List<List<int>>>.generate(
          224,
          (int y) =>
              List<List<int>>.generate(
            224,
            (int x) {
              final int base =
                  ((y * 224) + x) * 3;

              return <int>[
                _quantizeNormalized(
                  rgbPixels[base],
                  scale,
                  zeroPoint,
                  minimum: -128,
                  maximum: 127,
                ),
                _quantizeNormalized(
                  rgbPixels[base + 1],
                  scale,
                  zeroPoint,
                  minimum: -128,
                  maximum: 127,
                ),
                _quantizeNormalized(
                  rgbPixels[base + 2],
                  scale,
                  zeroPoint,
                  minimum: -128,
                  maximum: 127,
                ),
              ];
            },
          ),
        );

        return <List<List<List<int>>>>[
          image,
        ];

      case TensorType.uint8:
        final QuantizationParams params =
            tensor.params;

        final double scale =
            params.scale == 0
                ? 1 / 127.5
                : params.scale;

        final int zeroPoint =
            params.zeroPoint;

        final List<List<List<int>>>
            image =
            List<List<List<int>>>.generate(
          224,
          (int y) =>
              List<List<int>>.generate(
            224,
            (int x) {
              final int base =
                  ((y * 224) + x) * 3;

              return <int>[
                _quantizeNormalized(
                  rgbPixels[base],
                  scale,
                  zeroPoint,
                  minimum: 0,
                  maximum: 255,
                ),
                _quantizeNormalized(
                  rgbPixels[base + 1],
                  scale,
                  zeroPoint,
                  minimum: 0,
                  maximum: 255,
                ),
                _quantizeNormalized(
                  rgbPixels[base + 2],
                  scale,
                  zeroPoint,
                  minimum: 0,
                  maximum: 255,
                ),
              ];
            },
          ),
        );

        return <List<List<List<int>>>>[
          image,
        ];

      default:
        throw StateError(
          'Unsupported Food-101 input tensor type: ${tensor.type}.',
        );
    }
  }

  int _quantizeNormalized(
    int rgbValue,
    double scale,
    int zeroPoint, {
    required int minimum,
    required int maximum,
  }) {
    final double normalized =
        _normalizeRgb(
      rgbValue,
    );

    final int quantized =
        ((normalized / scale) +
                zeroPoint)
            .round();

    return quantized.clamp(
      minimum,
      maximum,
    );
  }

  Object _createOutputBuffer(
    Tensor tensor,
  ) {
    final int count =
        tensor.numElements();

    switch (tensor.type) {
      case TensorType.float32:
        return List<double>.filled(
          count,
          0,
        );

      case TensorType.int8:
      case TensorType.uint8:
        return List<int>.filled(
          count,
          0,
        );

      default:
        throw StateError(
          'Unsupported Food-101 output tensor type: ${tensor.type}.',
        );
    }
  }

  List<double> _decodeOutputScores({
    required Object output,
    required Tensor tensor,
  }) {
    final int count =
        tensor.numElements();

    if (tensor.type ==
        TensorType.float32) {
      final List<double> flat =
          _flattenNumericList<double>(
        output,
      );

      final List<double> values =
          List<double>.filled(
        count,
        0,
      );

      for (
        int i = 0;
        i < count &&
            i < flat.length;
        i++
      ) {
        values[i] = flat[i];
      }

      return values;
    }

    final List<int> flat =
        _flattenNumericList<int>(
      output,
    );

    final QuantizationParams params =
        tensor.params;

    final double scale =
        params.scale == 0
            ? 1
            : params.scale;

    final int zeroPoint =
        params.zeroPoint;

    final List<double> values =
        List<double>.filled(
      count,
      0,
    );

    for (
      int i = 0;
      i < count &&
          i < flat.length;
      i++
    ) {
      values[i] =
          (flat[i] - zeroPoint) *
              scale;
    }

    return values;
  }

  List<T> _flattenNumericList<T>(
    Object value,
  ) {
    final List<T> result =
        <T>[];

    void visit(
      Object? current,
    ) {
      if (current is List) {
        for (
          final Object? item
              in current
        ) {
          visit(item);
        }

        return;
      }

      if (current is num) {
        result.add(
          current as T,
        );
      }
    }

    visit(value);

    return result;
  }

  List<double>
      _probabilitiesFromScores(
    List<double> scores,
  ) {
    if (scores.isEmpty) {
      return const <double>[];
    }

    bool looksLikeProbability =
        true;

    double total = 0;

    for (
      final double value
          in scores
    ) {
      if (value < 0 ||
          value > 1.05) {
        looksLikeProbability =
            false;
        break;
      }

      total += value;
    }

    if (looksLikeProbability &&
        total > 0.90 &&
        total < 1.10) {
      return scores
          .map(
            (double value) =>
                _clamp(
              value,
              0,
              1,
            ),
          )
          .toList();
    }

    return _softmax(
      scores,
    );
  }

  List<double> _softmax(
    List<double> scores,
  ) {
    if (scores.isEmpty) {
      return const <double>[];
    }

    double maximum =
        scores.first;

    for (
      final double score
          in scores
    ) {
      if (score > maximum) {
        maximum = score;
      }
    }

    final List<double>
        exponentials =
        List<double>.filled(
      scores.length,
      0,
    );

    double total = 0;

    for (
      int i = 0;
      i < scores.length;
      i++
    ) {
      final double
          exponential =
          math.exp(
        scores[i] - maximum,
      );

      exponentials[i] =
          exponential;

      total += exponential;
    }

    if (total == 0) {
      return List<double>.filled(
        scores.length,
        0,
      );
    }

    return exponentials
        .map(
          (double value) =>
              value / total,
        )
        .toList();
  }

  Future<Uint8List>
      _resizeForModel({
    required Uint8List pixels,
    required int width,
    required int height,
  }) async {
    ui.Image? sourceImage;
    ui.Picture? picture;
    ui.Image? resizedImage;

    try {
      sourceImage =
          await _imageFromRawRgba(
        pixels: pixels,
        width: width,
        height: height,
      );

      final double scale =
          math.min(
        224 / width,
        224 / height,
      );

      final double drawWidth =
          width * scale;

      final double drawHeight =
          height * scale;

      final double left =
          (224 - drawWidth) /
              2;

      final double top =
          (224 - drawHeight) /
              2;

      final ui.PictureRecorder
          recorder =
          ui.PictureRecorder();

      final ui.Canvas canvas =
          ui.Canvas(
        recorder,
        const ui.Rect.fromLTWH(
          0,
          0,
          224,
          224,
        ),
      );

      canvas.drawRect(
        const ui.Rect.fromLTWH(
          0,
          0,
          224,
          224,
        ),
        ui.Paint()
          ..color =
              const ui.Color.fromARGB(
            255,
            255,
            255,
            255,
          ),
      );

      final ui.Paint paint =
          ui.Paint()
            ..filterQuality =
                ui.FilterQuality.high;

      canvas.drawImageRect(
        sourceImage,
        ui.Rect.fromLTWH(
          0,
          0,
          width.toDouble(),
          height.toDouble(),
        ),
        ui.Rect.fromLTWH(
          left,
          top,
          drawWidth,
          drawHeight,
        ),
        paint,
      );

      picture =
          recorder.endRecording();

      resizedImage =
          await picture.toImage(
        224,
        224,
      );

      final ByteData? data =
          await resizedImage.toByteData(
        format:
            ui.ImageByteFormat.rawRgba,
      );

      if (data == null) {
        throw StateError(
          'Could not resize image for Food-101 model.',
        );
      }

      final Uint8List rgba =
          data.buffer.asUint8List();

      final Uint8List rgb =
          Uint8List(
        224 * 224 * 3,
      );

      int sourceIndex = 0;
      int targetIndex = 0;

      while (
          targetIndex <
                  rgb.length &&
              sourceIndex + 3 <
                  rgba.length) {
        rgb[targetIndex] =
            rgba[sourceIndex];

        rgb[targetIndex + 1] =
            rgba[sourceIndex + 1];

        rgb[targetIndex + 2] =
            rgba[sourceIndex + 2];

        sourceIndex += 4;
        targetIndex += 3;
      }

      return rgb;
    } finally {
      resizedImage?.dispose();
      picture?.dispose();
      sourceImage?.dispose();
    }
  }

  Future<ui.Image> _imageFromRawRgba({
    required Uint8List pixels,
    required int width,
    required int height,
  }) async {
    final ui.ImmutableBuffer buffer =
        await ui.ImmutableBuffer
            .fromUint8List(
      pixels,
    );

    final ui.ImageDescriptor
        descriptor =
        ui.ImageDescriptor.raw(
      buffer,
      width: width,
      height: height,
      pixelFormat:
          ui.PixelFormat.rgba8888,
    );

    final ui.Codec codec =
        await descriptor
            .instantiateCodec();

    final ui.FrameInfo frame =
        await codec.getNextFrame();

    final ui.Image image =
        frame.image;

    codec.dispose();
    descriptor.dispose();
    buffer.dispose();

    return image;
  }

  double _normalizeRgb(
    int value,
  ) {
    return (
          value / 127.5
        ) -
        1.0;
  }

  _ImageAnalysis _analyzeImage({
    required Uint8List pixels,
    required int width,
    required int height,
  }) {
    final int startX =
        (width * 0.18).round();

    final int endX =
        (width * 0.82).round();

    final int startY =
        (height * 0.18).round();

    final int endY =
        (height * 0.82).round();

    final int safeStartX =
        startX.clamp(
      0,
      width - 1,
    );

    final int safeEndX =
        endX.clamp(
      safeStartX + 1,
      width,
    );

    final int safeStartY =
        startY.clamp(
      0,
      height - 1,
    );

    final int safeEndY =
        endY.clamp(
      safeStartY + 1,
      height,
    );

    const int maxSamples =
        220;

    final int horizontalStep =
        _samplingStep(
      safeEndX -
          safeStartX,
      maxSamples,
    );

    final int verticalStep =
        _samplingStep(
      safeEndY -
          safeStartY,
      maxSamples,
    );

    double luminanceSum = 0;
    double luminanceSquaredSum =
        0;

    double saturationSum = 0;

    double redSum = 0;
    double greenSum = 0;
    double blueSum = 0;

    int sampleCount = 0;
    int colourSampleCount =
        0;

    int darkPixelCount = 0;
    int brightPixelCount = 0;

    double localVariationSum = 0;
    int localVariationCount =
        0;

    final List<_RegionStats>
        regions =
        <_RegionStats>[];

    for (int row = 0;
        row < 4;
        row++) {
      for (int column = 0;
          column < 4;
          column++) {
        final int regionStartX =
            safeStartX +
                (((safeEndX -
                            safeStartX) *
                        column) ~/
                    4);

        final int regionEndX =
            safeStartX +
                (((safeEndX -
                            safeStartX) *
                        (column + 1)) ~/
                    4);

        final int regionStartY =
            safeStartY +
                (((safeEndY -
                            safeStartY) *
                        row) ~/
                    4);

        final int regionEndY =
            safeStartY +
                (((safeEndY -
                            safeStartY) *
                        (row + 1)) ~/
                    4);

        regions.add(
          _analyzeRegion(
            pixels: pixels,
            width: width,
            startX: regionStartX,
            endX: regionEndX,
            startY: regionStartY,
            endY: regionEndY,
            horizontalStep:
                horizontalStep,
            verticalStep:
                verticalStep,
          ),
        );
      }
    }

    double? previousRowLuminance;

    for (
      int y = safeStartY;
      y < safeEndY;
      y += verticalStep
    ) {
      double? previousPixelLuminance;

      for (
        int x = safeStartX;
        x < safeEndX;
        x += horizontalStep
      ) {
        final int index =
            ((y * width) + x) * 4;

        if (index + 3 >=
            pixels.length) {
          continue;
        }

        final int red =
            pixels[index];

        final int green =
            pixels[index + 1];

        final int blue =
            pixels[index + 2];

        final double luminance =
            _luminance(
          red,
          green,
          blue,
        );

        final double saturation =
            _saturation(
          red,
          green,
          blue,
        );

        luminanceSum +=
            luminance;

        luminanceSquaredSum +=
            luminance *
                luminance;

        saturationSum +=
            saturation;

        redSum +=
            red / 255.0;

        greenSum +=
            green / 255.0;

        blueSum +=
            blue / 255.0;

        colourSampleCount++;

        if (luminance < 0.12) {
          darkPixelCount++;
        }

        if (luminance > 0.95) {
          brightPixelCount++;
        }

        if (previousPixelLuminance !=
            null) {
          localVariationSum +=
              (
                luminance -
                    previousPixelLuminance
              ).abs();

          localVariationCount++;
        }

        previousPixelLuminance =
            luminance;

        sampleCount++;
      }

      final double rowAverage =
          _rowAverageLuminance(
        pixels: pixels,
        width: width,
        y: y,
        startX: safeStartX,
        endX: safeEndX,
        horizontalStep:
            horizontalStep,
      );

      if (previousRowLuminance !=
          null) {
        localVariationSum +=
            (
              rowAverage -
                  previousRowLuminance
            ).abs();

        localVariationCount++;
      }

      previousRowLuminance =
          rowAverage;
    }

    if (sampleCount == 0) {
      return const _ImageAnalysis(
        averageLuminance: 0,
        luminanceStdDev: 1,
        averageSaturation: 0,
        averageRed: 0,
        averageGreen: 0,
        averageBlue: 0,
        darkRatio: 1,
        brightRatio: 0,
        localVariation: 1,
        regionVariation: 1,
        suspiciousDarkPatchRatio:
            0,
        suspiciousBrightPatchRatio:
            0,
        unusualCoolPatchRatio:
            0,
        unusualGreenPatchRatio:
            0,
        colourOutlierRatio:
            0,
        sampleCount: 0,
        usableLighting: false,
      );
    }

    final double
        averageLuminance =
        luminanceSum /
            sampleCount;

    final double variance =
        (
              luminanceSquaredSum /
                  sampleCount
            ) -
            (
              averageLuminance *
                  averageLuminance
            );

    final double
        luminanceStdDev =
        variance > 0
            ? _sqrtSafe(
                variance,
              )
            : 0;

    final double
        averageSaturation =
        saturationSum /
            sampleCount;

    final double averageRed =
        colourSampleCount == 0
            ? 0
            : redSum /
                colourSampleCount;

    final double
        averageGreen =
        colourSampleCount == 0
            ? 0
            : greenSum /
                colourSampleCount;

    final double averageBlue =
        colourSampleCount == 0
            ? 0
            : blueSum /
                colourSampleCount;

    final double darkRatio =
        darkPixelCount /
            sampleCount;

    final double brightRatio =
        brightPixelCount /
            sampleCount;

    final double
        localVariation =
        localVariationCount == 0
            ? 0
            : localVariationSum /
                localVariationCount;

    final double
        regionVariation =
        _calculateRegionVariation(
      regions,
    );

    final _AnomalyStats
        anomalyStats =
        _calculateAnomalyStats(
      pixels: pixels,
      width: width,
      height: height,
      averageLuminance:
          averageLuminance,
      averageRed:
          averageRed,
      averageGreen:
          averageGreen,
      averageBlue:
          averageBlue,
      safeStartX:
          safeStartX,
      safeEndX:
          safeEndX,
      safeStartY:
          safeStartY,
      safeEndY:
          safeEndY,
      horizontalStep:
          horizontalStep,
      verticalStep:
          verticalStep,
    );

    final bool
        usableLighting =
        averageLuminance >=
                0.16 &&
            averageLuminance <=
                0.91 &&
            darkRatio < 0.35 &&
            brightRatio < 0.36;

    return _ImageAnalysis(
      averageLuminance:
          averageLuminance,
      luminanceStdDev:
          luminanceStdDev,
      averageSaturation:
          averageSaturation,
      averageRed:
          averageRed,
      averageGreen:
          averageGreen,
      averageBlue:
          averageBlue,
      darkRatio:
          darkRatio,
      brightRatio:
          brightRatio,
      localVariation:
          localVariation,
      regionVariation:
          regionVariation,
      suspiciousDarkPatchRatio:
          anomalyStats
              .suspiciousDarkPatchRatio,
      suspiciousBrightPatchRatio:
          anomalyStats
              .suspiciousBrightPatchRatio,
      unusualCoolPatchRatio:
          anomalyStats
              .unusualCoolPatchRatio,
      unusualGreenPatchRatio:
          anomalyStats
              .unusualGreenPatchRatio,
      colourOutlierRatio:
          anomalyStats
              .colourOutlierRatio,
      sampleCount:
          sampleCount,
      usableLighting:
          usableLighting,
    );
  }

  _AnomalyStats
      _calculateAnomalyStats({
    required Uint8List pixels,
    required int width,
    required int height,
    required double averageLuminance,
    required double averageRed,
    required double averageGreen,
    required double averageBlue,
    required int safeStartX,
    required int safeEndX,
    required int safeStartY,
    required int safeEndY,
    required int horizontalStep,
    required int verticalStep,
  }) {
    int evaluated = 0;

    int suspiciousDark = 0;
    int suspiciousBright = 0;
    int unusualCool = 0;
    int unusualGreen = 0;
    int colourOutliers = 0;

    for (
      int y = safeStartY;
      y < safeEndY;
      y += verticalStep
    ) {
      for (
        int x = safeStartX;
        x < safeEndX;
        x += horizontalStep
      ) {
        final int index =
            ((y * width) + x) * 4;

        if (index + 3 >=
            pixels.length) {
          continue;
        }

        final int red =
            pixels[index];

        final int green =
            pixels[index + 1];

        final int blue =
            pixels[index + 2];

        final double r =
            red / 255.0;

        final double g =
            green / 255.0;

        final double b =
            blue / 255.0;

        final double luminance =
            _luminance(
          red,
          green,
          blue,
        );

        final double saturation =
            _saturation(
          red,
          green,
          blue,
        );

        final double
            localDifference =
            _localNeighbourDifference(
          pixels: pixels,
          width: width,
          height: height,
          x: x,
          y: y,
          horizontalStep:
              horizontalStep,
          verticalStep:
              verticalStep,
          currentRed: r,
          currentGreen: g,
          currentBlue: b,
        );

        final double
            colourDistance =
            _colourDistance(
          r,
          g,
          b,
          averageRed,
          averageGreen,
          averageBlue,
        );

        final bool darkPatch =
            luminance <
                    averageLuminance -
                        0.20 &&
                localDifference >
                    0.15 &&
                luminance <
                    0.48;

        final bool brightPatch =
            luminance >
                    averageLuminance +
                        0.20 &&
                localDifference >
                    0.15 &&
                luminance >
                    0.55;

        final bool coolPatch =
            b > r + 0.10 &&
                b > g + 0.03 &&
                saturation > 0.20 &&
                localDifference >
                    0.11;

        final bool greenPatch =
            g > r + 0.10 &&
                g > b + 0.03 &&
                saturation > 0.20 &&
                localDifference >
                    0.11;

        final bool colourOutlier =
            colourDistance >
                    0.24 &&
                saturation > 0.14 &&
                localDifference >
                    0.08;

        if (darkPatch) {
          suspiciousDark++;
        }

        if (brightPatch) {
          suspiciousBright++;
        }

        if (coolPatch) {
          unusualCool++;
        }

        if (greenPatch) {
          unusualGreen++;
        }

        if (colourOutlier) {
          colourOutliers++;
        }

        evaluated++;
      }
    }

    if (evaluated == 0) {
      return const _AnomalyStats(
        suspiciousDarkPatchRatio:
            0,
        suspiciousBrightPatchRatio:
            0,
        unusualCoolPatchRatio:
            0,
        unusualGreenPatchRatio:
            0,
        colourOutlierRatio:
            0,
      );
    }

    return _AnomalyStats(
      suspiciousDarkPatchRatio:
          suspiciousDark /
              evaluated,
      suspiciousBrightPatchRatio:
          suspiciousBright /
              evaluated,
      unusualCoolPatchRatio:
          unusualCool /
              evaluated,
      unusualGreenPatchRatio:
          unusualGreen /
              evaluated,
      colourOutlierRatio:
          colourOutliers /
              evaluated,
    );
  }

  VisualFoodQualityResult
      _buildResult({
    required _ImageAnalysis analysis,
    required _FoodRecognition recognition,
    required DateTime analyzedAt,
  }) {
    final List<String>
        observations =
        <String>[];

    if (recognition.isConfident) {
      observations.add(
        'Food identified as ${recognition.displayName}.',
      );

      observations.add(
        'Food identification confidence: '
        '${recognition.confidenceLabel.toLowerCase()}.',
      );
    } else {
      observations.add(
        'The exact food type could not be identified confidently from this photo.',
      );
    }

    if (!analysis.usableLighting) {
      final List<String>
          imageMessages =
          <String>[];

      if (analysis.averageLuminance <
          0.16) {
        imageMessages.add(
          'The photo is too dark to judge the food surface well.',
        );
      } else if (analysis.averageLuminance >
          0.91) {
        imageMessages.add(
          'The photo is too bright in places to judge the food surface well.',
        );
      }

      if (analysis.darkRatio >=
          0.35) {
        imageMessages.add(
          'Large dark areas make some parts of the food difficult to see.',
        );
      }

      if (analysis.brightRatio >=
          0.36) {
        imageMessages.add(
          'Large bright areas hide some food details.',
        );
      }

      if (imageMessages.isEmpty) {
        imageMessages.add(
          'The photo quality is not strong enough for a reliable visual check.',
        );
      }

      imageMessages.add(
        'Take another photo with the food clearly visible and evenly lit.',
      );

      observations.addAll(
        imageMessages,
      );

      return VisualFoodQualityResult(
        score: 30,
        status: 'IMAGE NOT CLEAR',
        confidence:
            _screeningConfidence(
          analysis,
        ),
        observations:
            List<String>.unmodifiable(
          observations,
        ),
        analyzedAt: analyzedAt,
        limitation: _limitation,
        foodType:
            recognition.displayName,
        foodRecognitionConfidence:
            recognition.confidenceLabel,
        foodModelLabel:
            recognition.modelLabel,
        foodModelConfidence:
            recognition.confidence,
      );
    }

    double score = 100;

    bool clearConcernPattern =
        false;

    if (analysis
            .suspiciousDarkPatchRatio >
        0.10) {
      score -= 22;
      clearConcernPattern = true;

      observations.add(
        'Some unusually dark patches stand out from the surrounding food.',
      );
    } else if (analysis
            .suspiciousDarkPatchRatio >
        0.045) {
      score -= 7;

      observations.add(
        'A few darker patches stand out from nearby areas.',
      );
    } else {
      observations.add(
        'No large unusual dark patches were found.',
      );
    }

    if (analysis
            .suspiciousBrightPatchRatio >
        0.12) {
      score -= 14;
      clearConcernPattern = true;

      observations.add(
        'Some unusually bright patches stand out from the surrounding food.',
      );
    } else if (analysis
            .suspiciousBrightPatchRatio >
        0.055) {
      score -= 5;

      observations.add(
        'A few bright patches stand out from nearby areas.',
      );
    } else {
      observations.add(
        'No large unusual bright patches were found.',
      );
    }

    final double combinedCoolSignal =
        analysis
                .unusualCoolPatchRatio +
            analysis
                .unusualGreenPatchRatio;

    if (combinedCoolSignal >
        0.10) {
      score -= 28;
      clearConcernPattern = true;

      observations.add(
        'An unusual green or cool-colour area stands out from the surrounding food.',
      );
    } else if (combinedCoolSignal >
        0.045) {
      score -= 8;

      observations.add(
        'A small green or cool-colour area differs from nearby food areas.',
      );
    } else {
      observations.add(
        'No obvious unusual green or cool-colour areas were found.',
      );
    }

    if (analysis
            .colourOutlierRatio >
        0.16) {
      score -= 20;
      clearConcernPattern = true;

      observations.add(
        'Several areas have colours that differ noticeably from the surrounding food.',
      );
    } else if (analysis
            .colourOutlierRatio >
        0.08) {
      score -= 7;

      observations.add(
        'Some colour differences were found across the food surface.',
      );
    } else {
      observations.add(
        'The visible colour is fairly consistent overall.',
      );
    }

    if (analysis.localVariation >
        0.23) {
      score -= 8;

      observations.add(
        'The food surface has noticeable texture variation.',
      );
    } else if (analysis.localVariation >
        0.15) {
      score -= 3;

      observations.add(
        'The food surface shows some normal texture variation.',
      );
    } else {
      observations.add(
        'The visible surface looks reasonably consistent.',
      );
    }

    switch (recognition.category) {
      case _FoodCategory.biscuit:
        observations.add(
          'Some differences in baked colour and texture can be normal for biscuits.',
        );
        break;

      case _FoodCategory.corn:
        observations.add(
          'Natural differences between corn kernels can be normal.',
        );
        break;

      case _FoodCategory.bread:
        observations.add(
          'Natural differences in crust and surface texture can be normal for bread.',
        );
        break;

      case _FoodCategory.rice:
        observations.add(
          'Natural differences in grain colour and texture can occur in rice.',
        );
        break;

      case _FoodCategory.dessert:
        observations.add(
          'Natural differences in colour and surface texture can occur in desserts.',
        );
        break;

      case _FoodCategory.fruit:
        observations.add(
          'Natural differences in colour and surface appearance can occur in fruit.',
        );
        break;

      case _FoodCategory.vegetable:
        observations.add(
          'Natural differences in colour and surface texture can occur in vegetables.',
        );
        break;

      case _FoodCategory.meat:
      case _FoodCategory.chicken:
      case _FoodCategory.seafood:
      case _FoodCategory.egg:
      case _FoodCategory.dairy:
      case _FoodCategory.generalFood:
      case _FoodCategory.unknown:
        break;
    }

    score = _clamp(
      score,
      0,
      100,
    );

    final String status =
        clearConcernPattern ||
                score < 58
            ? 'POSSIBLE VISUAL CONCERN'
            : 'NO OBVIOUS VISUAL CONCERN';

    observations.add(
      status ==
              'POSSIBLE VISUAL CONCERN'
          ? 'The photo shows a visible pattern that should be checked in person.'
          : 'The photo does not show an obvious visual concern.',
    );

    return VisualFoodQualityResult(
      score: score,
      status: status,
      confidence:
          _screeningConfidence(
        analysis,
      ),
      observations:
          List<String>.unmodifiable(
        observations,
      ),
      analyzedAt: analyzedAt,
      limitation: _limitation,
      foodType:
          recognition.displayName,
      foodRecognitionConfidence:
          recognition.confidenceLabel,
      foodModelLabel:
          recognition.modelLabel,
      foodModelConfidence:
          recognition.confidence,
    );
  }

  String _screeningConfidence(
    _ImageAnalysis analysis,
  ) {
    if (analysis.sampleCount >=
            1200 &&
        analysis.usableLighting) {
      return 'MODERATE';
    }

    if (analysis.sampleCount >=
            500 &&
        analysis.usableLighting) {
      return 'LIMITED';
    }

    return 'LOW';
  }

  String
      _recognitionConfidenceLabel(
    double confidence,
  ) {
    if (confidence >= 0.75) {
      return 'HIGH';
    }

    if (confidence >= 0.55) {
      return 'MODERATE';
    }

    if (confidence >= 0.45) {
      return 'LIMITED';
    }

    return 'LOW';
  }

  String _friendlyFoodName(
    String label,
  ) {
    final String normalized =
        label.replaceAll(
      '_',
      ' ',
    );

    final List<String> words =
        normalized.split(
      ' ',
    );

    return words
        .map(
          (String word) {
            if (word.isEmpty) {
              return word;
            }

            if (word.length == 1) {
              return word.toUpperCase();
            }

            return '${word[0].toUpperCase()}'
                '${word.substring(1).toLowerCase()}';
          },
        )
        .join(' ');
  }

  _FoodCategory
      _classifyFoodLabel(
    String label,
  ) {
    final String value =
        label.trim().toLowerCase();

    if (_containsAny(
      value,
      const [
        'biscuit',
        'biscuits',
        'cookie',
        'cookies',
        'cracker',
        'crackers',
      ],
    )) {
      return _FoodCategory.biscuit;
    }

    if (_containsAny(
      value,
      const [
        'corn',
        'maize',
        'sweet_corn',
      ],
    )) {
      return _FoodCategory.corn;
    }

    if (_containsAny(
      value,
      const [
        'bread',
        'toast',
        'garlic_bread',
        'bread_pudding',
      ],
    )) {
      return _FoodCategory.bread;
    }

    if (_containsAny(
      value,
      const [
        'rice',
        'fried_rice',
        'risotto',
        'paella',
      ],
    )) {
      return _FoodCategory.rice;
    }

    if (_containsAny(
      value,
      const [
        'apple_pie',
        'baklava',
        'cake',
        'pie',
        'pastry',
        'tiramisu',
        'panna_cotta',
        'cheesecake',
        'chocolate_mousse',
        'churros',
        'macarons',
        'cup_cakes',
        'donuts',
        'strawberry_shortcake',
      ],
    )) {
      return _FoodCategory.dessert;
    }

    if (_containsAny(
      value,
      const [
        'salad',
        'edamame',
        'seaweed',
      ],
    )) {
      return _FoodCategory.vegetable;
    }

    if (_containsAny(
      value,
      const [
        'fruit',
        'apple',
        'strawberry',
      ],
    )) {
      return _FoodCategory.fruit;
    }

    if (_containsAny(
      value,
      const [
        'beef',
        'pork',
        'steak',
        'prime_rib',
        'filet_mignon',
        'beef_carpaccio',
        'beef_tartare',
        'pork_chop',
        'pulled_pork_sandwich',
        'baby_back_ribs',
      ],
    )) {
      return _FoodCategory.meat;
    }

    if (_containsAny(
      value,
      const [
        'chicken',
      ],
    )) {
      return _FoodCategory.chicken;
    }

    if (_containsAny(
      value,
      const [
        'fish',
        'salmon',
        'sashimi',
        'shrimp',
        'scallops',
        'oysters',
        'mussels',
        'seafood',
        'tuna',
      ],
    )) {
      return _FoodCategory.seafood;
    }

    if (_containsAny(
      value,
      const [
        'egg',
        'eggs',
        'omelette',
        'deviled_eggs',
        'eggs_benedict',
      ],
    )) {
      return _FoodCategory.egg;
    }

    if (_containsAny(
      value,
      const [
        'cheese',
        'yogurt',
        'frozen_yogurt',
      ],
    )) {
      return _FoodCategory.dairy;
    }

    return _FoodCategory.generalFood;
  }

  bool _containsAny(
    String value,
    List<String> terms,
  ) {
    for (
      final String term
          in terms
    ) {
      if (value.contains(term)) {
        return true;
      }
    }

    return false;
  }

  _RegionStats _analyzeRegion({
    required Uint8List pixels,
    required int width,
    required int startX,
    required int endX,
    required int startY,
    required int endY,
    required int horizontalStep,
    required int verticalStep,
  }) {
    double luminanceSum = 0;
    double saturationSum = 0;

    double redSum = 0;
    double greenSum = 0;
    double blueSum = 0;

    int count = 0;

    for (
      int y = startY;
      y < endY;
      y += verticalStep
    ) {
      for (
        int x = startX;
        x < endX;
        x += horizontalStep
      ) {
        final int index =
            ((y * width) + x) * 4;

        if (index + 3 >=
            pixels.length) {
          continue;
        }

        final int red =
            pixels[index];

        final int green =
            pixels[index + 1];

        final int blue =
            pixels[index + 2];

        luminanceSum +=
            _luminance(
          red,
          green,
          blue,
        );

        saturationSum +=
            _saturation(
          red,
          green,
          blue,
        );

        redSum +=
            red / 255.0;

        greenSum +=
            green / 255.0;

        blueSum +=
            blue / 255.0;

        count++;
      }
    }

    if (count == 0) {
      return const _RegionStats(
        averageLuminance: 0,
        averageSaturation: 0,
        averageRed: 0,
        averageGreen: 0,
        averageBlue: 0,
      );
    }

    return _RegionStats(
      averageLuminance:
          luminanceSum /
              count,
      averageSaturation:
          saturationSum /
              count,
      averageRed:
          redSum /
              count,
      averageGreen:
          greenSum /
              count,
      averageBlue:
          blueSum /
              count,
    );
  }

  double _calculateRegionVariation(
    List<_RegionStats> regions,
  ) {
    if (regions.isEmpty) {
      return 0;
    }

    double luminanceMin =
        regions.first
            .averageLuminance;

    double luminanceMax =
        regions.first
            .averageLuminance;

    double saturationMin =
        regions.first
            .averageSaturation;

    double saturationMax =
        regions.first
            .averageSaturation;

    for (
      final _RegionStats region
          in regions
    ) {
      if (region.averageLuminance <
          luminanceMin) {
        luminanceMin =
            region.averageLuminance;
      }

      if (region.averageLuminance >
          luminanceMax) {
        luminanceMax =
            region.averageLuminance;
      }

      if (region.averageSaturation <
          saturationMin) {
        saturationMin =
            region.averageSaturation;
      }

      if (region.averageSaturation >
          saturationMax) {
        saturationMax =
            region.averageSaturation;
      }
    }

    final double
        luminanceRange =
        luminanceMax -
            luminanceMin;

    final double
        saturationRange =
        saturationMax -
            saturationMin;

    return (
          luminanceRange *
              0.70
        ) +
        (
          saturationRange *
              0.30
        );
  }

  double _rowAverageLuminance({
    required Uint8List pixels,
    required int width,
    required int y,
    required int startX,
    required int endX,
    required int horizontalStep,
  }) {
    double total = 0;
    int count = 0;

    for (
      int x = startX;
      x < endX;
      x += horizontalStep
    ) {
      final int index =
          ((y * width) + x) * 4;

      if (index + 3 >=
          pixels.length) {
        continue;
      }

      total += _luminance(
        pixels[index],
        pixels[index + 1],
        pixels[index + 2],
      );

      count++;
    }

    if (count == 0) {
      return 0;
    }

    return total /
        count;
  }

  double
      _localNeighbourDifference({
    required Uint8List pixels,
    required int width,
    required int height,
    required int x,
    required int y,
    required int horizontalStep,
    required int verticalStep,
    required double currentRed,
    required double currentGreen,
    required double currentBlue,
  }) {
    final List<int>
        neighbourX =
        <int>[
      (x - horizontalStep)
          .clamp(
        0,
        width - 1,
      ),
      (x + horizontalStep)
          .clamp(
        0,
        width - 1,
      ),
    ];

    final List<int>
        neighbourY =
        <int>[
      (y - verticalStep)
          .clamp(
        0,
        height - 1,
      ),
      (y + verticalStep)
          .clamp(
        0,
        height - 1,
      ),
    ];

    double totalDifference =
        0;

    int count = 0;

    for (
      final int nx
          in neighbourX
    ) {
      final int index =
          ((y * width) + nx) * 4;

      if (index + 3 >=
          pixels.length) {
        continue;
      }

      totalDifference +=
          _colourDistance(
        currentRed,
        currentGreen,
        currentBlue,
        pixels[index] /
            255.0,
        pixels[
                index + 1] /
            255.0,
        pixels[
                index + 2] /
            255.0,
      );

      count++;
    }

    for (
      final int ny
          in neighbourY
    ) {
      final int index =
          ((ny * width) + x) * 4;

      if (index + 3 >=
          pixels.length) {
        continue;
      }

      totalDifference +=
          _colourDistance(
        currentRed,
        currentGreen,
        currentBlue,
        pixels[index] /
            255.0,
        pixels[
                index + 1] /
            255.0,
        pixels[
                index + 2] /
            255.0,
      );

      count++;
    }

    if (count == 0) {
      return 0;
    }

    return totalDifference /
        count;
  }

  double _colourDistance(
    double redA,
    double greenA,
    double blueA,
    double redB,
    double greenB,
    double blueB,
  ) {
    final double redDifference =
        redA - redB;

    final double greenDifference =
        greenA - greenB;

    final double blueDifference =
        blueA - blueB;

    return _sqrtSafe(
      (
            redDifference *
                redDifference
          ) +
          (
            greenDifference *
                greenDifference
          ) +
          (
            blueDifference *
                blueDifference
          ),
    );
  }

  double _luminance(
    int red,
    int green,
    int blue,
  ) {
    return (
          (0.2126 * red) +
          (0.7152 * green) +
          (0.0722 * blue)
        ) /
        255.0;
  }

  double _saturation(
    int red,
    int green,
    int blue,
  ) {
    final double normalizedRed =
        red / 255.0;

    final double normalizedGreen =
        green / 255.0;

    final double normalizedBlue =
        blue / 255.0;

    final double maximum =
        _max3(
      normalizedRed,
      normalizedGreen,
      normalizedBlue,
    );

    final double minimum =
        _min3(
      normalizedRed,
      normalizedGreen,
      normalizedBlue,
    );

    if (maximum == 0) {
      return 0;
    }

    return (
          maximum -
          minimum
        ) /
        maximum;
  }

  double _max3(
    double a,
    double b,
    double c,
  ) {
    double result = a;

    if (b > result) {
      result = b;
    }

    if (c > result) {
      result = c;
    }

    return result;
  }

  double _min3(
    double a,
    double b,
    double c,
  ) {
    double result = a;

    if (b < result) {
      result = b;
    }

    if (c < result) {
      result = c;
    }

    return result;
  }

  double _sqrtSafe(
    double value,
  ) {
    if (value <= 0) {
      return 0;
    }

    double estimate =
        value;

    for (int i = 0; i < 8; i++) {
      estimate =
          0.5 *
              (
                estimate +
                (
                  value /
                      estimate
                )
              );
    }

    return estimate;
  }

  double _clamp(
    double value,
    double minimum,
    double maximum,
  ) {
    if (value < minimum) {
      return minimum;
    }

    if (value > maximum) {
      return maximum;
    }

    return value;
  }

  int _samplingStep(
    int length,
    int maximumSamples,
  ) {
    if (length <=
        maximumSamples) {
      return 1;
    }

    return (
          length /
          maximumSamples
        )
        .ceil();
  }
}

enum _FoodCategory {
  biscuit,
  corn,
  bread,
  rice,
  dessert,
  fruit,
  vegetable,
  meat,
  chicken,
  seafood,
  egg,
  dairy,
  generalFood,
  unknown,
}

class _OcrFoodMatch {
  const _OcrFoodMatch(
    this.terms,
    this.displayName,
    this.category,
    this.confidence,
    this.confidenceLabel,
  );

  final List<String> terms;
  final String displayName;
  final _FoodCategory category;
  final double confidence;
  final String confidenceLabel;
}

class _FoodRecognition {
  const _FoodRecognition({
    required this.displayName,
    required this.confidenceLabel,
    required this.confidence,
    required this.isConfident,
    required this.modelLabel,
    required this.category,
  });

  final String displayName;
  final String confidenceLabel;
  final double confidence;
  final bool isConfident;
  final String? modelLabel;
  final _FoodCategory category;
}

class _ImageAnalysis {
  const _ImageAnalysis({
    required this.averageLuminance,
    required this.luminanceStdDev,
    required this.averageSaturation,
    required this.averageRed,
    required this.averageGreen,
    required this.averageBlue,
    required this.darkRatio,
    required this.brightRatio,
    required this.localVariation,
    required this.regionVariation,
    required this.suspiciousDarkPatchRatio,
    required this.suspiciousBrightPatchRatio,
    required this.unusualCoolPatchRatio,
    required this.unusualGreenPatchRatio,
    required this.colourOutlierRatio,
    required this.sampleCount,
    required this.usableLighting,
  });

  final double averageLuminance;
  final double luminanceStdDev;
  final double averageSaturation;

  final double averageRed;
  final double averageGreen;
  final double averageBlue;

  final double darkRatio;
  final double brightRatio;

  final double localVariation;
  final double regionVariation;

  final double suspiciousDarkPatchRatio;
  final double suspiciousBrightPatchRatio;

  final double unusualCoolPatchRatio;
  final double unusualGreenPatchRatio;

  final double colourOutlierRatio;

  final int sampleCount;
  final bool usableLighting;
}

class _RegionStats {
  const _RegionStats({
    required this.averageLuminance,
    required this.averageSaturation,
    required this.averageRed,
    required this.averageGreen,
    required this.averageBlue,
  });

  final double averageLuminance;
  final double averageSaturation;

  final double averageRed;
  final double averageGreen;
  final double averageBlue;
}

class _AnomalyStats {
  const _AnomalyStats({
    required this.suspiciousDarkPatchRatio,
    required this.suspiciousBrightPatchRatio,
    required this.unusualCoolPatchRatio,
    required this.unusualGreenPatchRatio,
    required this.colourOutlierRatio,
  });

  final double suspiciousDarkPatchRatio;
  final double suspiciousBrightPatchRatio;

  final double unusualCoolPatchRatio;
  final double unusualGreenPatchRatio;

  final double colourOutlierRatio;
}