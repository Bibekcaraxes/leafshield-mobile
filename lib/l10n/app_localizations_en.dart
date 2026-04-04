// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'LeafShield Tomato AI';

  @override
  String get tagline => 'Tomato AI';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue';

  @override
  String get emailLabel => 'Email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get noAccount => 'New here? Create account';

  @override
  String get offlineNote => 'AI runs offline. No cloud needed';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle => 'Join LeafShield today';

  @override
  String get fullName => 'Full name';

  @override
  String get createAccount => 'Create account';

  @override
  String get alreadyAccount => 'Already have an account? Login';

  @override
  String get registeredSuccess => 'Registered. Please login.';

  @override
  String get homeGreeting => 'Good morning';

  @override
  String get homeSubtitle => 'Detect Tomato Diseases Instantly';

  @override
  String get homeHeroDesc => 'Point camera at any leaf for real-time diagnosis';

  @override
  String get scanNow => 'Scan Now';

  @override
  String get cameraScan => 'Camera Scan';

  @override
  String get galleryScan => 'Gallery Scan';

  @override
  String get scanHistory => 'Scan History';

  @override
  String get commonDiseases => 'Common Diseases';

  @override
  String get seeAll => 'See all';

  @override
  String get tipText =>
      'Tip: Use good light and focus on a single leaf for best results.';

  @override
  String get noteText =>
      'Note: Guidance is general. For severe cases consult local agriculture extension workers.';

  @override
  String get aiPowered => 'AI Powered';

  @override
  String get scanResult => 'Scan Result';

  @override
  String get diseaseDetected => 'Disease Detected';

  @override
  String get confidence => 'Confidence';

  @override
  String get symptoms => 'Symptoms';

  @override
  String get prevention => 'Prevention';

  @override
  String get treatment => 'Treatment';

  @override
  String get invalidImage => 'Invalid Image';

  @override
  String get invalidImageDesc =>
      'This photo does not look like a tomato leaf. Please scan a clear tomato leaf image in good light.';

  @override
  String get lowConfidence =>
      'Low confidence result. Try retaking the photo with one leaf in focus.';

  @override
  String get savedOffline =>
      'Saved locally. Will sync to server when back online.';

  @override
  String get history => 'Scan History';

  @override
  String get noScans => 'No scans yet';

  @override
  String get clearHistory => 'Clear history?';

  @override
  String get clearHistoryDesc => 'This will delete all your scan history.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get historyCleared => 'History cleared';

  @override
  String get sessionExpired => 'Session expired. Please login again.';

  @override
  String get offlineData =>
      'Showing offline data. Connect to internet for latest info.';

  @override
  String get offlineBanner => 'You are offline. Scan results use local data.';

  @override
  String get noInternet => 'No internet connection and no offline data found.';

  @override
  String get retry => 'Retry';

  @override
  String get switchToNepali => 'नेपाली';

  @override
  String get switchToEnglish => 'English';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get errorNoInternet =>
      'No internet connection. Please check your WiFi or mobile data.';

  @override
  String get errorServerDown =>
      'Cannot reach server. Make sure the backend is running.';

  @override
  String get errorTimeout => 'Connection timed out. Please try again.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorInvalidCredentials =>
      'Incorrect email or password. Please try again.';

  @override
  String get errorEmailExists =>
      'This email is already registered. Please login.';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please login again.';

  @override
  String get errorScanFailed =>
      'Scan failed. Please try again with a clear leaf photo.';

  @override
  String get errorLoadFailed =>
      'Could not load data. Please check your connection.';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get goToLogin => 'Go to Login';

  @override
  String get scanCamera => 'Scan (Camera)';

  @override
  String get scanGallery => 'Scan (Gallery)';

  @override
  String get openingGallery => 'Opening gallery...';

  @override
  String get processing => 'Processing...';

  @override
  String get capture => 'Capture';
}
