import 'package:bloc/bloc.dart';

import '../../../../core/utils/jwt_storage.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required LoginUsecase loginUsecase,
    required RegisterUsecase registerUsecase,
    required LogoutUsecase logoutUsecase,
    required JwtStorage jwtStorage,
  })  : _loginUsecase = loginUsecase,
        _registerUsecase = registerUsecase,
        _logoutUsecase = logoutUsecase,
        _jwtStorage = jwtStorage,
        super(const AuthInitial());

  final LoginUsecase _loginUsecase;
  final RegisterUsecase _registerUsecase;
  final LogoutUsecase _logoutUsecase;
  final JwtStorage _jwtStorage;

  Future<void> login({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      final token = await _loginUsecase(email: email, password: password);
      emit(AuthSuccess(token: token));
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }
  }

  Future<void> register({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      final token = await _registerUsecase(email: email, password: password);
      emit(AuthSuccess(token: token));
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }
  }

  Future<void> logout() async {
    emit(const AuthLoading());
    try {
      await _logoutUsecase();
      emit(const AuthInitial());
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }
  }

  Future<bool> hasToken() async {
    final token = await _jwtStorage.readToken();
    return token != null && token.isNotEmpty;
  }
}
