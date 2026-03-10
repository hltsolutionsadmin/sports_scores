import 'dart:io';

import '../repositories/upload_recording_repository.dart';

class UploadRecordingUsecase {
  UploadRecordingUsecase(this._repository);

  final UploadRecordingRepository _repository;

  Future<void> call({required File file, required void Function(int sent, int total) onProgress}) {
    return _repository.upload(file: file, onProgress: onProgress);
  }
}
