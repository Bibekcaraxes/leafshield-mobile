import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/features/history/history_screen.dart';
import 'package:leafshield_tomato_ai/features/scan/scan_screen.dart';
import 'package:leafshield_tomato_ai/ui/home/disease_detail_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const brandGreen = Color(0xFF2E7D32);

  // You can adjust which ones you want to show
  static const commonDiseases = [
    {"slug": "late_blight", "name": "Late blight", "icon": Icons.coronavirus},
    {"slug": "early_blight", "name": "Early blight", "icon": Icons.blur_on},
    {"slug": "bacterial_spot", "name": "Bacterial spot", "icon": Icons.bubble_chart},
    {"slug": "leaf_mold", "name": "Leaf mold", "icon": Icons.grass},
    {"slug": "septoria_leaf_spot", "name": "Septoria leaf spot", "icon": Icons.scatter_plot},
    {"slug": "tomato_yellow_leaf_curl_virus", "name": "Yellow leaf curl virus", "icon": Icons.warning_amber},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "LeafShield Tomato AI",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Tomato Leaf Disease Detection",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          // UPDATED line (your choice #6)
          Text(
            "Identify tomato leaf problems early with a quick scan.",
            style: TextStyle(color: Colors.black.withOpacity(0.65)),
          ),
          const SizedBox(height: 14),

          // Tip banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6F0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: brandGreen.withOpacity(0.25)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: brandGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.tips_and_updates_outlined, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    "Tip: Use good light and focus on a single leaf for best results.",
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Main actions (3 cards)
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  icon: Icons.camera_alt,
                  color: brandGreen,
                  title: "Scan\nCamera",
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ScanScreen(mode: ScanMode.camera)),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionCard(
                  icon: Icons.photo_library,
                  color: Colors.orange,
                  title: "Scan\nGallery",
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ScanScreen(mode: ScanMode.gallery)),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionCard(
                  icon: Icons.history,
                  color: Colors.blueGrey,
                  title: "Scan\nHistory",
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const HistoryScreen()),
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Common diseases section
          const Text(
            "Common Tomato Diseases",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),

          Card(
            child: Column(
              children: [
                for (int i = 0; i < commonDiseases.length; i++) ...[
                  ListTile(
                    leading: Icon(commonDiseases[i]["icon"] as IconData, color: brandGreen),
                    title: Text(
                      commonDiseases[i]["name"] as String,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: const Text("Tap to view symptoms, prevention & treatment"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DiseaseDetailScreen(
                            slug: commonDiseases[i]["slug"] as String,
                            title: commonDiseases[i]["name"] as String,
                          ),
                        ),
                      );
                    },
                  ),
                  if (i != commonDiseases.length - 1)
                    Divider(height: 1, color: Colors.black.withOpacity(0.06)),
                ],
              ],
            ),
          ),

          const SizedBox(height: 10),
          Text(
            "Note: Guidance is general. For severe cases consult local agriculture extension workers.",
            style: TextStyle(color: Colors.black.withOpacity(0.6), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          child: Column(
            children: [
              Icon(icon, size: 34, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}