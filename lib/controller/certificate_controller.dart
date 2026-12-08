import 'package:codeit/model/certificate_message_model.dart';
import 'package:codeit/model/certificate_model.dart';
import 'package:codeit/services/certificate_service.dart';
import 'package:codeit/utils/helper.dart';
import 'package:get/get.dart';

class CertificateController extends GetxController {
  var isLoading = false.obs;
  var certificates = CertificateModel(sucess: false, data: []).obs;

  Future<void> getCertificated() async {
    try {
      isLoading(true);
      final response = await CertificateService.fetchCertificates();
      final result = CertificateModel.fromJson(response.data);
      if (result.sucess == true) {
        certificates.value = result;
      }
    } catch (_) {
      CustomDialogs.quickError(message: "Failed to load certificates");
    } finally {
      isLoading(false);
    }
  }

  Future<void> getCertificate(dynamic id) async {
    try {
      isLoading(true);
      final response = await CertificateService.emailCertificate(id);
      final result = CertificateMessageModel.fromJson(response.data);
      if (result.success == true) {
        CustomDialogs.success(
          title: "Success",
          message:
              "Your certificate has been successfully delivered to your registered email address. Kindly check your inbox for details.",
        );
      } else {
        CustomDialogs.warning(
          title: "Error",
          message: result.message ?? "Unable to send certificate.",
        );
      }
    } catch (_) {
      CustomDialogs.warning(
        title: "Error",
        message: "Failed to send certificate. Please try again.",
      );
    } finally {
      isLoading(false);
    }
  }
}
