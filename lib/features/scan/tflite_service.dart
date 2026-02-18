import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'model_labels.dart';

class Prediction {
  final int index;
  final String modelLabel;
  final double confidence; // 0..1
  final double greenRatio; // 0..1 (how leaf-like the image is)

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

    _interpreter = await Interpreter.fromAsset(
      "assets/models/leafshield_model.tflite",
    );
  }

  static double _computeGreenRatio(img.Image image) {
    // Fast heuristic: count pixels where green dominates red and blue
    // This helps reject walls/sky/objects even if model confidence is high.
    final w = image.width;
    final h = image.height;

    int greenCount = 0;
    int total = 0;

    // Sample pixels (step=2) to make it fast on low-end devices
    const step = 2;

    for (int y = 0; y < h; y += step) {
      for (int x = 0; x < w; x += step) {
        final p = image.getPixel(x, y);
        final r = p.r;
        final g = p.g;
        final b = p.b;

        // Leaf-like pixel condition
        // You can tweak thresholds if needed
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
    final inputShape = interpreter.getInputTensor(0).shape; // [1,h,w,3]
    final inputH = inputShape[1];
    final inputW = inputShape[2];

    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw Exception("Could not decode image");
    }

    // Compute leaf-likeness on original decoded image
    final greenRatio = _computeGreenRatio(decoded);

    // Resize for model
    final resized = img.copyResize(decoded, width: inputW, height: inputH);

    // Input float32 normalized 0..1
    final input = List.generate(1, (_) {
      return List.generate(inputH, (y) {
        return List.generate(inputW, (x) {
          final p = resized.getPixel(x, y);
          return [p.r / 255.0, p.g / 255.0, p.b / 255.0];
        });
      });
    });

    final outputShape = interpreter.getOutputTensor(0).shape; // [1,classes]
    final numClasses = outputShape[1];
    final output = List.generate(1, (_) => List.filled(numClasses, 0.0));

    interpreter.run(input, output);

    final probs = output[0];
    int bestIdx = 0;
    double bestConf = -1.0;

    for (int i = 0; i < probs.length; i++) {
      final v = probs[i].toDouble();
      if (v > bestConf) {
        bestConf = v;
        bestIdx = i;
      }
    }

    final label = bestIdx < modelLabels.length ? modelLabels[bestIdx] : "unknown";
    bestConf = max(0.0, min(1.0, bestConf));

    return Prediction(
      index: bestIdx,
      modelLabel: label,
      confidence: bestConf,
      greenRatio: greenRatio,
    );
  }
}