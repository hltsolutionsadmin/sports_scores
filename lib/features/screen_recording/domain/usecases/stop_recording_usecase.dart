import '../entities/local_recording.dart';
import '../repositories/screen_recording_repository.dart';

class StopRecordingUsecase {
  StopRecordingUsecase(this._repository);

  final ScreenRecordingRepository _repository;

  Future<LocalRecording> call() {
    return _repository.stop();
  }
}
