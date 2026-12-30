// Web-only compatibility layer for the Visual Food Quality service.
//
// The Android/native application uses the real `tflite_flutter` package.
// Flutter Web must not compile the native FFI bindings from that package.
//
// This file exposes the small API surface used by
// `visual_food_quality_service.dart`.
//
// On Chrome, attempting to create an Interpreter throws UnsupportedError.
// The existing Visual Food Quality service catches that failure and can
// continue using its OCR-based food recognition path.

class Interpreter {
  Interpreter._();

  static Future<Interpreter> fromAsset(
    String assetPath,
  ) async {
    throw UnsupportedError(
      'TensorFlow Lite native inference is not available on Flutter Web. '
      'Use the OCR-supported recognition path instead.',
    );
  }

  Tensor getInputTensor(int index) {
    throw UnsupportedError(
      'TensorFlow Lite native inference is not available on Flutter Web.',
    );
  }

  Tensor getOutputTensor(int index) {
    throw UnsupportedError(
      'TensorFlow Lite native inference is not available on Flutter Web.',
    );
  }

  void run(
    Object input,
    Object output,
  ) {
    throw UnsupportedError(
      'TensorFlow Lite native inference is not available on Flutter Web.',
    );
  }

  void close() {}
}

class Tensor {
  Tensor({
    List<int>? shape,
    this.type = TensorType.float32,
    QuantizationParams? params,
  })  : shape = shape ?? const <int>[1, 224, 224, 3],
        params = params ?? const QuantizationParams();

  final List<int> shape;
  final TensorType type;
  final QuantizationParams params;

  int numElements() {
    if (shape.isEmpty) {
      return 0;
    }

    int result = 1;

    for (final int dimension in shape) {
      result *= dimension;
    }

    return result;
  }
}

enum TensorType {
  float32,
  int8,
  uint8,
}

class QuantizationParams {
  const QuantizationParams({
    this.scale = 1.0,
    this.zeroPoint = 0,
  });

  final double scale;
  final int zeroPoint;
}