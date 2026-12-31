import 'dart:async';
import 'dart:io';

import 'package:codeit/controller/googlemeet_controller.dart';
import 'package:codeit/model/mentor_message_model.dart';
import 'package:codeit/services/mentor_message_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class MentorMessageController extends GetxController {
  var isLoading = false.obs;
  var isSending = false.obs;
  var classGroups = <MentorBatchGroup>[].obs;
  var messages = <MentorMessageItem>[].obs;
  var selectedGroupId = RxnInt();
  var mentorStatus = 'offline'.obs;
  var errorMessage = RxnString();

  Timer? _pollTimer;
  bool _isPolling = false;

  MentorBatchGroup? get selectedGroup {
    final id = selectedGroupId.value;
    if (id == null || classGroups.isEmpty) return null;
    for (final g in classGroups) {
      if (g.id == id) return g;
    }
    return classGroups.first;
  }

  @override
  void onInit() {
    super.onInit();
    fetchMessages();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => fetchMessages(silent: true),
    );
  }

  @override
  void onClose() {
    _pollTimer?.cancel();
    super.onClose();
  }

  Future<void> fetchMessages({bool silent = false}) async {
    if (silent && _isPolling) return;
    _isPolling = true;
    try {
      if (!silent) {
        isLoading(true);
        errorMessage.value = null;
      }
      final response = await MentorMessageService.fetchMessages(
        classGroupId: selectedGroupId.value,
      );
      if (response.data is Map) {
        final rawMap = Map<String, dynamic>.from(response.data as Map);
        final parsed = MentorMessagesResponse.fromJson(rawMap);
        debugPrint(
          'MentorMessages API: keys=${rawMap.keys.toList()}, selected=${parsed.selectedGroupId}, groups=${parsed.classGroups.length}, msgs=${parsed.messages.length}',
        );
        var resolvedGroups = parsed.classGroups;
        if (resolvedGroups.isEmpty &&
            Get.isRegistered<GoogleMeetController>()) {
          final live = Get.find<GoogleMeetController>().liveClasses;
          resolvedGroups = live
              .where((d) => d.id != null)
              .map(
                (d) => MentorBatchGroup(
                  id: d.id!,
                  name: d.courseName?.trim().isNotEmpty == true
                      ? d.courseName!.trim()
                      : 'Batch #${d.id}',
                  courseName: d.courseName,
                  mentorName: d.mentorName,
                  mentorStatus: parsed.mentorStatus,
                  unreadCount: 0,
                ),
              )
              .toList();
        }

        classGroups.value = resolvedGroups;
        if (parsed.messages.isNotEmpty || !silent || messages.isEmpty) {
          messages.value = parsed.messages;
        }
        errorMessage.value = null;
        if (selectedGroupId.value == null) {
          if (parsed.selectedGroupId != null) {
            selectedGroupId.value = parsed.selectedGroupId;
          } else if (resolvedGroups.isNotEmpty) {
            selectedGroupId.value = resolvedGroups.first.id;
            if (!silent) {
              unawaited(fetchMessages(silent: true));
            }
          }
        }
        mentorStatus.value = selectedGroup?.mentorStatus ?? parsed.mentorStatus;
      }
    } catch (e, st) {
      debugPrint('Fetch mentor messages error: $e\n$st');
      if (!silent) {
        errorMessage.value = 'Could not load messages. Pull to retry.';
      }
    } finally {
      _isPolling = false;
      if (!silent) isLoading(false);
    }
  }

  Future<void> selectGroup(int groupId) async {
    selectedGroupId.value = groupId;
    messages.clear();
    await fetchMessages();
  }

  Future<bool> sendMessage({
    required String text,
    File? attachment,
  }) async {
    final groupId = selectedGroupId.value;
    if (groupId == null) return false;
    final trimmed = text.trim();
    if (trimmed.isEmpty && attachment == null) {
      CustomDialogs.warning(
        title: 'Message Required',
        message: 'Please enter a message or attach a file.',
      );
      return false;
    }

    try {
      isSending(true);
      await MentorMessageService.sendMessage(
        classGroupId: groupId,
        message: trimmed,
        attachment: attachment,
      );
      messages.add(
        MentorMessageItem(
          id: 0,
          senderType: 'student',
          senderName: 'You',
          message: trimmed,
          attachmentUrl: null,
          time: 'Just now',
        ),
      );
      await fetchMessages(silent: true);
      return true;
    } on DioException catch (e) {
      debugPrint(
        'Send mentor message DioException (${e.response?.statusCode}): ${e.response?.data}',
      );
      String? msg;
      final data = e.response?.data;
      if (data is Map) {
        msg = data['message']?.toString();
        if ((msg == null || msg.isEmpty) && data['errors'] is Map) {
          final errs = (data['errors'] as Map).values.first;
          if (errs is List && errs.isNotEmpty) {
            msg = errs.first?.toString();
          }
        }
      }
      CustomDialogs.quickError(
        message: msg?.isNotEmpty == true ? msg! : 'Failed to send message.',
      );
      return false;
    } catch (e) {
      CustomDialogs.quickError(message: 'Failed to send message.');
      return false;
    } finally {
      isSending(false);
    }
  }
}
