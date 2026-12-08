import 'package:codeit/controller/forgot_password_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

class OtpVerificationView extends StatefulWidget {
  const OtpVerificationView({super.key});

  @override
  State<OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<OtpVerificationView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ForgotPasswordController controller =
      Get.find<ForgotPasswordController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify OTP")),
      body: ResponsiveAuthShell(
        child: AppSurfaceCard(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColor.primaryOrange.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 48,
                      color: AppColor.primaryOrange,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Enter Verification Code",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColor.darkNavy,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "We've sent a 6-digit code to",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColor.subtitleColor),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.emailController.text.trim(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColor.primaryOrange,
                  ),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  controller: controller.otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 10,
                    color: AppColor.darkNavy,
                  ),
                  decoration: const InputDecoration(
                    labelText: "6-Digit OTP",
                    hintText: "000000",
                    prefixIcon: Icon(Icons.security_outlined),
                    counterText: "",
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'OTP is required';
                    }
                    if (value.trim().length != 6) {
                      return 'OTP must be 6 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        Loader.show(context);
                        try {
                          await controller.verifyOtp(
                            controller.otpController.text.trim(),
                          );
                        } finally {
                          Loader.hide();
                        }
                      }
                    },
                    child: const Text("Verify OTP"),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Didn't receive the code? ",
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColor.subtitleColor,
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final email = controller.emailController.text.trim();
                        if (email.isEmpty) return;
                        Loader.show(context);
                        try {
                          await controller.sendOtp(email, navigate: false);
                        } finally {
                          Loader.hide();
                        }
                      },
                      child: const Text(
                        "Resend",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColor.primaryOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
