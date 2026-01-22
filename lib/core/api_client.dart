import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: kIsWeb
          ? 'http://localhost:8080/api/v1'
          : 'http://127.0.0.1:8080/api/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  static final storage = const FlutterSecureStorage();

  static void setup() {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.read(key: 'jwt');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (e, handler) {
        print("DIO ERROR: ${e.message}");
        print("DIO RESPONSE: ${e.response?.data}");
        return handler.next(e);
      },
    ));
  }
}
