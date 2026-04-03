import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/l10n/app_localizations.dart';
import 'package:leafshield_tomato_ai/core/api_client.dart';
import 'package:leafshield_tomato_ai/core/connectivity_service.dart';
import 'package:leafshield_tomato_ai/core/offline_disease_service.dart';
import 'package:leafshield_tomato_ai/main.dart';

class DiseaseDetailScreen extends StatefulWidget {
  final String slug;
  final String title;

  const DiseaseDetailScreen({super.key, required this.slug, required this.title});

  @override
  State<DiseaseDetailScreen> createState() => _DiseaseDetailScreenState();
}

class _DiseaseDetailScreenState extends State<DiseaseDetailScreen> {
  bool loading = true;
  String? error;
  bool _isOffline = false;

  String? symptoms;
  String? symptomsNe;
  String? prevention;
  String? preventionNe;
  String? treatment;
  String? treatmentNe;

  static const _dark = Color(0xFF0A3D0A);
  static const _mid = Color(0xFF2E7D32);

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; error = null; _isOffline = false; });

    try {
      final online = await ConnectivityService.isOnline();
      // Always load offline JSON for Nepali fields
      final offline = await OfflineDiseaseService.getBySlug(widget.slug);

      if (online) {
        final res = await ApiClient.get("/api/diseases/${widget.slug}");
        if (res.statusCode == 200) {
          final json = jsonDecode(res.body) as Map<String, dynamic>;
          symptoms = json["symptoms"]?.toString();
          prevention = json["prevention"]?.toString();
          treatment = json["treatment"]?.toString();
          // Nepali from offline JSON
          symptomsNe = offline?["symptomsNe"]?.toString();
          preventionNe = offline?["preventionNe"]?.toString();
          treatmentNe = offline?["treatmentNe"]?.toString();
        } else if (offline != null) {
          _applyOffline(offline);
          setState(() => _isOffline = true);
        } else {
          setState(() => error = res.body);
        }
      } else if (offline != null) {
        _applyOffline(offline);
        setState(() => _isOffline = true);
      } else {
        setState(() => error = "No internet connection and no offline data found.");
      }
    } catch (e) {
      final offline = await OfflineDiseaseService.getBySlug(widget.slug);
      if (offline != null) {
        _applyOffline(offline);
        setState(() => _isOffline = true);
      } else {
        setState(() => error = e.toString());
      }
    } finally {
      setState(() => loading = false);
    }
  }

  void _applyOffline(Map<String, dynamic> d) {
    symptoms = d["symptoms"]?.toString();
    symptomsNe = d["symptomsNe"]?.toString();
    prevention = d["prevention"]?.toString();
    preventionNe = d["preventionNe"]?.toString();
    treatment = d["treatment"]?.toString();
    treatmentNe = d["treatmentNe"]?.toString();
  }

  Widget _card(String emoji, String title, String? body, Color borderColor) {
    if (body == null || body.trim().isEmpty) return const SizedBox.shrink();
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
                  child: Center(child: Text(emoji, style: const TextStyle(fontSize: 14))),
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
            Text(body, style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.5)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isNepali = languageProvider.isNepali;

    final displaySymptoms = isNepali ? (symptomsNe ?? symptoms) : symptoms;
    final displayPrevention = isNepali ? (preventionNe ?? prevention) : prevention;
    final displayTreatment = isNepali ? (treatmentNe ?? treatment) : treatment;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F5F0),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: _dark,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_dark, _mid, Color(0xFF43A047)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      top: -20,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 16,
                      bottom: 8,
                      child: Text('🌿',
                          style: TextStyle(
                              fontSize: 64,
                              color: Colors.white.withValues(alpha: 0.15))),
                    ),
                    Positioned(
                      left: 16,
                      bottom: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                            ),
                            child: Text(
                              isNepali ? 'टमाटर रोग' : 'Tomato Disease',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: loading
                ? const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32))),
                  )
                : error != null
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 20),
                            const Icon(Icons.signal_wifi_off, size: 48, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              isNepali
                                  ? 'इन्टरनेट जडान छैन। पुनः प्रयास गर्नुहोस्।'
                                  : 'No internet connection. Please try again.',
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: load,
                              icon: const Icon(Icons.refresh),
                              label: Text(l.retry),
                            ),
                          ],
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            if (_isOffline)
                              Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.10),
                                  border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.wifi_off, size: 16, color: Colors.orange),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(l.offlineData,
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                                  ],
                                ),
                              ),
                            _card('🔍', l.symptoms.toUpperCase(), displaySymptoms, const Color(0xFFE53935)),
                            _card('🛡️', l.prevention.toUpperCase(), displayPrevention, const Color(0xFFFB8C00)),
                            _card('💊', l.treatment.toUpperCase(), displayTreatment, const Color(0xFF43A047)),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}