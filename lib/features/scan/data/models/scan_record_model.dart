import '../../domain/entities/fired_rule.dart';
import '../../domain/entities/scan_record.dart';

/// `[{"code": "R2", "description": "..."}]` from the backend.
List<FiredRule> firedRulesFromJson(Object? json) {
  return [
    for (final item in (json as List? ?? const []))
      if (item is Map)
        FiredRule(
          code: item['code'] as String,
          description: item['description'] as String? ?? item['code'] as String,
        )
      else
        FiredRule(code: '$item', description: '$item'),
  ];
}

/// Confidence from the backend (0–1) as a whole percent.
int percentFromJson(Object? value) => ((value as num) * 100).round();

class ScanRecordModel extends ScanRecord {
  const ScanRecordModel({
    required super.id,
    required super.fruitName,
    required super.finalStatus,
    required super.freshPercentage,
    required super.rottenPercentage,
    required super.firedRules,
    required super.scannedAt,
    super.reason,
    super.recommendation,
    super.dominantColor,
    super.darkSpotRatio,
    super.svmClass,
    super.svmConfidence,
    super.rfClass,
    super.rfConfidence,
    super.imageUrl,
    super.freshTraits,
    super.storageTips,
  });

  /// An item of `GET /api/history`.
  factory ScanRecordModel.fromJson(Map<String, dynamic> json) {
    final fruit = json['fruit'] as Map<String, dynamic>?;
    final rules = firedRulesFromJson(json['fired_rules']);
    return ScanRecordModel(
      id: '${json['id']}',
      fruitName: fruit?['name'] as String? ?? 'Buah',
      finalStatus: json['final_status'] as String,
      freshPercentage: (json['fresh_percentage'] as num).toInt(),
      rottenPercentage: (json['rotten_percentage'] as num).toInt(),
      firedRules: [for (final rule in rules) rule.code],
      reason: FiredRule.statusRuleOf(rules)?.description,
      recommendation: json['recommendation'] as String?,
      dominantColor: json['dominant_color'] as String?,
      darkSpotRatio: (json['dark_spot_ratio'] as num?)?.toDouble(),
      svmClass: json['svm_class'] as String?,
      svmConfidence: json['svm_confidence'] == null
          ? null
          : percentFromJson(json['svm_confidence']),
      rfClass: json['rf_class'] as String?,
      rfConfidence: json['rf_confidence'] == null
          ? null
          : percentFromJson(json['rf_confidence']),
      imageUrl: json['image_url'] as String?,
      freshTraits: fruit?['fresh_traits'] as String?,
      storageTips: fruit?['storage_tips'] as String?,
      scannedAt: DateTime.parse(json['scanned_at'] as String).toLocal(),
    );
  }
}
