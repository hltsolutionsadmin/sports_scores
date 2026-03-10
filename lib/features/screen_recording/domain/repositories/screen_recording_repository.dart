import '../entities/local_recording.dart';

abstract class ScreenRecordingRepository {
  Future<LocalRecording> start({required String fileName});

  Future<void> pause();

  Future<void> resume();

  Future<LocalRecording> stop();
}
