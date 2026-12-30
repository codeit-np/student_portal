import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/utils/dio_connection.dart';
import 'package:dio/dio.dart';

class NoticeService {
  static Future<Response> fetchNotices() async {
    final token = StorageController().getToken();
    return DioConnection.dio.get(
      'student/notices',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
}
