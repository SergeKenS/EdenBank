// lib/core/constants/app_constants.dart
class AppConstants {
  static const String appName = 'EdenBank';
  static const String appTagline = 'La banque qui fait pousser votre argent';
  static const String version = '1.0.0';

  // API
  static const String baseUrl = 'https://api.edenbank.ne/v1';
  static const String baseUrlDev = 'http://10.0.2.2:8090/api/v1'; // Android emulator

  // Colors (will be in theme)
  static const String primaryColorHex = '#2E8B57';
  static const String accentColorHex = '#DAA520';

  // Limits
  static const double maxDailyTransfer = 500000.0; // 500k XOF
  static const double maxSingleTransfer = 200000.0; // 200k XOF
  static const int pinLength = 4;

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
}