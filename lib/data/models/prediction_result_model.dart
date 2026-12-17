import '../../domain/entities/prediction_result.dart';

class PredictionResultModel extends PredictionResult {
  const PredictionResultModel({
    super.id,
    required super.imagePath,
    required super.label,
    required super.confidence,
    required super.modelVersion,
    required super.createdAt,
    super.isSynced = false,
    super.notes,
  });

  factory PredictionResultModel.fromEntity(PredictionResult entity) {
    return PredictionResultModel(
      id: entity.id,
      imagePath: entity.imagePath,
      label: entity.label,
      confidence: entity.confidence,
      modelVersion: entity.modelVersion,
      createdAt: entity.createdAt,
      isSynced: entity.isSynced,
      notes: entity.notes,
    );
  }

  factory PredictionResultModel.fromMap(Map<String, dynamic> map) {
    return PredictionResultModel(
      id: map['id'] as int?,
      imagePath: map['image_path'] as String,
      label: map['label'] as String,
      confidence: (map['confidence'] as num).toDouble(),
      modelVersion: map['model_version'] as String? ?? 'v1.0-pso',
      createdAt: DateTime.parse(map['created_at'] as String),
      isSynced: (map['synced'] as int? ?? 0) == 1,
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'image_path': imagePath,
      'label': label,
      'confidence': confidence,
      'model_version': modelVersion,
      'created_at': createdAt.toIso8601String(),
      'synced': isSynced ? 1 : 0,
      'notes': notes,
    };
  }

  factory PredictionResultModel.fromJson(Map<String, dynamic> json) {
    return PredictionResultModel(
      id: json['id'] as int?,
      imagePath: json['image_path'] as String? ?? '',
      label: json['label'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      modelVersion: json['model_version'] as String? ?? 'v1.0-pso',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      isSynced: json['synced'] as bool? ?? false,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_path': imagePath,
      'label': label,
      'confidence': confidence,
      'model_version': modelVersion,
      'created_at': createdAt.toIso8601String(),
      'synced': isSynced,
      'notes': notes,
    };
  }
}
