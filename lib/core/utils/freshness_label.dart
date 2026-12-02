/// Display text for values that come from the backend in lower case.
class FreshnessLabel {
  const FreshnessLabel._();

  /// `segar` -> `Segar`, `kurang_segar` -> `Kurang segar`.
  static String modelClass(String value) =>
      capitalize(value.replaceAll('_', ' '));

  /// `merah` -> `Merah`, `abu-abu/putih` -> `Abu-abu/putih`.
  static String capitalize(String value) {
    final text = value.trim();
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Model class for a status picked in the "Laporkan Hasil Keliru" sheet.
  static String classForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'busuk':
        return 'busuk';
      case 'kurang segar':
        return 'kurang_segar';
      default:
        return 'segar';
    }
  }
}
