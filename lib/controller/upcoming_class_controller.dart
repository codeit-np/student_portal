import 'package:codeit/model/upcoming_class_model.dart';
import 'package:codeit/services/upcoming_class_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:get/get.dart';

class UpcomingClassController extends GetxController {
  var isLoading = false.obs;
  var upcomingClasses = UpcomingClassesModel(sucess: false, data: []).obs;

  Future<void> getUpcomingClasses() async {
    try {
      isLoading(true);
      final response = await UpcomingClassService.fetchUpcomingClasses();
      final result = UpcomingClassesModel.fromJson(response.data);
      if (result.sucess == true) {
        upcomingClasses.value = result;
      }
    } catch (_) {
      CustomDialogs.quickError(message: "Failed to load upcoming classes");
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
