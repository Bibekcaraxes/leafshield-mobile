import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:leafshield_tomato_ai/l10n/app_localizations.dart';
import 'package:leafshield_tomato_ai/core/language_provider.dart';
import 'package:leafshield_tomato_ai/core/theme.dart';
import 'package:leafshield_tomato_ai/splash_screen.dart';

final languageProvider = LanguageProvider();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // ✅ Removed TfliteService.init() — loads lazily on first scan instead
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    languageProvider.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeafShield Tomato AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: languageProvider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ne'),
      ],
      home: const SplashScreen(),
    );
  }
}

