import 'package:equatable/equatable.dart';

import '../../domain/entities/local_recording.dart';

class ScreenRecordingState extends Equatable {
  const ScreenRecordingState();

  @override
  List<Object?> get props => [];
}

class ScreenRecordingInitial extends ScreenRecordingState {
  const ScreenRecordingInitial();
}

class ScreenRecordingLoading extends ScreenRecordingState {
  const ScreenRecordingLoading();
}

class ScreenRecordingSuccess extends ScreenRecordingState {
  const ScreenRecordingSuccess({required this.recording, required this.isPaused, required this.isRecording});

  final LocalRecording? recording;
  final bool isPaused;
  final bool isRecording;

  @override
  List<Object?> get props => [recording, isPaused, isRecording];
}

class ScreenRecordingFailure extends ScreenRecordingState {
  const ScreenRecordingFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
