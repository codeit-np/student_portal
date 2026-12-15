import 'package:dio/dio.dart';

class DioConnection {
  static final dio = Dio(
    BaseOptions(
      baseUrl: "https://codeit.com.np/api/",
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 20),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    ),
  );
}
