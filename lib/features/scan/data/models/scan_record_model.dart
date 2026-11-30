import '../../domain/entities/scan_record.dart';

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
    super.dominantColor,
    super.darkSpotRatio,
    super.svmClass,
    super.svmConfidence,
    super.rfClass,
    super.rfConfidence,
    super.imagePath,
  });

  factory ScanRecordModel.fromEntity(ScanRecord r) {
    return ScanRecordModel(
      id: r.id,
      fruitName: r.fruitName,
      finalStatus: r.finalStatus,
      freshPercentage: r.freshPercentage,
      rottenPercentage: r.rottenPercentage,
      firedRules: r.firedRules,
      scannedAt: r.scannedAt,
      reason: r.reason,
      dominantColor: r.dominantColor,
      darkSpotRatio: r.darkSpotRatio,
      svmClass: r.svmClass,
      svmConfidence: r.svmConfidence,
      rfClass: r.rfClass,
      rfConfidence: r.rfConfidence,
      imagePath: r.imagePath,
    );
  }

  factory ScanRecordModel.fromJson(Map<String, dynamic> json) {
    return ScanRecordModel(
      id: json['id'] as String,
      fruitName: json['fruit_name'] as String,
      finalStatus: json['final_status'] as String,
      freshPercentage: (json['fresh_percentage'] as num).toInt(),
      rottenPercentage: (json['rotten_percentage'] as num).toInt(),
      firedRules: List<String>.from(json['fired_rules'] as List? ?? const []),
      scannedAt: DateTime.parse(json['scanned_at'] as String),
      reason: json['reason'] as String?,
      dominantColor: json['dominant_color'] as String?,
      darkSpotRatio: (json['dark_spot_ratio'] as num?)?.toDouble(),
      svmClass: json['svm_class'] as String?,
      svmConfidence: (json['svm_confidence'] as num?)?.toInt(),
      rfClass: json['rf_class'] as String?,
      rfConfidence: (json['rf_confidence'] as num?)?.toInt(),
      imagePath: json['image_path'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fruit_name': fruitName,
    'final_status': finalStatus,
    'fresh_percentage': freshPercentage,
    'rotten_percentage': rottenPercentage,
    'fired_rules': firedRules,
    'scanned_at': scannedAt.toIso8601String(),
    'reason': reason,
    'dominant_color': dominantColor,
    'dark_spot_ratio': darkSpotRatio,
    'svm_class': svmClass,
    'svm_confidence': svmConfidence,
    'rf_class': rfClass,
    'rf_confidence': rfConfidence,
    'image_path': imagePath,
  };
}
