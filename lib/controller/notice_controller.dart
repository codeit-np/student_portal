import 'package:codeit/model/notice_model.dart';
import 'package:codeit/services/notice_service.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class NoticeController extends GetxController {
  var isLoading = false.obs;
  var notices = <StudentNotice>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotices();
  }

  Future<void> fetchNotices() async {
    try {
      isLoading(true);
      final response = await NoticeService.fetchNotices();
      if (response.data is Map && response.data['success'] == true) {
        final raw = response.data['notices'];
        if (raw is List) {
          notices.value = raw
              .whereType<Map>()
              .map((e) => StudentNotice.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('Fetch notices error: $e');
    } finally {
      isLoading(false);
    }
  }
}
