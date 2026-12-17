import 'package:codeit/model/attendance_model.dart';
import 'package:codeit/services/attendance_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class AttendanceController extends GetxController {
  var isLoading = false.obs;
  var isActionLoading = false.obs;
  var activeSessions = <StudentAttendance>[].obs;
  var history = <StudentAttendance>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAttendance();
  }

  Future<void> fetchAttendance() async {
    try {
      isLoading(true);
      final response = await AttendanceService.fetchAttendance();
      if (response.data is Map) {
        final parsed = StudentAttendanceResponse.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
        if (parsed.success) {
          activeSessions.value = parsed.activeSessions;
          history.value = parsed.history;
        }
      }
    } catch (e) {
      debugPrint('Fetch attendance error: $e');
    } finally {
      isLoading(false);
    }
  }

  StudentAttendance? activeSessionFor({
    int? classGroupId,
    String? courseName,
  }) {
    for (final session in activeSessions) {
      if (classGroupId != null && session.classGroupId == classGroupId) {
        return session;
      }
      if (courseName != null &&
          courseName.trim().isNotEmpty &&
          (session.courseName?.trim().toLowerCase() ?? '') ==
              courseName.trim().toLowerCase()) {
        return session;
      }
    }
    return null;
  }

  Future<void> joinClassAndOpenMeet({
    required int? admissionId,
    required String? fallbackMeetLink,
    required Future<void> Function(String?) openMeetUrl,
  }) async {
    String? meetUrl = fallbackMeetLink;
    if (admissionId != null) {
      try {
        isActionLoading(true);
        final platformLabel = GetPlatform.isIOS
            ? 'iOS'
            : (GetPlatform.isAndroid ? 'Android' : 'Mobile');
        final response = await AttendanceService.joinClass(
          admissionId,
          device: 'Mobile App',
          platform: platformLabel,
        );
        if (response.data is Map) {
          final data = Map<String, dynamic>.from(response.data as Map);
          final apiMeet = data['meet_link']?.toString();
          if (apiMeet != null && apiMeet.trim().isNotEmpty) {
            meetUrl = apiMeet;
          }
          await fetchAttendance();
        }
      } on DioException catch (e) {
        if (e.response?.statusCode == 422) {
          final msg = (e.response?.data is Map)
              ? e.response?.data['message']?.toString()
              : null;
          CustomDialogs.warning(
            title: 'Class Not Open Yet',
            message: msg?.isNotEmpty == true
                ? msg!
                : 'Live class join opens 15 minutes before start time.',
          );
          return;
        }
        debugPrint('Join attendance DioException: $e');
      } catch (e) {
        debugPrint('Join attendance error: $e');
      } finally {
        isActionLoading(false);
      }
    }
    await openMeetUrl(meetUrl);
  }

  Future<void> endSession(int attendanceId) async {
    try {
      isActionLoading(true);
      final response = await AttendanceService.endClass(attendanceId);
      if (response.data is Map && response.data['success'] == true) {
        await fetchAttendance();
        CustomDialogs.success(
          title: 'Class Ended',
          message: 'Your attendance duration has been recorded.',
        );
      } else {
        CustomDialogs.quickError(message: 'Could not end class session.');
      }
    } catch (e) {
      debugPrint('End attendance error: $e');
      CustomDialogs.quickError(message: 'Failed to end class session.');
    } finally {
      isActionLoading(false);
    }
  }
}
