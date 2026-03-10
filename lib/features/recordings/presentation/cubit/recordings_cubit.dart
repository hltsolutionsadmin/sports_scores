import 'package:bloc/bloc.dart';

import '../../domain/usecases/get_recordings_usecase.dart';
import 'recordings_state.dart';

class RecordingsCubit extends Cubit<RecordingsState> {
  RecordingsCubit({required GetRecordingsUsecase getRecordingsUsecase})
      : _getRecordingsUsecase = getRecordingsUsecase,
        super(const RecordingsInitial());

  final GetRecordingsUsecase _getRecordingsUsecase;

  Future<void> fetch() async {
    emit(const RecordingsLoading());
    try {
      final list = await _getRecordingsUsecase();
      emit(RecordingsSuccess(items: list));
    } catch (e) {
      emit(RecordingsFailure(message: e.toString()));
    }
  }
}
