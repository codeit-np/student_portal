import 'package:codeit/controller/auth_controller.dart';
import 'package:codeit/controller/certificate_controller.dart';
import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:local_auth/local_auth.dart';

class BiometricController extends GetxController {
  final LocalAuthentication auth = LocalAuthentication();
  var hasFace = false.obs;
  var hasFingerprint = false.obs;
  var supported = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkBiometric();
  }

  Future<void> checkBiometric() async {
    try {
      final bool canCheck = await auth.canCheckBiometrics;
      final bool deviceSupported = await auth.isDeviceSupported();
      supported.value = canCheck && deviceSupported;

      final box = GetStorage();
      if (!supported.value) {
        box.write("biometricSupport", false);
        return;
      }

      box.write("biometricSupport", true);
      final List<BiometricType> available = await auth.getAvailableBiometrics();
      hasFace.value = available.contains(BiometricType.face);
      hasFingerprint.value =
          available.contains(BiometricType.fingerprint) ||
          available.contains(BiometricType.weak);
    } catch (e) {
      debugPrint("Biometric check error: $e");
    }
  }

  Future<void> biometricLogin(BuildContext context) async {
    bool loaderShown = false;
    try {
      final bool result = await auth.authenticate(
        localizedReason: 'Authenticate to login',
        biometricOnly: false,
        sensitiveTransaction: false,
        persistAcrossBackgrounding: true,
      );

      if (!result) {
        CustomDialogs.quickError(message: "Authentication cancelled");
        return;
      }

      final authController = Get.find<AuthController>();
      final storageController = Get.find<StorageController>();
      final courseController = Get.find<CourseController>();
      final certificateController = Get.find<CertificateController>();

      final token = storageController.getToken();

      if (token == null || token.isEmpty) {
        CustomDialogs.quickError(message: "Please login with your credentials");
        return;
      }

      if (context.mounted) {
        Loader.show(context);
        loaderShown = true;
      }

      final profileValid = await authController.getProfle();
      if (!profileValid) {
        await StorageController().deleteToken();
        if (loaderShown) {
          Loader.hide();
          loaderShown = false;
        }
        CustomDialogs.quickError(
          message: "Session expired. Please login again",
        );
        Get.offAllNamed(AppRoutes.login);
        return;
      }

      await Future.wait([
        courseController.getCourses(),
        certificateController.getCertificated(),
      ]);

      if (loaderShown) {
        Loader.hide();
        loaderShown = false;
      }
      Get.offAllNamed(AppRoutes.dashboard);
    } catch (_) {
      CustomDialogs.quickError(message: "Authentication failed");
    } finally {
      if (loaderShown) {
        Loader.hide();
      }
    }
  }
}
