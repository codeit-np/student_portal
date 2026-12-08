import 'package:codeit/model/terms_condition_model.dart';
import 'package:codeit/services/terms_condition_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:get/get.dart';

class TermsConditionController extends GetxController {
  var isLoading = false.obs;
  var terms = TermsConditionModel(sucess: false, data: null).obs;

  Future<void> getTermsCondition() async {
    try {
      isLoading(true);
      final response = await TermsConditionService.fetchTermsCondition();
      final result = TermsConditionModel.fromJson(response.data);
      if (result.sucess == true) {
        terms.value = result;
      }
    } catch (_) {
      CustomDialogs.quickError(message: "Failed to load terms & conditions");
    } finally {
      isLoading(false);
    }
  }

  @override
  void onInit() {
    super.onInit();
    getTermsCondition();
  }
}
