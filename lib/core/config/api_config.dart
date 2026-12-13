const String _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

/// Base URL of the Flask backend, ending in `/api`.
///
/// Override it when running the app against a different backend:
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api
/// ```
String get apiBaseUrl {
  if (_apiBaseUrlOverride.isNotEmpty) return _apiBaseUrlOverride;
  return 'https://server-fresh-scan.vercel.app/api';
}
