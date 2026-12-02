import 'package:equatable/equatable.dart';

/// One saved scan from `GET /api/history`, shown in the history list.
class ScanRecord extends Equatable {
  /// `scan_history.id` on the server, used for delete and feedback.
  final String id;
  final String fruitName;

  /// `Segar`, `Kurang segar`, `Busuk`, `Tidak pasti`, or
  /// `Tidak dapat ditentukan`.
  final String finalStatus;
  final int freshPercentage;
  final int rottenPercentage;

  /// Description of the rule that decided [finalStatus].
  final String? reason;
  final String? recommendation;
  final List<String> firedRules;
  final String? dominantColor;
  final double? darkSpotRatio;
  final String? svmClass;
  final int? svmConfidence;
  final String? rfClass;
  final int? rfConfidence;
  final String? imageUrl;
  final String? freshTraits;
  final String? storageTips;
  final DateTime scannedAt;

  const ScanRecord({
    required this.id,
    required this.fruitName,
    required this.finalStatus,
    required this.freshPercentage,
    required this.rottenPercentage,
    required this.firedRules,
    required this.scannedAt,
    this.reason,
    this.recommendation,
    this.dominantColor,
    this.darkSpotRatio,
    this.svmClass,
    this.svmConfidence,
    this.rfClass,
    this.rfConfidence,
    this.imageUrl,
    this.freshTraits,
    this.storageTips,
  });

  bool get isFresh => finalStatus.toLowerCase() == 'segar';

  @override
  List<Object?> get props => [
    id,
    fruitName,
    finalStatus,
    freshPercentage,
    rottenPercentage,
    reason,
    recommendation,
    firedRules,
    dominantColor,
    darkSpotRatio,
    svmClass,
    svmConfidence,
    rfClass,
    rfConfidence,
    imageUrl,
    freshTraits,
    storageTips,
    scannedAt,
  ];
}
