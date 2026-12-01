import '../../domain/entities/scan_result.dart';
import 'scan_record_model.dart';

class ScanResultModel extends ScanResult {
  const ScanResultModel({
    required super.scanToken,
    required super.imageUrl,
    required super.fruitName,
    required super.fruitSlug,
    required super.finalStatus,
    required super.recommendation,
    required super.requiresRetake,
    required super.modelAgreement,
    required super.combinedConfidence,
    required super.firedRules,
    required super.freshPercentage,
    required super.rottenPercentage,
    required super.svmClass,
    required super.svmConfidence,
    required super.rfClass,
    required super.rfConfidence,
    required super.dominantColor,
    required super.darkSpotRatio,
    super.freshTraits,
    super.storageTips,
  });

  /// The `data` of `POST /api/classify`.
  factory ScanResultModel.fromJson(Map<String, dynamic> json) {
    final fruit = json['fruit'] as Map<String, dynamic>;
    final svm = json['svm'] as Map<String, dynamic>;
    final rf = json['random_forest'] as Map<String, dynamic>;
    final features = json['features'] as Map<String, dynamic>;
    return ScanResultModel(
      scanToken: json['scan_token'] as String,
      imageUrl: json['image_url'] as String,
      fruitName: fruit['name'] as String,
      fruitSlug: fruit['slug'] as String,
      freshTraits: fruit['fresh_traits'] as String?,
      storageTips: fruit['storage_tips'] as String?,
      finalStatus: json['final_status'] as String,
      recommendation: json['recommendation'] as String,
      requiresRetake: json['requires_retake'] as bool,
      modelAgreement: json['model_agreement'] as bool,
      combinedConfidence: (json['combined_confidence'] as num).toDouble(),
      firedRules: firedRulesFromJson(json['fired_rules']),
      freshPercentage: (json['fresh_percentage'] as num).toInt(),
      rottenPercentage: (json['rotten_percentage'] as num).toInt(),
      svmClass: svm['predicted_class'] as String,
      svmConfidence: percentFromJson(svm['confidence']),
      rfClass: rf['predicted_class'] as String,
      rfConfidence: percentFromJson(rf['confidence']),
      dominantColor: features['dominant_color'] as String,
      darkSpotRatio: (features['dark_spot_ratio'] as num).toDouble(),
    );
  }
}
