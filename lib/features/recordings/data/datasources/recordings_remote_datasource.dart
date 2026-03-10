import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../models/recording_model.dart';

abstract class RecordingsRemoteDataSource {
  Future<List<RecordingModel>> getRecordings();
}

class RecordingsRemoteDataSourceImpl implements RecordingsRemoteDataSource {
  RecordingsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<RecordingModel>> getRecordings() async {
    final res = await _dio.get(ApiEndpoints.recordings);
    final data = res.data;

    if (data is List) {
      return data
          .map((e) => RecordingModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    if (data is Map<String, dynamic>) {
      final list = (data['data'] ?? data['recordings'] ?? []) as List;
      return list
          .map((e) => RecordingModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return [];
  }
}

class DummyRecordingsRemoteDataSourceImpl
    implements RecordingsRemoteDataSource {
  @override
  Future<List<RecordingModel>> getRecordings() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final now = DateTime.now();

    return [
      RecordingModel(
        id: '1',
        url:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        durationSeconds: 596,
        sizeBytes: 18 * 1024 * 1024,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      RecordingModel(
        id: '2',
        url:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
        durationSeconds: 653,
        sizeBytes: 22 * 1024 * 1024,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      RecordingModel(
        id: '3',
        url:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/Sintel.mp4',
        durationSeconds: 888,
        sizeBytes: 35 * 1024 * 1024,
        createdAt: now.subtract(const Duration(days: 7)),
      ),
    ];
  }
}
