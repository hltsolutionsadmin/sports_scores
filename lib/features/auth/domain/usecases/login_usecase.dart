import '../repositories/auth_repository.dart';

class LoginUsecase {
  LoginUsecase(this._repository);

  final AuthRepository _repository;

  Future<String> call({required String email, required String password}) {
    return _repository.login(email: email, password: password);
  }
}
