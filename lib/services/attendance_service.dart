import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/utils/dio_connection.dart';
import 'package:dio/dio.dart';

class AttendanceService {
  static Options _authOptions() {
    final token = StorageController().getToken();
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  static Future<Response> fetchAttendance() async {
    return DioConnection.dio.get(
      'student/attendance',
      options: _authOptions(),
    );
  }

  static Future<Response> fetchAttendanceReport(int classGroupId) async {
    return DioConnection.dio.get(
      'student/attendance/report/$classGroupId',
      options: _authOptions(),
    );
  }

  static Future<Response> joinClass(
    int admissionId, {
    required String device,
    required String platform,
  }) async {
    return DioConnection.dio.post(
      'student/attendance/join/$admissionId',
      data: {'device': device, 'platform': platform},
      options: _authOptions(),
    );
  }

  static Future<Response> endClass(int attendanceId) async {
    return DioConnection.dio.post(
      'student/attendance/end/$attendanceId',
      options: _authOptions(),
    );
  }
}
