import 'package:codeit/controller/forgot_password_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ForgotPasswordController controller =
      Get.find<ForgotPasswordController>();

  bool obscureNew = true;
  bool obscureConfirm = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reset Password")),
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
                      Icons.lock_outline_rounded,
                      size: 48,
                      color: AppColor.primaryOrange,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Create New Password",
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
                  "Your new password must be different from your previous password.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColor.subtitleColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                _buildPasswordField(
                  fieldController: controller.newPasswordController,
                  label: "New Password",
                  hint: "Enter new password",
                  obscure: obscureNew,
                  onToggle: () => setState(() => obscureNew = !obscureNew),
                  icon: Icons.lock_outline_rounded,
                ),
                const SizedBox(height: 16),
                _buildPasswordField(
                  fieldController: controller.confirmPasswordController,
                  label: "Confirm Password",
                  hint: "Re-enter new password",
                  obscure: obscureConfirm,
                  onToggle: () =>
                      setState(() => obscureConfirm = !obscureConfirm),
                  icon: Icons.lock_reset_rounded,
                  isConfirm: true,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        Loader.show(context);
                        try {
                          await controller.resetPassword();
                        } finally {
                          Loader.hide();
                        }
                      }
                    },
                    child: const Text("Update Password"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController fieldController,
    required String label,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
    required IconData icon,
    bool isConfirm = false,
  }) {
    return TextFormField(
      controller: fieldController,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
          onPressed: onToggle,
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'This field is required';
        }
        if (!isConfirm && value.length < 6) {
          return 'Password must be at least 6 characters';
        }
        if (isConfirm && value != controller.newPasswordController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
    );
  }
}
