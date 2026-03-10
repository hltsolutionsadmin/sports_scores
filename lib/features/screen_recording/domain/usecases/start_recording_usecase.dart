import '../entities/local_recording.dart';
import '../repositories/screen_recording_repository.dart';

class StartRecordingUsecase {
  StartRecordingUsecase(this._repository);

  final ScreenRecordingRepository _repository;

  Future<LocalRecording> call({required String fileName}) {
    return _repository.start(fileName: fileName);
  }
}
