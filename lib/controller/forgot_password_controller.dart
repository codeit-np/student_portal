import 'package:codeit/controller/auth_controller.dart';
import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/model/forgot_password_model.dart';
import 'package:codeit/services/auth_service.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class ForgotPasswordController extends GetxController {
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final isLoading = false.obs;
  var message = ForgotPasswordModel(success: false).obs;

  Future<void> sendOtp(String email, {bool navigate = true}) async {
    if (email.trim().isEmpty) return;
    try {
      isLoading(true);
      final response = await AuthService.forgotPassword(email.trim());
      final result = ForgotPasswordModel.fromJson(response.data);
      if (result.success == true) {
        CustomDialogs.success(
          title: "OTP Sent",
          message: "A 6-digit verification code has been sent to your email.",
          onConfirm: navigate
              ? () => Get.toNamed(AppRoutes.otpVerification)
              : null,
        );
      } else {
        CustomDialogs.warning(
          title: "Error",
          message: "We can't find a user with that email address.",
        );
      }
    } catch (_) {
      CustomDialogs.warning(
        title: "Error",
        message: "Failed to send OTP. Please check your email and try again.",
      );
    } finally {
      isLoading(false);
    }
  }

  Future<void> verifyOtp(String otp) async {
    if (otp.length != 6) return;
    try {
      isLoading(true);
      final response = await AuthService.verifyOtp(
        emailController.text.trim(),
        otp.trim(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        CustomDialogs.success(
          title: "Verified",
          message: "OTP verified successfully.",
          onConfirm: () => Get.toNamed(AppRoutes.resetPassword),
        );
      } else {
        CustomDialogs.warning(title: "Error", message: "Invalid OTP");
      }
    } catch (_) {
      CustomDialogs.warning(title: "Error", message: "Invalid OTP");
    } finally {
      isLoading(false);
    }
  }

  void reset() {
    emailController.clear();
    otpController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
  }

  Future<void> resetPassword() async {
    if (newPasswordController.text != confirmPasswordController.text) {
      CustomDialogs.warning(title: "Error", message: "Passwords do not match");
      return;
    }

    try {
      isLoading(true);
      final token = StorageController().getToken();
      final authController = Get.find<AuthController>();

      String targetEmail = emailController.text.trim();
      if (token != null && token.isNotEmpty) {
        if (authController.profile.value.user?.email == null) {
          await authController.getProfle();
        }
        targetEmail =
            authController.profile.value.user?.email?.trim() ?? targetEmail;
      }

      if (targetEmail.isEmpty) {
        CustomDialogs.warning(
          title: "Error",
          message: "Unable to determine your email address.",
        );
        return;
      }

      final response = await AuthService.resetPassword(
        targetEmail,
        newPasswordController.text.trim(),
        confirmPasswordController.text.trim(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        CustomDialogs.success(
          title: "Password Updated",
          message: "Your password has been reset successfully.",
          onConfirm: () {
            reset();
            Get.offAllNamed(AppRoutes.login);
          },
        );
      } else {
        CustomDialogs.warning(
          title: "Error",
          message: "Failed to reset password",
        );
      }
    } catch (_) {
      CustomDialogs.warning(
        title: "Error",
        message: "Failed to reset password. Please try again.",
      );
    } finally {
      isLoading(false);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
