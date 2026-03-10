import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../constants/app_constants.dart';
import '../network/dio_client.dart';
import 'jwt_storage.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/recordings/data/datasources/recordings_remote_datasource.dart';
import '../../features/recordings/data/repositories/recordings_repository_impl.dart';
import '../../features/recordings/domain/repositories/recordings_repository.dart';
import '../../features/recordings/domain/usecases/get_recordings_usecase.dart';
import '../../features/recordings/presentation/cubit/recordings_cubit.dart';
import '../../features/screen_recording/data/datasources/screen_recording_datasource.dart';
import '../../features/screen_recording/data/repositories/screen_recording_repository_impl.dart';
import '../../features/screen_recording/domain/repositories/screen_recording_repository.dart';
import '../../features/screen_recording/domain/usecases/pause_recording_usecase.dart';
import '../../features/screen_recording/domain/usecases/resume_recording_usecase.dart';
import '../../features/screen_recording/domain/usecases/start_recording_usecase.dart';
import '../../features/screen_recording/domain/usecases/stop_recording_usecase.dart';
import '../../features/screen_recording/presentation/cubit/screen_recording_cubit.dart';
import '../../features/upload_recording/data/datasources/upload_recording_remote_datasource.dart';
import '../../features/upload_recording/data/repositories/upload_recording_repository_impl.dart';
import '../../features/upload_recording/domain/repositories/upload_recording_repository.dart';
import '../../features/upload_recording/domain/usecases/upload_recording_usecase.dart';
import '../../features/upload_recording/presentation/cubit/upload_recording_cubit.dart';
import '../../features/match_session/presentation/cubit/match_session_cubit.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  sl.registerLazySingleton(() => const FlutterSecureStorage());
  sl.registerLazySingleton(() => JwtStorage(sl()));
  sl.registerLazySingleton(() => DioClient(sl()));
  sl.registerLazySingleton<Dio>(() => sl<DioClient>().create());

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AppConstants.useDummyData
        ? DummyAuthRemoteDataSourceImpl()
        : AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remote: sl(), jwtStorage: sl()),
  );
  sl.registerLazySingleton(() => LoginUsecase(sl()));
  sl.registerLazySingleton(() => RegisterUsecase(sl()));
  sl.registerLazySingleton(() => LogoutUsecase(sl()));
  sl.registerFactory(
    () => AuthCubit(
      loginUsecase: sl(),
      registerUsecase: sl(),
      logoutUsecase: sl(),
      jwtStorage: sl(),
    ),
  );

  sl.registerLazySingleton<ScreenRecordingDataSource>(
    () => ScreenRecordingDataSourceImpl(),
  );
  sl.registerLazySingleton<ScreenRecordingRepository>(
    () => ScreenRecordingRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => StartRecordingUsecase(sl()));
  sl.registerLazySingleton(() => PauseRecordingUsecase(sl()));
  sl.registerLazySingleton(() => ResumeRecordingUsecase(sl()));
  sl.registerLazySingleton(() => StopRecordingUsecase(sl()));
  sl.registerFactory(
    () => ScreenRecordingCubit(
      startUsecase: sl(),
      pauseUsecase: sl(),
      resumeUsecase: sl(),
      stopUsecase: sl(),
    ),
  );

  sl.registerLazySingleton<RecordingsRemoteDataSource>(
    () => AppConstants.useDummyData
        ? DummyRecordingsRemoteDataSourceImpl()
        : RecordingsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<RecordingsRepository>(
    () => RecordingsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetRecordingsUsecase(sl()));
  sl.registerFactory(() => RecordingsCubit(getRecordingsUsecase: sl()));

  sl.registerLazySingleton<UploadRecordingRemoteDataSource>(
    () => AppConstants.useDummyData
        ? DummyUploadRecordingRemoteDataSourceImpl()
        : UploadRecordingRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<UploadRecordingRepository>(
    () => UploadRecordingRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => UploadRecordingUsecase(sl()));
  sl.registerFactory(() => UploadRecordingCubit(uploadRecordingUsecase: sl()));

  if (!sl.isRegistered<MatchSessionCubit>()) {
    sl.registerFactory(() => MatchSessionCubit());
  }
}
