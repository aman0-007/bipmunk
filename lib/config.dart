import 'package:flutter/foundation.dart';

/// Set when building, for example --dart-define=API_URL=https://api.example.com
const apiUrl = String.fromEnvironment(
  'API_URL',
  // How the Android emulator reaches the computer it runs on.
  defaultValue: kReleaseMode ? '' : 'http://10.0.2.2:5110',
);

/// The version of a release. Empty when the app is run from the code.
const appVersion = String.fromEnvironment('APP_VERSION');

/// Keep this equal to the API's Pricing:TaxRate, so the estimate in the bag matches the real total.
final taxRate = double.tryParse(const String.fromEnvironment('TAX_RATE')) ?? 0;
