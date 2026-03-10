import 'dart:io';

import '../../domain/repositories/upload_recording_repository.dart';
import '../datasources/upload_recording_remote_datasource.dart';

class UploadRecordingRepositoryImpl implements UploadRecordingRepository {
  UploadRecordingRepositoryImpl(this._remote);

  final UploadRecordingRemoteDataSource _remote;

  @override
  Future<void> upload({required File file, required void Function(int sent, int total) onProgress}) {
    return _remote.upload(file: file, onProgress: onProgress);
  }
}
