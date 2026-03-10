class AuthResponseModel {
  AuthResponseModel({required this.token});

  final String token;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(token: (json['token'] ?? '') as String);
  }
}
