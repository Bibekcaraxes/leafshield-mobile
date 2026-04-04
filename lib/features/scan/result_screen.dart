import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/l10n/app_localizations.dart';
import 'package:leafshield_tomato_ai/core/api_client.dart';
import 'package:leafshield_tomato_ai/core/guidance_cache.dart';
import 'package:leafshield_tomato_ai/core/connectivity_service.dart';
import 'package:leafshield_tomato_ai/core/local_scan_queue.dart';
import 'package:leafshield_tomato_ai/core/offline_disease_service.dart';
import 'package:leafshield_tomato_ai/main.dart';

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
  String? nameNe;
  String? symptoms;
  String? symptomsNe;
  String? prevention;
  String? preventionNe;
  String? treatment;
  String? treatmentNe;
  bool _savedOffline = false;

  static const double minGreenRatio = 0.15;       // ✅ stricter leaf check
  static const int invalidConfidenceCutoff = 50;  // ✅ slightly more lenient
  static const int lowConfidenceCutoff = 70;
  static const _dark = Color(0xFF0A3D0A);
  static const _mid = Color(0xFF2E7D32);

  void _applyGuidance(Map<String, dynamic> g) {
    slug = g["slug"]?.toString();
    name = g["name"]?.toString();
    nameNe = g["nameNe"]?.toString();
    symptoms = g["symptoms"]?.toString();
    symptomsNe = g["symptomsNe"]?.toString();
    prevention = g["prevention"]?.toString();
    preventionNe = g["preventionNe"]?.toString();
    treatment = g["treatment"]?.toString();
    treatmentNe = g["treatmentNe"]?.toString();
  }

  @override
  void initState() {
    super.initState();
    _loadGuidanceAndMaybeSave();
  }

  Future<void> _loadGuidanceAndMaybeSave() async {
    setState(() { loading = true; error = null; });

    final confPct = (widget.confidence * 100).round();
    final looksLikeLeaf = widget.greenRatio >= minGreenRatio;
    final invalidByConf = confPct < invalidConfidenceCutoff;
    final isInvalid = !looksLikeLeaf || invalidByConf;

    try {
      if (!isInvalid) {
        final online = await ConnectivityService.isOnline();

        if (online) {
          final encodedLabel = Uri.encodeComponent(widget.modelLabel);
          final gRes = await ApiClient.get("/api/diseases/by-label/$encodedLabel");
          if (gRes.statusCode == 200) {
            final g = jsonDecode(gRes.body) as Map<String, dynamic>;
            final offline = await OfflineDiseaseService.getByLabel(widget.modelLabel);
            if (offline != null) {
              _applyGuidance({...g, ...offline});
            } else {
              _applyGuidance(g);
            }
            await GuidanceCache.save(widget.modelLabel, g);
          } else {
            final offline = await OfflineDiseaseService.getByLabel(widget.modelLabel);
            if (offline != null) _applyGuidance(offline);
          }
        } else {
          final offline = await OfflineDiseaseService.getByLabel(widget.modelLabel);
          if (offline != null) _applyGuidance(offline);
        }

        final online2 = await ConnectivityService.isOnline();
        final scanData = {
          "predicted_label": widget.modelLabel,
          "confidence": confPct,
          if (slug != null) "disease_slug": slug,
          if (name != null) "disease_name": name,
        };

        if (online2) {
          await ApiClient.postJson("/api/scans", scanData, auth: true);
        } else {
          await LocalScanQueue.enqueue(scanData);
          setState(() => _savedOffline = true);
        }
      }
    } catch (e) {
      final offline = await OfflineDiseaseService.getByLabel(widget.modelLabel);
      if (offline != null) {
        _applyGuidance(offline);
      } else {
        error = e.toString();
      }
    } finally {
      setState(() => loading = false);
    }
  }

  Widget _infoCard(String emoji, String title, String body, Color borderColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: borderColor, width: 3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: borderColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 14)),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: borderColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isNepali = languageProvider.isNepali;
    final confPct = (widget.confidence * 100).round();
    final looksLikeLeaf = widget.greenRatio >= minGreenRatio;
    final invalidByConf = confPct < invalidConfidenceCutoff;
    final isInvalid = !looksLikeLeaf || invalidByConf;
    final isLow = confPct < lowConfidenceCutoff;
    final isHealthy = widget.modelLabel.toLowerCase().contains('healthy');

    final displayName = isNepali ? (nameNe ?? name) : name;
    final displaySymptoms = isNepali ? (symptomsNe ?? symptoms) : symptoms;
    final displayPrevention = isNepali ? (preventionNe ?? prevention) : prevention;
    final displayTreatment = isNepali ? (treatmentNe ?? treatment) : treatment;

    final titleText = isInvalid
        ? l.invalidImage
        : (displayName ?? widget.modelLabel);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F5F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          l.scanResult,
          style: const TextStyle(fontWeight: FontWeight.w900, color: _dark),
        ),
        iconTheme: const IconThemeData(color: _dark),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
            )
          : ListView(
              padding: const EdgeInsets.all(14),
              children: [
                // Result card
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isInvalid
                          ? [const Color(0xFF7f0000), const Color(0xFFc62828)]
                          : isHealthy
                              ? [_dark, _mid]
                              : [const Color(0xFF0A3D0A), const Color(0xFF2E7D32)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25)),
                        ),
                        child: Text(
                          isInvalid
                              ? l.invalidImage
                              : isHealthy
                                  ? (isNepali ? 'स्वस्थ बोट' : 'Healthy Plant')
                                  : l.diseaseDetected,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        titleText,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: confPct / 100,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                valueColor:
                                    const AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                minHeight: 6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$confPct%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                if (_savedOffline)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.10),
                      border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.4)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.wifi_off,
                            size: 16, color: Colors.orange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l.savedOffline,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (isInvalid)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.08),
                      border: Border.all(
                          color: Colors.red.withValues(alpha: 0.3)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Text('⚠️', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l.invalidImageDesc,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (isLow)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.08),
                      border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.3)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Text('⚠️', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l.lowConfidence,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (!isInvalid) ...[
                  const SizedBox(height: 4),
                  if (displaySymptoms != null)
                    _infoCard(
                      '🔍',
                      l.symptoms.toUpperCase(),
                      displaySymptoms,
                      const Color(0xFFE53935),
                    ),
                  if (displayPrevention != null)
                    _infoCard(
                      '🛡️',
                      l.prevention.toUpperCase(),
                      displayPrevention,
                      const Color(0xFFFB8C00),
                    ),
                  if (displayTreatment != null)
                    _infoCard(
                      '💊',
                      l.treatment.toUpperCase(),
                      displayTreatment,
                      const Color(0xFF43A047),
                    ),
                ],

                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(error!,
                      style: const TextStyle(color: Colors.red)),
                ],
              ],
            ),
    );
  }
}