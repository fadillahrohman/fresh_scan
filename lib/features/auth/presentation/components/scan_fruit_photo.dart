import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/components/fresho_network_image.dart';

class ScanFruitPhoto extends StatelessWidget {
  final String? imagePath;
  final String fallbackImageUrl;

  const ScanFruitPhoto({
    super.key,
    required this.imagePath,
    required this.fallbackImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    // In the browser a picked photo is a blob: URL, so load it like a URL.
    if (path != null && (path.startsWith('http') || kIsWeb)) {
      return FreshoNetworkImage(
        imageUrl: path,
        borderRadius: 0,
        fit: BoxFit.cover,
      );
    }
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => FreshoNetworkImage(
            imageUrl: fallbackImageUrl,
            borderRadius: 0,
            fit: BoxFit.cover,
          ),
        );
      }
    }
    return FreshoNetworkImage(
      imageUrl: fallbackImageUrl,
      borderRadius: 0,
      fit: BoxFit.cover,
    );
  }
}
