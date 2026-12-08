import 'dart:io';

import 'package:codeit/services/order_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class OrderController extends GetxController {
  final ImagePicker picker = ImagePicker();
  var isLoading = false.obs;
  var terms = false.obs;
  Rx<File?> image = Rx<File?>(null);

  Future<void> pickImage() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      image.value = File(pickedFile.path);
    }
  }

  void setTermsAndCondition() {
    terms.value = !terms.value;
  }

  Future<bool> placeOrder(File file, dynamic enrollmentId) async {
    try {
      isLoading(true);
      final response = await OrderService.placeOrder(file, enrollmentId);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map && data['success'] == false) {
          CustomDialogs.warning(
            title: "Enrollment Failed",
            message: data['message']?.toString() ?? "Unable to submit order.",
          );
          return false;
        }
        return true;
      }
      CustomDialogs.warning(
        title: "Enrollment Failed",
        message: "Unable to submit your payment receipt. Please try again.",
      );
      return false;
    } catch (_) {
      CustomDialogs.warning(
        title: "Enrollment Failed",
        message: "Network error while submitting payment. Please try again.",
      );
      return false;
    } finally {
      isLoading(false);
    }
  }
}
