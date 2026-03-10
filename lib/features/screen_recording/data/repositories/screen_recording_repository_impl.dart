import '../../domain/entities/local_recording.dart';
import '../../domain/repositories/screen_recording_repository.dart';
import '../datasources/screen_recording_datasource.dart';

class ScreenRecordingRepositoryImpl implements ScreenRecordingRepository {
  ScreenRecordingRepositoryImpl(this._dataSource);

  final ScreenRecordingDataSource _dataSource;

  @override
  Future<LocalRecording> start({required String fileName}) async {
    final file = await _dataSource.start(fileName: fileName);
    return LocalRecording(path: file.path, createdAt: DateTime.now());
  }

  @override
  Future<void> pause() => _dataSource.pause();

  @override
  Future<void> resume() => _dataSource.resume();

  @override
  Future<LocalRecording> stop() async {
    final file = await _dataSource.stop();
    return LocalRecording(path: file.path, createdAt: DateTime.now());
  }
}
