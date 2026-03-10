import 'package:equatable/equatable.dart';

class LocalRecording extends Equatable {
  const LocalRecording({
    required this.path,
    required this.createdAt,
  });

  final String path;
  final DateTime createdAt;

  @override
  List<Object?> get props => [path, createdAt];
}
