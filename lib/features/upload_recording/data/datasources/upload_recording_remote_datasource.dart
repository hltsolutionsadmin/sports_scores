import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';

abstract class UploadRecordingRemoteDataSource {
  Future<void> upload({
    required File file,
    required void Function(int sent, int total) onProgress,
  });
}

class UploadRecordingRemoteDataSourceImpl
    implements UploadRecordingRemoteDataSource {
  UploadRecordingRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<void> upload({
    required File file,
    required void Function(int sent, int total) onProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
    });

    await _dio.post(
      ApiEndpoints.uploadRecording,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
      onSendProgress: onProgress,
    );
  }
}

class DummyUploadRecordingRemoteDataSourceImpl
    implements UploadRecordingRemoteDataSource {
  @override
  Future<void> upload({
    required File file,
    required void Function(int sent, int total) onProgress,
  }) async {
    const total = 100;
    var sent = 0;

    while (sent < total) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      sent += 12;
      if (sent > total) sent = total;
      onProgress(sent, total);
    }

    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}
