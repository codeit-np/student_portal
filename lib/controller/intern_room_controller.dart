import 'package:codeit/model/intern_room_model.dart';
import 'package:codeit/services/intern_room_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class InternRoomController extends GetxController {
  var isLoading = false.obs;
  var isActionLoading = false.obs;
  var selectedBatchFilterId = RxnInt();

  var joinedBatches = 0.obs;
  var activeClockIn = 0.obs;
  var daysAttended = 0.obs;
  var totalMinutes = 0.obs;
  var batches = <InternBatch>[].obs;
  var history = <InternLogItem>[].obs;
  var certificateRequests = <InternCertificateReq>[].obs;
  var documentTypes = <String, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInternRoom();
  }

  Future<void> fetchInternRoom({int? batchFilterId}) async {
    try {
      isLoading(true);
      final response = await InternRoomService.fetchInternRoom(
        internGroupId: batchFilterId ?? selectedBatchFilterId.value,
      );
      if (response.data is Map && response.data['success'] == true) {
        final parsed = InternRoomResponse.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
        joinedBatches.value = parsed.joinedBatches;
        activeClockIn.value = parsed.activeClockIn;
        daysAttended.value = parsed.daysAttended;
        totalMinutes.value = parsed.totalMinutes;
        batches.value = parsed.batches;
        history.value = parsed.history;
        certificateRequests.value = parsed.certificateRequests;
        documentTypes.value = parsed.documentTypes;
      }
    } catch (e) {
      debugPrint('Fetch intern room error: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> clockIn(int internGroupId) async {
    try {
      isActionLoading(true);
      final res = await InternRoomService.clockIn(internGroupId);
      final msg = (res.data is Map)
          ? res.data['message']?.toString()
          : null;
      await fetchInternRoom();
      CustomDialogs.success(
        title: 'Clocked In',
        message: msg ?? 'Internship session started.',
      );
    } on DioException catch (e) {
      final msg = (e.response?.data is Map)
          ? e.response?.data['message']?.toString()
          : null;
      CustomDialogs.warning(
        title: 'Cannot Clock In',
        message: msg ?? 'Unable to clock in right now.',
      );
    } finally {
      isActionLoading(false);
    }
  }

  Future<void> clockOut(int internGroupId, {String? note}) async {
    try {
      isActionLoading(true);
      final res = await InternRoomService.clockOut(internGroupId, note: note);
      final msg = (res.data is Map)
          ? res.data['message']?.toString()
          : null;
      await fetchInternRoom();
      CustomDialogs.success(
        title: 'Clocked Out',
        message: msg ?? 'Internship session ended.',
      );
    } on DioException catch (e) {
      final msg = (e.response?.data is Map)
          ? e.response?.data['message']?.toString()
          : null;
      CustomDialogs.quickError(message: msg ?? 'Unable to clock out.');
    } finally {
      isActionLoading(false);
    }
  }

  Future<bool> requestCertificate({
    required int internGroupId,
    required String documentType,
    String? studentNote,
  }) async {
    try {
      isActionLoading(true);
      final res = await InternRoomService.requestCertificate(
        internGroupId: internGroupId,
        documentType: documentType,
        studentNote: studentNote,
      );
      final msg = (res.data is Map)
          ? res.data['message']?.toString()
          : null;
      await fetchInternRoom();
      CustomDialogs.success(
        title: 'Request Submitted',
        message: msg ?? 'Your certificate request has been submitted.',
      );
      return true;
    } on DioException catch (e) {
      final msg = (e.response?.data is Map)
          ? e.response?.data['message']?.toString()
          : null;
      CustomDialogs.quickError(
        message: msg ?? 'Failed to submit certificate request.',
      );
      return false;
    } finally {
      isActionLoading(false);
    }
  }
}
