import '../../domain/entities/recording.dart';

class RecordingModel extends Recording {
  const RecordingModel({
    required super.id,
    required super.url,
    required super.durationSeconds,
    required super.sizeBytes,
    required super.createdAt,
  });

  factory RecordingModel.fromJson(Map<String, dynamic> json) {
    final created = json['createdAt'] ?? json['created_at'] ?? '';
    return RecordingModel(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      url: (json['url'] ?? json['fileUrl'] ?? json['file_url'] ?? '') as String,
      durationSeconds: (json['durationSeconds'] ?? json['duration_seconds'] ?? 0) as int,
      sizeBytes: (json['sizeBytes'] ?? json['size_bytes'] ?? 0) as int,
      createdAt: DateTime.tryParse(created as String) ?? DateTime.now(),
    );
  }
}
