import 'dart:io';

import 'package:ed_screen_recorder/ed_screen_recorder.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

abstract class ScreenRecordingDataSource {
  Future<File> start({required String fileName});

  Future<void> pause();

  Future<void> resume();

  Future<File> stop();
}

class ScreenRecordingDataSourceImpl implements ScreenRecordingDataSource {
  ScreenRecordingDataSourceImpl() : _recorder = EdScreenRecorder();

  final EdScreenRecorder _recorder;

  File? _lastFile;
  String? _expectedOutputPath;

  Future<(int width, int height)> _screenSize() async {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final size = view.physicalSize / view.devicePixelRatio;
    return (size.width.round(), size.height.round());
  }

  Future<File?> _waitForFile(String path) async {
    final file = File(path);
    for (var i = 0; i < 10; i++) {
      final exists = await file.exists();
      if (exists) {
        final len = await file.length();
        if (len > 0) return file;
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    return null;
  }

  @override
  Future<File> start({required String fileName}) async {
    final dir = await getApplicationDocumentsDirectory();
    _expectedOutputPath = '${dir.path}/$fileName.mp4';
    final (width, height) = await _screenSize();
    final res = await _recorder.startRecordScreen(
      fileName: fileName,
      dirPathToSave: dir.path,
      width: width,
      height: height,
      audioEnable: false,
    );

    final file = res.file;
    if (file.path.isEmpty) {
      throw StateError(res.message ?? 'Failed to start recording');
    }

    _lastFile = file;
    return file;
  }

  @override
  Future<void> pause() async {
    final ok = await _recorder.pauseRecord();
    if (!ok) {
      throw StateError('Failed to pause recording');
    }
  }

  @override
  Future<void> resume() async {
    final ok = await _recorder.resumeRecord();
    if (!ok) {
      throw StateError('Failed to resume recording');
    }
  }

  @override
  Future<File> stop() async {
    final res = await _recorder.stopRecord();

    final candidate = res.file;
    if (candidate.path.isNotEmpty) {
      final confirmed = await _waitForFile(candidate.path);
      if (confirmed != null) {
        _lastFile = confirmed;
        return confirmed;
      }
    }

    final expected = _expectedOutputPath;
    if (expected != null && expected.isNotEmpty) {
      final confirmed = await _waitForFile(expected);
      if (confirmed != null) {
        _lastFile = confirmed;
        return confirmed;
      }
    }

    final cached = _lastFile;
    if (cached != null && cached.path.isNotEmpty) {
      final confirmed = await _waitForFile(cached.path);
      if (confirmed != null) return confirmed;
    }

    throw StateError(res.message ?? 'Failed to stop recording');
  }
}
