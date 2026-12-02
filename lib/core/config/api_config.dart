import 'package:flutter/foundation.dart';

const String _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

/// Base URL of the Flask backend, ending in `/api`.
///
/// Set it when running the app, for example on a phone connected to the
/// same Wi-Fi as the laptop running the server:
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api
/// ```
///
/// Without it: `localhost` in the browser (`flutter run -d chrome`), and
/// `10.0.2.2` (the host computer) on the Android emulator.
String get apiBaseUrl {
  if (_apiBaseUrlOverride.isNotEmpty) return _apiBaseUrlOverride;
  return kIsWeb ? 'http://localhost:5000/api' : 'http://10.0.2.2:5000/api';
}
