import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/core/offline_banner.dart';
import 'package:leafshield_tomato_ai/core/sync_service.dart';
import 'package:leafshield_tomato_ai/features/history/history_screen.dart';
import 'package:leafshield_tomato_ai/features/scan/scan_screen.dart';
import 'package:leafshield_tomato_ai/ui/home/home_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    // Try to sync any pending offline scans on app open
    SyncService.syncPendingScans();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomePage(),
      const HistoryScreen(),
      const _Placeholder(title: "More"),
    ];

    return OfflineBanner(
      child: Scaffold(
        body: pages[index],
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => const ScanScreen(mode: ScanMode.camera)),
            );
          },
          child: const Icon(Icons.camera_alt),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 10,
          child: SizedBox(
            height: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_filled,
                  label: "Home",
                  selected: index == 0,
                  onTap: () => setState(() => index = 0),
                ),
                _NavItem(
                  icon: Icons.history,
                  label: "History",
                  selected: index == 1,
                  onTap: () => setState(() => index = 1),
                ),
                const SizedBox(width: 44),
                _NavItem(
                  icon: Icons.photo_library_outlined,
                  label: "Gallery",
                  selected: false,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) =>
                              const ScanScreen(mode: ScanMode.gallery)),
                    );
                  },
                ),
                _NavItem(
                  icon: Icons.more_horiz,
                  label: "More",
                  selected: index == 2,
                  onTap: () => setState(() => index = 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF2E7D32) : Colors.grey;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: SizedBox(
          width: 52,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final String title;
  const _Placeholder({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text("Coming soon")),
    );
  }
}