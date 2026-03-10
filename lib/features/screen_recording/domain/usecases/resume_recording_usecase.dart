import '../repositories/screen_recording_repository.dart';

class ResumeRecordingUsecase {
  ResumeRecordingUsecase(this._repository);

  final ScreenRecordingRepository _repository;

  Future<void> call() {
    return _repository.resume();
  }
}
