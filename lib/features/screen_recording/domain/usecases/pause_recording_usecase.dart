import '../repositories/screen_recording_repository.dart';

class PauseRecordingUsecase {
  PauseRecordingUsecase(this._repository);

  final ScreenRecordingRepository _repository;

  Future<void> call() {
    return _repository.pause();
  }
}
