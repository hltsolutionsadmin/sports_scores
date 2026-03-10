import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';

class JwtStorage {
  JwtStorage(this._secureStorage);

  final FlutterSecureStorage _secureStorage;

  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: AppConstants.storageJwtKey, value: token);
  }

  Future<String?> readToken() async {
    return _secureStorage.read(key: AppConstants.storageJwtKey);
  }

  Future<void> clearToken() async {
    await _secureStorage.delete(key: AppConstants.storageJwtKey);
  }
}
