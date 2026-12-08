import 'package:codeit/model/receipt_model.dart';
import 'package:codeit/services/receipt_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:get/get.dart';

class ReceiptController extends GetxController {
  var isLoading = false.obs;
  var receipts = ReceiptModel(success: false, data: []).obs;

  Future<void> getReceipts() async {
    try {
      isLoading(true);
      final response = await ReceiptService.fetchReceipts();
      final result = ReceiptModel.fromJson(response.data);
      if (result.success == true) {
        receipts.value = result;
      }
    } catch (_) {
      CustomDialogs.quickError(message: "Failed to load receipts");
    } finally {
      isLoading(false);
    }
  }

  @override
  void onInit() {
    super.onInit();
    getReceipts();
  }
}
