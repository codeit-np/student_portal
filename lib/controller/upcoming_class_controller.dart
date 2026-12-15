import 'dart:convert';

import 'package:codeit/model/upcoming_class_model.dart';
import 'package:codeit/services/upcoming_class_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class UpcomingClassController extends GetxController {
  var isLoading = false.obs;
  var upcomingClasses = UpcomingClassesModel(sucess: false, data: []).obs;

  Future<void> getUpcomingClasses() async {
    try {
      isLoading(true);
      final response = await UpcomingClassService.fetchUpcomingClasses();
      final raw = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
      if (raw is! Map) {
        throw FormatException('Unexpected response format: ${raw.runtimeType}');
      }
      final result = UpcomingClassesModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
      if (result.sucess == true || result.data.isNotEmpty) {
        upcomingClasses.value = result;
      }
    } on DioException catch (e) {
      debugPrint(
        "Upcoming classes DioException (${e.response?.statusCode}): ${e.response?.data ?? e.message}",
      );
      final serverMsg = (e.response?.data is Map)
          ? (e.response?.data['message']?.toString())
          : null;
      CustomDialogs.quickError(
        message: serverMsg?.isNotEmpty == true
            ? serverMsg!
            : "Failed to load upcoming batches (${e.response?.statusCode ?? e.type.name})",
      );
    } catch (e) {
      debugPrint("Upcoming classes error: $e");
      CustomDialogs.quickError(message: "Failed to load upcoming batches: $e");
    } finally {
      isLoading(false);
    }
  }

  @override
  void onInit() {
    super.onInit();
    getUpcomingClasses();
  }
}
