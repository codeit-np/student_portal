import 'dart:io';

import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/utils/dio_connection.dart';
import 'package:dio/dio.dart';

class MentorMessageService {
  static Options _authOptions() {
    final token = StorageController().getToken();
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  static Future<Response> fetchMessages({int? classGroupId}) async {
    return DioConnection.dio.get(
      'mentor-messages',
      queryParameters: {
        'class_group_id': ?classGroupId,
      },
      options: _authOptions(),
    );
  }

  static Future<Response> sendMessage({
    required int classGroupId,
    required String message,
    File? attachment,
  }) async {
    final token = StorageController().getToken();
    if (attachment == null) {
      return DioConnection.dio.post(
        'mentor-messages/$classGroupId',
        data: {'message': message},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    }

    final formData = FormData.fromMap({
      'message': message,
      'attachment': await MultipartFile.fromFile(
        attachment.path,
        filename: attachment.path.split('/').last,
      ),
    });

    return DioConnection.dio.post(
      'mentor-messages/$classGroupId',
      data: formData,
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
        contentType: 'multipart/form-data',
      ),
    );
  }
}
