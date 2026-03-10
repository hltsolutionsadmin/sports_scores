import '../../domain/entities/recording.dart';
import '../../domain/repositories/recordings_repository.dart';
import '../datasources/recordings_remote_datasource.dart';

class RecordingsRepositoryImpl implements RecordingsRepository {
  RecordingsRepositoryImpl(this._remote);

  final RecordingsRemoteDataSource _remote;

  @override
  Future<List<Recording>> getRecordings() {
    return _remote.getRecordings();
  }
}
