import 'package:codeit/controller/certificate_controller.dart';
import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/model/login_model.dart';
import 'package:codeit/model/profile_model.dart';
import 'package:codeit/services/auth_service.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class AuthController extends GetxController {
  var name = TextEditingController();
  var email = TextEditingController();
  var whatsApp = TextEditingController();
  var password = TextEditingController();
  var countryCode = "+977".obs;
  var isRemember = false.obs;
  var isLoading = false.obs;
  var loginMessage = LoginModel(success: false, token: "", message: "").obs;
  var errorMessage = "".obs;
  var profile = ProfileModel(success: false, user: null).obs;
  var obsecure = true.obs;
  var biometric = false.obs;

  String _extractError(dynamic e, String fallback) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return "Connection timed out. Please try again.";
      }
      if (e.type == DioExceptionType.connectionError) {
        return "Unable to reach server. Please check your connection.";
      }
    }
    return fallback;
  }

  void enableBiomatric() {
    biometric.value = true;
    StorageController().saveBiometric();
    CustomDialogs.quickSuccess(
      message: "Biometric login enabled for your account.",
    );
  }

  void disableBiomatric() {
    biometric.value = false;
    StorageController().deleteBiometric();
    CustomDialogs.quickInfo(
      message: "Biometric login has been disabled.",
    );
  }

  Future<void> checkAuth() async {
    final token = StorageController().getToken();
    final box = GetStorage();
    final biometricSupport = box.read("biometricSupport");
    final biometricEnabled = StorageController().getBiometric() == true;

    if (biometricSupport == true) {
      biometric.value = biometricEnabled;
      await Future.delayed(const Duration(seconds: 2));
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    biometric.value = false;
    await Future.delayed(const Duration(seconds: 2));

    if (token != null && token.isNotEmpty) {
      final ok = await getProfle();
      if (ok && profile.value.user != null) {
        final courseController = Get.find<CourseController>();
        final certificateController = Get.find<CertificateController>();
        await Future.wait([
          courseController.getCourses(),
          certificateController.getCertificated(),
        ]);
        Get.offAllNamed(AppRoutes.dashboard);
        return;
      } else {
        await StorageController().deleteToken();
      }
    }

    Get.offAllNamed(AppRoutes.login);
  }

  void remember(bool value) {
    isRemember.value = value;
  }

  void setCountryCode(String code) {
    countryCode.value = code;
  }

  void loadRememberedCredentials() {
    final storage = StorageController();
    final remembered = storage.getRememberMe();
    isRemember.value = remembered;
    if (remembered) {
      email.text = storage.getRememberEmail() ?? "";
      password.text = storage.getRememberPassword() ?? "";
    }
  }

  void reset() {
    name.clear();
    whatsApp.clear();
    countryCode.value = "+977";
    final storage = StorageController();
    if (storage.getRememberMe()) {
      isRemember.value = true;
      email.text = storage.getRememberEmail() ?? "";
      password.text = storage.getRememberPassword() ?? "";
    } else {
      isRemember.value = false;
      email.clear();
      password.clear();
    }
  }

  void visibility() {
    obsecure.value = !obsecure.value;
  }

  Future<void> login() async {
    try {
      isLoading(true);
      final response = await AuthService.loign(
        email.text.trim(),
        password.text.trim(),
      );
      loginMessage.value = LoginModel.fromJson(response.data);
      if (loginMessage.value.success == true &&
          (loginMessage.value.token?.isNotEmpty ?? false)) {
        final storage = StorageController();
        await storage.saveRememberMe(
          isRemember.value,
          email.text.trim(),
          password.text.trim(),
        );
        await storage.saveLogin(
          loginMessage.value.token!,
          email.text.trim(),
          password.text.trim(),
        );
        await getProfle();
        final courseController = Get.find<CourseController>();
        final certificateController = Get.find<CertificateController>();
        await Future.wait([
          courseController.getCourses(),
          certificateController.getCertificated(),
        ]);
        reset();
        Get.offAllNamed(AppRoutes.dashboard);
      } else {
        CustomDialogs.warning(
          title: "Sign In Failed",
          message:
              loginMessage.value.message ??
              "Invalid email or password. Please try again.",
        );
      }
    } catch (e) {
      CustomDialogs.warning(
        title: "Sign In Failed",
        message: _extractError(
          e,
          "Invalid email or password. Please try again.",
        ),
      );
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteAccount() async {
    try {
      isLoading(true);
      final response = await AuthService.deleteAccount();
      final result = LoginModel.fromJson(response.data);

      if (result.success == true) {
        final storageController = Get.find<StorageController>();
        await storageController.saveRememberMe(false, "", "");
        await storageController.deleteToken();
        await storageController.deleteBiometric();
        biometric.value = false;
        reset();
        Get.offAllNamed(AppRoutes.login);
      } else {
        CustomDialogs.warning(
          title: "Error",
          message: result.message ?? "Unable to delete account.",
        );
      }
    } catch (e) {
      CustomDialogs.warning(
        title: "Error",
        message: _extractError(
          e,
          "Failed to delete account. Please try again.",
        ),
      );
    } finally {
      isLoading(false);
    }
  }

  Future<void> register() async {
    try {
      isLoading(true);
      final response = await AuthService.register(
        name.text.trim(),
        email.text.trim(),
        whatsApp.text.trim(),
        password.text.trim(),
        countryCode.value,
      );

      loginMessage.value = LoginModel.fromJson(response.data);
      if (loginMessage.value.success == true &&
          (loginMessage.value.token?.isNotEmpty ?? false)) {
        final storage = StorageController();
        await storage.saveRememberMe(
          isRemember.value,
          email.text.trim(),
          password.text.trim(),
        );
        await storage.saveLogin(
          loginMessage.value.token!,
          email.text.trim(),
          password.text.trim(),
        );
        await getProfle();

        final courseController = Get.find<CourseController>();
        final certificateController = Get.find<CertificateController>();
        await Future.wait([
          courseController.getCourses(),
          certificateController.getCertificated(),
        ]);
        reset();
        Get.offAllNamed(AppRoutes.dashboard);
      } else {
        errorMessage.value =
            loginMessage.value.message ??
            "Registration failed. Please try again.";
        CustomDialogs.warning(
          title: "Registration Failed",
          message: errorMessage.value,
        );
      }
    } catch (e) {
      CustomDialogs.warning(
        title: "Registration Failed",
        message: _extractError(
          e,
          "Unable to create account. Please try again.",
        ),
      );
    } finally {
      isLoading(false);
    }
  }

  Future<bool> getProfle() async {
    try {
      isLoading(true);
      final response = await AuthService.fetchProfile();
      final result = ProfileModel.fromJson(response.data);
      if (result.success == true && result.user != null) {
        profile.value = result;
        return true;
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      isLoading(false);
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadRememberedCredentials();
    checkAuth();
  }
}
