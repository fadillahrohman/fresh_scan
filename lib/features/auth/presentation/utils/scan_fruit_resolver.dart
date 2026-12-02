import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_image_urls.dart';

class ScanFruitResolver {
  const ScanFruitResolver._();

  static bool _isBanana(String n) => n.contains('pisang') || n.contains('banana');
  static bool _isOrange(String n) => n.contains('jeruk') || n.contains('orange');

  static String labelAsset(String fruitName, {required bool isFresh}) {
    final n = fruitName.toLowerCase();
    if (_isBanana(n)) {
      return isFresh ? AppAssets.labelBananaFresh : AppAssets.labelBananaUnFresh;
    }
    if (_isOrange(n)) {
      return isFresh ? AppAssets.labelOrangeFresh : AppAssets.labelOrangeUnFresh;
    }
    return isFresh ? AppAssets.labelAppleFresh : AppAssets.labelAppleUnFresh;
  }

  /// Fruit card image, used as a thumbnail when a scan has no photo.
  static String cardAsset(String fruitName) {
    final n = fruitName.toLowerCase();
    if (_isBanana(n)) return AppAssets.cardBanana;
    if (_isOrange(n)) return AppAssets.cardOrang;
    return AppAssets.cardApple;
  }

  static String defaultNetworkImage(String fruitName) {
    final n = fruitName.toLowerCase();
    if (_isBanana(n)) return AppImageUrls.banana;
    if (_isOrange(n)) return AppImageUrls.orange;
    return AppImageUrls.apple;
  }

  static String reasonText(String fruitName, {String? reason}) {
    if (reason != null && reason.trim().isNotEmpty) return reason;
    final n = fruitName.toLowerCase();
    if (n.contains('pisang')) {
      return 'Karena pisang terlihat begitu kuning cerah pada permukaan buah.';
    }
    if (n.contains('jeruk')) {
      return 'Karena jeruk terlihat begitu oranye segar pada permukaan buah.';
    }
    return 'Karena apel terlihat begitu merah pada permukaan buah.';
  }
}
