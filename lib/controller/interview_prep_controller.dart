import 'package:codeit/model/interview_prep_model.dart';
import 'package:codeit/services/interview_prep_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class InterviewPrepController extends GetxController {
  var isLoading = false.obs;
  var isActionLoading = false.obs;
  var selectedBatchId = RxnInt();

  var summary = Rxn<InterviewPrepSummary>();
  var batches = <InterviewPrepBatch>[].obs;
  var tests = <InterviewPrepTest>[].obs;
  var history = <InterviewPrepHistoryItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  Future<void> fetchAll() async {
    await Future.wait([
      fetchTests(),
      fetchHistory(),
    ]);
  }

  Future<void> fetchTests({int? classGroupId}) async {
    try {
      isLoading(true);
      final response = await InterviewPrepService.fetchTests(
        classGroupId: classGroupId ?? selectedBatchId.value,
      );
      if (response.data is Map && response.data['success'] == true) {
        final data = response.data['data'];
        if (data is Map) {
          final map = Map<String, dynamic>.from(data);
          if (map['available_tests'] is Map) {
            summary.value = InterviewPrepSummary.fromJson(
              Map<String, dynamic>.from(map['available_tests'] as Map),
            );
          }
          if (map['class_groups'] is List) {
            batches.value = (map['class_groups'] as List)
                .whereType<Map>()
                .map(
                  (e) => InterviewPrepBatch.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList();
          }
          if (map['exams'] is List) {
            tests.value = (map['exams'] as List)
                .whereType<Map>()
                .map(
                  (e) => InterviewPrepTest.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList();
          }
        }
      }
    } catch (e) {
      debugPrint('Fetch interview prep tests error: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchHistory() async {
    try {
      final response = await InterviewPrepService.fetchHistory();
      if (response.data is Map && response.data['success'] == true) {
        final raw = response.data['data'];
        if (raw is List) {
          history.value = raw
              .whereType<Map>()
              .map(
                (e) => InterviewPrepHistoryItem.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList();
        }
      }
    } catch (e) {
      debugPrint('Fetch interview prep history error: $e');
    }
  }

  Future<void> filterByBatch(int? groupId) async {
    selectedBatchId.value = groupId;
    await fetchTests(classGroupId: groupId);
  }

  Future<InterviewPrepAttemptSession?> startExam(int examId) async {
    try {
      isActionLoading(true);
      final response = await InterviewPrepService.startExam(examId);
      if (response.data is Map && response.data['success'] == true) {
        final raw = response.data['data'];
        if (raw is Map) {
          return InterviewPrepAttemptSession.fromJson(
            Map<String, dynamic>.from(raw),
          );
        }
      }
      final msg = (response.data is Map)
          ? response.data['message']?.toString()
          : null;
      CustomDialogs.quickError(
        message: msg ?? 'Unable to start interview preparation.',
      );
    } on DioException catch (e) {
      final msg = (e.response?.data is Map)
          ? e.response?.data['message']?.toString()
          : null;
      CustomDialogs.quickError(
        message: msg ?? 'Unable to start interview preparation.',
      );
    } finally {
      isActionLoading(false);
    }
    return null;
  }

  Future<int?> submitExam({
    required int examId,
    required Map<int, int> answers,
    required int timeTakenSeconds,
  }) async {
    try {
      isActionLoading(true);
      final response = await InterviewPrepService.submitExam(
        examId: examId,
        answers: answers,
        timeTakenSeconds: timeTakenSeconds,
      );
      if (response.data is Map && response.data['success'] == true) {
        final raw = response.data['data'];
        if (raw is Map) {
          final attemptId = int.tryParse(raw['attempt_id']?.toString() ?? '');
          await fetchAll();
          return attemptId;
        }
      }
      CustomDialogs.quickError(message: 'Could not submit test.');
    } catch (e) {
      CustomDialogs.quickError(message: 'Failed to submit test.');
    } finally {
      isActionLoading(false);
    }
    return null;
  }

  Future<InterviewPrepResult?> fetchResult({
    required int examId,
    required int attemptId,
  }) async {
    try {
      isActionLoading(true);
      final response = await InterviewPrepService.fetchResult(
        examId: examId,
        attemptId: attemptId,
      );
      if (response.data is Map && response.data['success'] == true) {
        final raw = response.data['data'];
        if (raw is Map) {
          return InterviewPrepResult.fromJson(Map<String, dynamic>.from(raw));
        }
      }
    } catch (e) {
      debugPrint('Fetch interview prep result error: $e');
    } finally {
      isActionLoading(false);
    }
    return null;
  }
}
