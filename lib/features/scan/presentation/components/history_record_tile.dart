import 'package:flutter/material.dart';

import '../../../../core/utils/date_label.dart';
import '../../../auth/presentation/components/recent_activity_tile.dart';
import '../../../auth/presentation/pages/scan_result_page.dart';
import '../../../auth/presentation/utils/scan_fruit_resolver.dart';
import '../../domain/entities/scan_record.dart';

/// A saved scan in the home page's recent activity and the history list.
/// Tapping it opens the saved result.
class HistoryRecordTile extends StatelessWidget {
  final ScanRecord record;

  const HistoryRecordTile({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    return RecentActivityTile(
      title: '${record.fruitName} • ${record.finalStatus}',
      timestamp: scanTimeLabel(record.scannedAt),
      imagePath: record.imagePath,
      fallbackAsset: ScanFruitResolver.cardAsset(record.fruitName),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ScanResultPage.fromRecord(record)),
      ),
    );
  }
}
