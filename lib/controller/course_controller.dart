import 'dart:async';

import 'package:codeit/model/course_model.dart';
import 'package:codeit/model/course_note_model.dart';
import 'package:codeit/model/courses_model.dart';
import 'package:codeit/services/course_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:get/get.dart';

class CourseController extends GetxController {
  var isLoading = false.obs;
  var isNotesLoading = false.obs;
  var courses = CoursesModel(success: false, data: []).obs;
  var course = CourseModel(success: false, courseDetails: null).obs;
  var courseNotes = <CourseNote>[].obs;
  var activeCourses = 0.obs;

  Future<void> getCourses() async {
    try {
      isLoading(true);
      final response = await CourseService.fetchCourses();
      final result = CoursesModel.fromJson(response.data);
      activeCourses.value = result.data
          .where((course) => course.status?.toLowerCase() == "approved")
          .length;
      if (result.success == true) {
        courses.value = result;
      }
    } catch (_) {
      CustomDialogs.quickError(message: "Failed to load courses");
    } finally {
      isLoading(false);
    }
  }

  Future<void> getCourse(int enrollmentId) async {
    try {
      isLoading(true);
      courseNotes.clear();
      unawaited(getCourseNotes(enrollmentId));
      final response = await CourseService.fetchCourse(enrollmentId);
      final data = CourseModel.fromJson(response.data);
      if (data.success == true) {
        course.value = data;
      }
    } catch (_) {
      CustomDialogs.quickError(message: "Failed to load course details");
    } finally {
      isLoading(false);
    }
  }

  Future<void> getCourseNotes(int enrollmentId) async {
    try {
      isNotesLoading(true);
      final response = await CourseService.fetchCourseNotes(enrollmentId);
      if (response.data is Map) {
        final parsed = CourseNotesModel.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
        if (parsed.success || parsed.notes.isNotEmpty) {
          courseNotes.value = parsed.notes;
        } else {
          courseNotes.clear();
        }
      }
    } catch (_) {
      courseNotes.clear();
    } finally {
      isNotesLoading(false);
    }
  }
}
