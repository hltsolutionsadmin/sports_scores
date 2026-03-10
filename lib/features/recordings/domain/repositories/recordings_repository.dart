import '../entities/recording.dart';

abstract class RecordingsRepository {
  Future<List<Recording>> getRecordings();
}
