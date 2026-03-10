import '../../../../core/utils/jwt_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.remote, required this.jwtStorage});

  final AuthRemoteDataSource remote;
  final JwtStorage jwtStorage;

  @override
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final token = (await remote.login(email: email, password: password)).token;
    await jwtStorage.saveToken(token);
    return token;
  }

  @override
  Future<String> register({
    required String email,
    required String password,
  }) async {
    final token = (await remote.register(
      email: email,
      password: password,
    )).token;
    await jwtStorage.saveToken(token);
    return token;
  }

  @override
  Future<void> logout() async {
    await jwtStorage.clearToken();
  }

  @override
  Future<User?> me() async {
    final token = await jwtStorage.readToken();
    if (token == null || token.isEmpty) return null;
    return const User(id: 'local', email: '');
  }
}
