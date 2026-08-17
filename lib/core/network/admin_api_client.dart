import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AdminApiClient {
  final Dio dio;

  AdminApiClient() : dio = Dio(BaseOptions(
    baseUrl: '${ApiService.baseUrl}/admin/',
    connectTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 60),
    headers: {
      'Accept': 'application/json',
    },
  )) {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = AuthService.token;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ));
  }
}
