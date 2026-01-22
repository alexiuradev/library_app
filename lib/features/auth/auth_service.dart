import 'package:dio/dio.dart';
import '/core/api_client.dart';

class AuthService {
  Future<void> login(String email, String password) async {
    final response = await ApiClient.dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    print(response.data);

    final token = response.data['token'] as String;
    await ApiClient.storage.write(key: 'jwt', value: token);
  }

  Future<void> logout() async {
    await ApiClient.storage.delete(key: 'jwt');
  }
}
