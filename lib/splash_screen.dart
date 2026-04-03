import 'dart:async';
import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/l10n/app_localizations.dart';
import 'package:leafshield_tomato_ai/app_shell.dart';
import 'package:leafshield_tomato_ai/core/token_store.dart';
import 'package:leafshield_tomato_ai/features/auth/login_screen.dart';
import 'package:leafshield_tomato_ai/main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  static const _dark = Color(0xFF0A3D0A);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
    );
    _ctrl.forward();
    // Only 1.5 seconds total
    Timer(const Duration(milliseconds: 1500), _goNext);
  }

  Future<void> _goNext() async {
    final token = await TokenStore.getToken();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            token == null ? const LoginScreen() : const AppShell(),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _dark,
      body: Stack(
        children: [
          Positioned(top: -40, right: -60, child: _Ring(size: 280)),
          Positioned(bottom: -20, left: -40, child: _Ring(size: 200)),
          Positioned(bottom: 80, right: 20, child: _Ring(size: 120)),

          // Language switcher top right
          Positioned(
            top: 52,
            right: 20,
            child: ListenableBuilder(
              listenable: languageProvider,
              builder: (context, _) => GestureDetector(
                onTap: () => languageProvider.toggle(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🌐', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 6),
                      Text(
                        languageProvider.isNepali
                            ? l.switchToEnglish
                            : l.switchToNepali,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Center content
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.2)),
                      ),
                      child: const Center(
                        child: Text('🌿',
                            style: TextStyle(fontSize: 44)),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      l.appName,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.tagline,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.6),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  const _Ring({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
            color: Colors.white.withOpacity(0.06)),
      ),
    );
  }
}