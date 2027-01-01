import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/model/reward_model.dart';
import 'package:codeit/services/reward_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class RewardController extends GetxController {
  var isLoading = false.obs;
  var isRedeeming = false.obs;
  var rewardData = Rxn<RewardDashboardData>();

  @override
  void onInit() {
    super.onInit();
    fetchRewards();
  }

  Future<void> fetchRewards() async {
    try {
      isLoading(true);
      final response = await RewardService.fetchRewards();
      if (response.data is Map && response.data['success'] == true) {
        rewardData.value = RewardDashboardData.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
    } catch (e) {
      debugPrint('Fetch rewards error: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<bool> redeemCourse(RedeemableCourseItem item) async {
    try {
      isRedeeming(true);
      final res = await RewardService.redeemCourse(
        courseId: item.courseId,
        mode: item.mode,
        classGroupId: item.classGroupId,
      );
      final msg = (res.data is Map)
          ? res.data['message']?.toString()
          : null;
      await fetchRewards();
      if (Get.isRegistered<CourseController>()) {
        await Get.find<CourseController>().getCourses();
      }
      CustomDialogs.success(
        title: 'Course Redeemed',
        message: msg ?? '${item.courseName} has been added to your courses!',
      );
      return true;
    } on DioException catch (e) {
      final msg = (e.response?.data is Map)
          ? e.response?.data['message']?.toString()
          : null;
      CustomDialogs.quickError(
        message: msg ?? 'Could not redeem this course.',
      );
      return false;
    } finally {
      isRedeeming(false);
    }
  }
}
