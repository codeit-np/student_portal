import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/utils/dio_connection.dart';
import 'package:dio/dio.dart';

class InterviewPrepService {
  static Options _authOptions() {
    final token = StorageController().getToken();
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  static Future<Response> fetchTests({int? classGroupId}) async {
    return DioConnection.dio.get(
      'tests',
      queryParameters: {
        'class_group': ?classGroupId,
      },
      options: _authOptions(),
    );
  }

  static Future<Response> fetchHistory() async {
    return DioConnection.dio.get(
      'history',
      options: _authOptions(),
    );
  }

  static Future<Response> startExam(int examId) async {
    return DioConnection.dio.get(
      'exams/$examId',
      options: _authOptions(),
    );
  }

  static Future<Response> submitExam({
    required int examId,
    required Map<int, int> answers,
    required int timeTakenSeconds,
  }) async {
    return DioConnection.dio.post(
      'submit/$examId',
      data: {
        'answers': answers.map((k, v) => MapEntry(k.toString(), v)),
        'time_taken': timeTakenSeconds,
      },
      options: _authOptions(),
    );
  }

  static Future<Response> fetchResult({
    required int examId,
    required int attemptId,
  }) async {
    return DioConnection.dio.get(
      'tests/$examId/results/$attemptId',
      options: _authOptions(),
    );
  }
}
