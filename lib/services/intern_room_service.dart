import 'dart:typed_data';

import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/utils/dio_connection.dart';
import 'package:dio/dio.dart';

class InternRoomService {
  static Options _authOptions({ResponseType responseType = ResponseType.json}) {
    final token = StorageController().getToken();
    return Options(
      headers: {'Authorization': 'Bearer $token'},
      responseType: responseType,
    );
  }

  static Future<Response> fetchInternRoom({int? internGroupId}) async {
    return DioConnection.dio.get(
      'intern-room',
      queryParameters: {
        'intern_group_id': ?internGroupId,
      },
      options: _authOptions(),
    );
  }

  static Future<Response> clockIn(int internGroupId) async {
    return DioConnection.dio.post(
      'intern-room/$internGroupId/clock-in',
      options: _authOptions(),
    );
  }

  static Future<Response> clockOut(int internGroupId, {String? note}) async {
    return DioConnection.dio.post(
      'intern-room/$internGroupId/clock-out',
      data: {
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
      options: _authOptions(),
    );
  }

  static Future<Response> requestCertificate({
    required int internGroupId,
    required String documentType,
    String? studentNote,
  }) async {
    return DioConnection.dio.post(
      'intern-room/$internGroupId/request-certificate',
      data: {
        'document_type': documentType,
        if (studentNote != null && studentNote.trim().isNotEmpty)
          'student_note': studentNote.trim(),
      },
      options: _authOptions(),
    );
  }

  static Future<Uint8List> downloadExportPdf({int? internGroupId}) async {
    final res = await DioConnection.dio.get<List<int>>(
      'intern-room/export-pdf',
      queryParameters: {
        'intern_group_id': ?internGroupId,
      },
      options: _authOptions(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(res.data ?? []);
  }

  static Future<Uint8List> downloadCertificatePdf({
    required int requestId,
    required String docType,
  }) async {
    final res = await DioConnection.dio.get<List<int>>(
      'intern-room/certificate-request/$requestId/download/$docType',
      options: _authOptions(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(res.data ?? []);
  }
}
