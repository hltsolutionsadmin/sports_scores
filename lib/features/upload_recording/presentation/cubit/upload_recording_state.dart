import 'package:equatable/equatable.dart';

class UploadRecordingState extends Equatable {
  const UploadRecordingState();

  @override
  List<Object?> get props => [];
}

class UploadRecordingInitial extends UploadRecordingState {
  const UploadRecordingInitial();
}

class UploadRecordingLoading extends UploadRecordingState {
  const UploadRecordingLoading({required this.progress});

  final double progress;

  @override
  List<Object?> get props => [progress];
}

class UploadRecordingSuccess extends UploadRecordingState {
  const UploadRecordingSuccess();
}

class UploadRecordingFailure extends UploadRecordingState {
  const UploadRecordingFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
