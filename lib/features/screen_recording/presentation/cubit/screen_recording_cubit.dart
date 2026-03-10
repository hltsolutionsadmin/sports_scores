import 'package:bloc/bloc.dart';

import '../../domain/entities/local_recording.dart';
import '../../domain/usecases/pause_recording_usecase.dart';
import '../../domain/usecases/resume_recording_usecase.dart';
import '../../domain/usecases/start_recording_usecase.dart';
import '../../domain/usecases/stop_recording_usecase.dart';
import 'screen_recording_state.dart';

class ScreenRecordingCubit extends Cubit<ScreenRecordingState> {
  ScreenRecordingCubit({
    required StartRecordingUsecase startUsecase,
    required PauseRecordingUsecase pauseUsecase,
    required ResumeRecordingUsecase resumeUsecase,
    required StopRecordingUsecase stopUsecase,
  }) : _startUsecase = startUsecase,
       _pauseUsecase = pauseUsecase,
       _resumeUsecase = resumeUsecase,
       _stopUsecase = stopUsecase,
       super(const ScreenRecordingInitial());

  final StartRecordingUsecase _startUsecase;
  final PauseRecordingUsecase _pauseUsecase;
  final ResumeRecordingUsecase _resumeUsecase;
  final StopRecordingUsecase _stopUsecase;

  LocalRecording? _current;
  bool _isRecording = false;
  bool _isPaused = false;
  bool _busy = false;

  bool get isRecording => _isRecording;
  bool get isPaused => _isPaused;
  LocalRecording? get current => _current;

  Future<void> start({required String fileName}) async {
    if (_busy || _isRecording) return;
    _busy = true;
    emit(const ScreenRecordingLoading());
    try {
      _current = await _startUsecase(fileName: fileName);
      _isRecording = true;
      _isPaused = false;
      emit(
        ScreenRecordingSuccess(
          recording: _current,
          isPaused: _isPaused,
          isRecording: _isRecording,
        ),
      );
    } catch (e) {
      emit(ScreenRecordingFailure(message: e.toString()));
    } finally {
      _busy = false;
    }
  }

  Future<void> pause() async {
    if (_busy || !_isRecording || _isPaused) return;
    _busy = true;
    emit(const ScreenRecordingLoading());
    try {
      await _pauseUsecase();
      _isPaused = true;
      emit(
        ScreenRecordingSuccess(
          recording: _current,
          isPaused: _isPaused,
          isRecording: _isRecording,
        ),
      );
    } catch (e) {
      emit(ScreenRecordingFailure(message: e.toString()));
    } finally {
      _busy = false;
    }
  }

  Future<void> resume() async {
    if (_busy || !_isRecording || !_isPaused) return;
    _busy = true;
    emit(const ScreenRecordingLoading());
    try {
      await _resumeUsecase();
      _isPaused = false;
      emit(
        ScreenRecordingSuccess(
          recording: _current,
          isPaused: _isPaused,
          isRecording: _isRecording,
        ),
      );
    } catch (e) {
      emit(ScreenRecordingFailure(message: e.toString()));
    } finally {
      _busy = false;
    }
  }

  Future<LocalRecording?> stop() async {
    if (_busy || !_isRecording) return _current;
    _busy = true;
    emit(const ScreenRecordingLoading());
    try {
      _current = await _stopUsecase();
      _isRecording = false;
      _isPaused = false;
      emit(
        ScreenRecordingSuccess(
          recording: _current,
          isPaused: _isPaused,
          isRecording: _isRecording,
        ),
      );
      return _current;
    } catch (e) {
      emit(ScreenRecordingFailure(message: e.toString()));
      return null;
    } finally {
      _busy = false;
    }
  }
}
