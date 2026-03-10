import '../entities/recording.dart';
import '../repositories/recordings_repository.dart';

class GetRecordingsUsecase {
  GetRecordingsUsecase(this._repository);

  final RecordingsRepository _repository;

  Future<List<Recording>> call() {
    return _repository.getRecordings();
  }
}
