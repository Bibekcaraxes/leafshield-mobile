import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/core/api_client.dart';
import 'package:leafshield_tomato_ai/core/guidance_cache.dart';

class ResultScreen extends StatefulWidget {
  final String modelLabel;
  final double confidence;
  final double greenRatio;

  const ResultScreen({
    super.key,
    required this.modelLabel,
    required this.confidence,
    required this.greenRatio,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool loading = true;
  String? error;

  String? slug;
  String? name;
  String? symptoms;
  String? prevention;
  String? treatment;

  // Heuristic thresholds
  static const double minGreenRatio = 0.08; // below this: likely not a leaf photo
  static const int invalidConfidenceCutoff = 55; // <55% -> invalid
  static const int lowConfidenceCutoff = 70;     // <70% -> warn retake

  void _applyGuidance(Map<String, dynamic> g) {
    slug = g["slug"]?.toString();
    name = g["name"]?.toString();
    symptoms = g["symptoms"]?.toString();
    prevention = g["prevention"]?.toString();
    treatment = g["treatment"]?.toString();
  }

  @override
  void initState() {
    super.initState();
    _loadGuidanceAndMaybeSave();
  }

  Future<void> _loadGuidanceAndMaybeSave() async {
    setState(() {
      loading = true;
      error = null;
    });

    final confPct = (widget.confidence * 100).round();

    final looksLikeLeaf = widget.greenRatio >= minGreenRatio;
    final invalidByConf = confPct < invalidConfidenceCutoff;
    final isInvalid = !looksLikeLeaf || invalidByConf;

    try {
      // Fetch guidance only if valid
      if (!isInvalid) {
        final encodedLabel = Uri.encodeComponent(widget.modelLabel);
        final gRes = await ApiClient.get("/api/diseases/by-label/$encodedLabel");

        if (gRes.statusCode == 200) {
          final g = jsonDecode(gRes.body) as Map<String, dynamic>;
          _applyGuidance(g);
          await GuidanceCache.save(widget.modelLabel, g);
        } else {
          final cached = await GuidanceCache.load(widget.modelLabel);
          if (cached != null) _applyGuidance(cached);
        }
      }

      // Save scan only if valid
      if (!isInvalid) {
        await ApiClient.postJson(
          "/api/scans",
          {
            "predicted_label": widget.modelLabel,
            "confidence": confPct,
            if (slug != null) "disease_slug": slug,
            if (name != null) "disease_name": name,
          },
          auth: true,
        );
      }
    } catch (e) {
      final cached = await GuidanceCache.load(widget.modelLabel);
      if (cached != null) {
        _applyGuidance(cached);
      } else {
        error = e.toString();
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final confPct = (widget.confidence * 100).round();

    final looksLikeLeaf = widget.greenRatio >= minGreenRatio;
    final invalidByConf = confPct < invalidConfidenceCutoff;
    final isInvalid = !looksLikeLeaf || invalidByConf;
    final isLow = confPct < lowConfidenceCutoff;

    final titleText = isInvalid ? "Invalid Image" : (name ?? widget.modelLabel);

    return Scaffold(
      appBar: AppBar(title: const Text("Result")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  Text(
                    titleText,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text("Confidence: $confPct%"),
                  const SizedBox(height: 12),

                  if (isInvalid)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        border: Border.all(color: Colors.red.withOpacity(0.5)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        "This photo does not look like a tomato leaf.\n"
                        "Please scan a clear tomato leaf image in good light.",
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    )
                  else if (isLow)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.10),
                        border: Border.all(color: Colors.orange.withOpacity(0.6)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        "Low confidence result. Try retaking the photo with one leaf in focus.",
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),

                  const SizedBox(height: 16),

                  if (!isInvalid) ...[
                    if (symptoms != null) ...[
                      const Text("Symptoms", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(symptoms!),
                      const SizedBox(height: 12),
                    ],
                    if (prevention != null) ...[
                      const Text("Prevention", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(prevention!),
                      const SizedBox(height: 12),
                    ],
                    if (treatment != null) ...[
                      const Text("Treatment", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(treatment!),
                      const SizedBox(height: 12),
                    ],
                  ],

                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: const TextStyle(color: Colors.red)),
                  ],
                ],
              ),
            ),
    );
  }
}