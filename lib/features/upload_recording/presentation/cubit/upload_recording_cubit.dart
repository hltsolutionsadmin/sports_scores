import 'dart:io';

import 'package:bloc/bloc.dart';

import '../../domain/usecases/upload_recording_usecase.dart';
import 'upload_recording_state.dart';

class UploadRecordingCubit extends Cubit<UploadRecordingState> {
  UploadRecordingCubit({required UploadRecordingUsecase uploadRecordingUsecase})
      : _uploadRecordingUsecase = uploadRecordingUsecase,
        super(const UploadRecordingInitial());

  final UploadRecordingUsecase _uploadRecordingUsecase;

  Future<void> upload(File file) async {
    emit(const UploadRecordingLoading(progress: 0));
    try {
      await _uploadRecordingUsecase(
        file: file,
        onProgress: (sent, total) {
          if (total <= 0) return;
          final p = sent / total;
          emit(UploadRecordingLoading(progress: p.clamp(0, 1)));
        },
      );
      emit(const UploadRecordingSuccess());
    } catch (e) {
      emit(UploadRecordingFailure(message: e.toString()));
    }
  }

  void reset() {
    emit(const UploadRecordingInitial());
  }
}
