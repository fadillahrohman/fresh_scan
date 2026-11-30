import 'package:equatable/equatable.dart';

/// One saved scan result, shown in the history list.
///
/// Field names follow the `scan_history` table in the system design so the
/// same entity can later be filled from `GET /api/history`.
class ScanRecord extends Equatable {
  final String id;
  final String fruitName;

  /// `Segar`, `Kurang segar`, or `Busuk`.
  final String finalStatus;
  final int freshPercentage;
  final int rottenPercentage;
  final String? reason;
  final List<String> firedRules;
  final String? dominantColor;
  final double? darkSpotRatio;
  final String? svmClass;
  final int? svmConfidence;
  final String? rfClass;
  final int? rfConfidence;
  final String? imagePath;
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
    this.dominantColor,
    this.darkSpotRatio,
    this.svmClass,
    this.svmConfidence,
    this.rfClass,
    this.rfConfidence,
    this.imagePath,
  });

  bool get isFresh => finalStatus.toLowerCase() == 'segar';

  ScanRecord copyWith({String? imagePath}) {
    return ScanRecord(
      id: id,
      fruitName: fruitName,
      finalStatus: finalStatus,
      freshPercentage: freshPercentage,
      rottenPercentage: rottenPercentage,
      firedRules: firedRules,
      scannedAt: scannedAt,
      reason: reason,
      dominantColor: dominantColor,
      darkSpotRatio: darkSpotRatio,
      svmClass: svmClass,
      svmConfidence: svmConfidence,
      rfClass: rfClass,
      rfConfidence: rfConfidence,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  @override
  List<Object?> get props => [
    id,
    fruitName,
    finalStatus,
    freshPercentage,
    rottenPercentage,
    reason,
    firedRules,
    dominantColor,
    darkSpotRatio,
    svmClass,
    svmConfidence,
    rfClass,
    rfConfidence,
    imagePath,
    scannedAt,
  ];
}
