# fresh_scan

A new Flutter project.

## Menghubungkan ke backend

Aplikasi memanggil backend ([backend-fresh-scan](https://github.com/Bintang1213/backend-fresh-scan)) untuk scan, riwayat, dan koreksi. Secara default, semua platform memakai `https://server-fresh-scan.vercel.app/api`.

Untuk memakai backend lain, atur `API_BASE_URL` saat menjalankan app:

```bash
# Contoh backend lokal untuk HP fisik: HP dan laptop di Wi-Fi yang sama
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api

# Default memakai backend Vercel
flutter run -d chrome
```

Opsi `--dart-define` yang sama juga dipakai untuk `flutter build apk`.

Di browser, login memakai popup Google dari Firebase. Kamera memakai webcam (tanpa flash), dan app ditampilkan dalam bingkai seukuran HP.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
