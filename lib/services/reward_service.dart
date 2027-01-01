import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/utils/dio_connection.dart';
import 'package:dio/dio.dart';

class RewardService {
  static Options _authOptions() {
    final token = StorageController().getToken();
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  static Future<Response> fetchRewards() async {
    return DioConnection.dio.get(
      'rewards',
      options: _authOptions(),
    );
  }

  static Future<Response> redeemCourse({
    required int courseId,
    required String mode,
    int? classGroupId,
  }) async {
    return DioConnection.dio.post(
      'rewards/redeem',
      data: {
        'course_id': courseId,
        'mode': mode,
        'class_group_id': ?classGroupId,
      },
      options: _authOptions(),
    );
  }
}
