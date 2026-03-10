import 'dart:io';

abstract class UploadRecordingRepository {
  Future<void> upload({required File file, required void Function(int sent, int total) onProgress});
}
