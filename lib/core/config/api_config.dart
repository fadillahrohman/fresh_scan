/// Base URL of the Flask backend, ending in `/api`.
///
/// Set it when running the app, for example on a phone connected to the
/// same Wi-Fi as the laptop running the server:
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api
/// ```
///
/// The default `10.0.2.2` is the host computer as seen from the Android
/// emulator.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:5000/api',
);
