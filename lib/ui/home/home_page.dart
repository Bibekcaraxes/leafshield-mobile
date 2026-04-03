import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/l10n/app_localizations.dart';
import 'package:leafshield_tomato_ai/features/history/history_screen.dart';
import 'package:leafshield_tomato_ai/features/scan/scan_screen.dart';
import 'package:leafshield_tomato_ai/ui/home/disease_detail_screen.dart';
import 'package:leafshield_tomato_ai/main.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _dark = Color(0xFF0A3D0A);
  static const _mid = Color(0xFF2E7D32);
  static const _light = Color(0xFF43A047);

  static const commonDiseases = [
  {"slug": "late_blight", "name": "Late blight", "nameNe": "गोलभेंडाको ढिलो डढुवा रोग", "emoji": "🔴"},
  {"slug": "early_blight", "name": "Early blight", "nameNe": "गोलभेंडाको छिटो डढुवा रोग", "emoji": "🟠"},
  {"slug": "bacterial_spot", "name": "Bacterial spot", "nameNe": "गोलभेंडाको ब्याक्टेरियल दाग रोग", "emoji": "🟡"},
  {"slug": "leaf_mold", "name": "Leaf mold", "nameNe": "गोलभेंडाको पातको ढुसी रोग", "emoji": "🟣"},
  {"slug": "septoria_leaf_spot", "name": "Septoria leaf spot", "nameNe": "गोलभेंडाको सेप्टोरिया पात दाग रोग", "emoji": "🔵"},
  {"slug": "tomato_yellow_leaf_curl_virus", "name": "Yellow leaf curl virus", "nameNe": "गोलभेंडाको पात मुडिने भाइरस रोग", "emoji": "🟤"},
];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isNepali = languageProvider.isNepali;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F5F0),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Top bar
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LeafShield 🌿',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: _dark,
                        ),
                      ),
                      Text(
                        l.homeSubtitle,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  // Language toggle
                  ListenableBuilder(
                    listenable: languageProvider,
                    builder: (context, _) => GestureDetector(
                      onTap: () => languageProvider.toggle(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                              color: _light.withOpacity(0.4)),
                        ),
                        child: Row(
                          children: [
                            const Text('🌐',
                                style: TextStyle(fontSize: 12)),
                            const SizedBox(width: 5),
                            Text(
                              languageProvider.isNepali
                                  ? l.switchToEnglish
                                  : l.switchToNepali,
                              style: const TextStyle(
                                color: _mid,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero card
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_dark, _mid, Color(0xFF43A047)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -10,
                          bottom: -10,
                          child: Text('🍃',
                              style: TextStyle(
                                  fontSize: 72,
                                  color: Colors.white
                                      .withOpacity(0.15))),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                    color:
                                        Colors.white.withOpacity(0.25)),
                              ),
                              child: Text(
                                l.aiPowered,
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
                              l.homeSubtitle,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l.homeHeroDesc,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.75),
                              ),
                            ),
                            const SizedBox(height: 14),
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const ScanScreen(
                                        mode: ScanMode.camera)),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 9),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.white.withOpacity(0.18),
                                  borderRadius:
                                      BorderRadius.circular(12),
                                  border: Border.all(
                                      color: Colors.white
                                          .withOpacity(0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('📷',
                                        style:
                                            TextStyle(fontSize: 14)),
                                    const SizedBox(width: 6),
                                    Text(
                                      l.scanNow,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Action cards
                  Row(
                    children: [
                      Expanded(
                        child: _ActionCard(
                          emoji: '📷',
                          bgColor: const Color(0xFFE8F5E9),
                          label: l.cameraScan,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const ScanScreen(
                                    mode: ScanMode.camera)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionCard(
                          emoji: '🖼️',
                          bgColor: const Color(0xFFFFF8E1),
                          label: l.galleryScan,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const ScanScreen(
                                    mode: ScanMode.gallery)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionCard(
                          emoji: '📋',
                          bgColor: const Color(0xFFE3F2FD),
                          label: l.scanHistory,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const HistoryScreen()),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Tip banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: _light.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: _mid,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                              Icons.tips_and_updates_outlined,
                              color: Colors.white,
                              size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l.tipText,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Common diseases
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l.commonDiseases,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.black.withOpacity(0.06)),
                    ),
                    child: Column(
                      children: [
                        for (int i = 0;
                            i < commonDiseases.length;
                            i++) ...[
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => DiseaseDetailScreen(
                                  slug: commonDiseases[i]["slug"]
                                      as String,
                                  title: isNepali
                                      ? commonDiseases[i]["nameNe"]
                                          as String
                                      : commonDiseases[i]["name"]
                                          as String,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color:
                                          const Color(0xFFF1F8F1),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        commonDiseases[i]["emoji"]
                                            as String,
                                        style: const TextStyle(
                                            fontSize: 18),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isNepali
                                              ? commonDiseases[i]
                                                      ["nameNe"]
                                                  as String
                                              : commonDiseases[i]
                                                      ["name"]
                                                  as String,
                                          style: const TextStyle(
                                            fontWeight:
                                                FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          isNepali
                                              ? 'लक्षण, रोकथाम र उपचार हेर्नुहोस्'
                                              : 'Tap to view symptoms, prevention & treatment',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right,
                                      color: Colors.grey[400]),
                                ],
                              ),
                            ),
                          ),
                          if (i != commonDiseases.length - 1)
                            Divider(
                                height: 1,
                                color:
                                    Colors.black.withOpacity(0.05)),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  Text(
                    l.noteText,
                    style: TextStyle(
                        color: Colors.grey[500], fontSize: 11),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String emoji;
  final Color bgColor;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({
    required this.emoji,
    required this.bgColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: Colors.black.withOpacity(0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(emoji,
                    style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}