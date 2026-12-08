import 'package:codeit/controller/auth_controller.dart';
import 'package:codeit/controller/biometric_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/app_strings.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final AuthController controller = Get.find<AuthController>();
  final BiometricController biometricController =
      Get.find<BiometricController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveAuthShell(
        child: Column(
          children: [
            Image.asset(AppStrings.logo, width: 150),
            const SizedBox(height: 20),
            const Text(
              "Welcome Back",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColor.darkNavy,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Sign in to access your courses & live classes",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColor.subtitleColor),
            ),
            const SizedBox(height: 28),
            AppSurfaceCard(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: controller.email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!GetUtils.isEmail(value.trim())) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        hintText: 'you@example.com',
                        labelText: 'Email Address',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                      () => TextFormField(
                        obscureText: controller.obsecure.value,
                        controller: controller.password,
                        textInputAction: TextInputAction.done,
                        validator: (value) => (value == null || value.isEmpty)
                            ? 'Password is required'
                            : null,
                        decoration: InputDecoration(
                          hintText: 'Enter your password',
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: controller.visibility,
                            icon: Icon(
                              controller.obsecure.value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Obx(
                      () => Row(
                        children: [
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: controller.isRemember.value,
                              activeColor: AppColor.primaryOrange,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              onChanged: (value) {
                                controller.remember(value ?? false);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "Remember me",
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColor.textColor,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () =>
                                Get.toNamed(AppRoutes.forgotPassword),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              "Forgot Password?",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColor.primaryOrange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            Loader.show(context);
                            try {
                              await controller.login();
                            } finally {
                              Loader.hide();
                            }
                          }
                        },
                        child: const Text("Sign In"),
                      ),
                    ),
                    Obx(() {
                      if (!controller.biometric.value) {
                        return const SizedBox.shrink();
                      }

                      final hasFace = biometricController.hasFace.value;
                      final hasFingerprint =
                          biometricController.hasFingerprint.value;
                      if (!hasFace && !hasFingerprint) {
                        return const SizedBox.shrink();
                      }

                      final IconData bioIcon = hasFace && !hasFingerprint
                          ? Icons.face_rounded
                          : Icons.fingerprint_rounded;
                      final String bioLabel = hasFace && !hasFingerprint
                          ? "Sign in with Face ID"
                          : "Sign in with Biometrics";

                      return Column(
                        children: [
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  "OR",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: biometricController.biometricLogin,
                              icon: Icon(
                                bioIcon,
                                color: AppColor.primaryOrange,
                              ),
                              label: Text(
                                bioLabel,
                                style: const TextStyle(
                                  color: AppColor.darkNavy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColor.borderColor,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
