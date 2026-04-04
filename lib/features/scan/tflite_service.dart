import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'model_labels.dart';

class Prediction {
  final int index;
  final String modelLabel;
  final double confidence;
  final double greenRatio;

  Prediction({
    required this.index,
    required this.modelLabel,
    required this.confidence,
    required this.greenRatio,
  });
}

class TfliteService {
  static Interpreter? _interpreter;

  static Future<void> init() async {
    if (_interpreter != null) return;
    try {
      final options = InterpreterOptions()..threads = 2;
      _interpreter = await Interpreter.fromAsset(
        "assets/models/leafshield_model.tflite",
        options: options,
      );
      print("✅ TFLite model loaded successfully");
    } catch (e) {
      print("❌ TFLite error: $e");
      rethrow;
    }
  }

  static double _computeGreenRatio(img.Image image) {
    final w = image.width;
    final h = image.height;

    int greenCount = 0;
    int total = 0;
    const step = 2;

    for (int y = 0; y < h; y += step) {
      for (int x = 0; x < w; x += step) {
        final p = image.getPixel(x, y);
        final r = p.r;
        final g = p.g;
        final b = p.b;

        if (g > 70 && g > r + 15 && g > b + 15) {
          greenCount++;
        }
        total++;
      }
    }

    if (total == 0) return 0;
    return greenCount / total;
  }

  static Future<Prediction> predictFromImageBytes(Uint8List bytes) async {
    await init();
    final interpreter = _interpreter!;

    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw Exception("Could not decode image");
    }

    final greenRatio = _computeGreenRatio(decoded);

    final inputTensor = interpreter.getInputTensor(0);
    final inputShape = inputTensor.shape;
    final inputH = inputShape[1];
    final inputW = inputShape[2];

    final resized = img.copyResize(decoded, width: inputW, height: inputH);

    // ✅ Fixed: RGB order
    final input = List.generate(1, (_) {
      return List.generate(inputH, (y) {
        return List.generate(inputW, (x) {
          final p = resized.getPixel(x, y);
          return [p.r / 255.0, p.g / 255.0, p.b / 255.0];
        });
      });
    });

    final outputTensor = interpreter.getOutputTensor(0);
    final numClasses = outputTensor.shape.last;

    final output = List.generate(1, (_) => List.filled(numClasses, 0.0));
    interpreter.run(input, output);

    final probs =
        (output[0] as List).map((e) => (e as num).toDouble()).toList();

    int bestIdx = 0;
    double bestVal = -1e18;
    for (int i = 0; i < probs.length; i++) {
      if (probs[i] > bestVal) {
        bestVal = probs[i];
        bestIdx = i;
      }
    }

    final label =
        bestIdx < modelLabels.length ? modelLabels[bestIdx] : "unknown";
    final confidence = max(0.0, min(1.0, bestVal));

    return Prediction(
      index: bestIdx,
      modelLabel: label,
      confidence: confidence,
      greenRatio: greenRatio,
    );
  }
}