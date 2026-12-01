import 'package:equatable/equatable.dart';

import 'fired_rule.dart';

/// Result of `POST /api/classify`. It is not in the history until the user
/// presses "Simpan", which sends [scanToken] to `POST /api/history`.
class ScanResult extends Equatable {
  final String scanToken;
  final String imageUrl;
  final String fruitName;
  final String fruitSlug;
  final String? freshTraits;
  final String? storageTips;

  /// `Segar`, `Kurang segar`, `Busuk`, `Tidak pasti`, or
  /// `Tidak dapat ditentukan`.
  final String finalStatus;
  final String recommendation;

  /// True for `Tidak pasti` / `Tidak dapat ditentukan`: ask for a new photo
  /// instead of showing the percentages.
  final bool requiresRetake;
  final bool modelAgreement;
  final double combinedConfidence;
  final List<FiredRule> firedRules;
  final int freshPercentage;
  final int rottenPercentage;

  /// `segar` / `busuk` as returned by the model.
  final String svmClass;
  final int svmConfidence;
  final String rfClass;
  final int rfConfidence;
  final String dominantColor;
  final double darkSpotRatio;

  const ScanResult({
    required this.scanToken,
    required this.imageUrl,
    required this.fruitName,
    required this.fruitSlug,
    required this.finalStatus,
    required this.recommendation,
    required this.requiresRetake,
    required this.modelAgreement,
    required this.combinedConfidence,
    required this.firedRules,
    required this.freshPercentage,
    required this.rottenPercentage,
    required this.svmClass,
    required this.svmConfidence,
    required this.rfClass,
    required this.rfConfidence,
    required this.dominantColor,
    required this.darkSpotRatio,
    this.freshTraits,
    this.storageTips,
  });

  FiredRule? get statusRule => FiredRule.statusRuleOf(firedRules);

  @override
  List<Object?> get props => [
    scanToken,
    imageUrl,
    fruitName,
    fruitSlug,
    freshTraits,
    storageTips,
    finalStatus,
    recommendation,
    requiresRetake,
    modelAgreement,
    combinedConfidence,
    firedRules,
    freshPercentage,
    rottenPercentage,
    svmClass,
    svmConfidence,
    rfClass,
    rfConfidence,
    dominantColor,
    darkSpotRatio,
  ];
}
