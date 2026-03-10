import 'package:equatable/equatable.dart';

class Recording extends Equatable {
  const Recording({
    required this.id,
    required this.url,
    required this.durationSeconds,
    required this.sizeBytes,
    required this.createdAt,
  });

  final String id;
  final String url;
  final int durationSeconds;
  final int sizeBytes;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, url, durationSeconds, sizeBytes, createdAt];
}
