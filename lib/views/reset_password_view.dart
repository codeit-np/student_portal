import 'package:codeit/controller/forgot_password_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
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
      Get.isRegistered<ForgotPasswordController>()
          ? Get.find<ForgotPasswordController>()
          : Get.put(ForgotPasswordController(), permanent: true);

  bool obscureNew = true;
  bool obscureConfirm = true;
  String _newPasswordText = '';
  String _confirmPasswordText = '';

  bool get _hasMinLength => _newPasswordText.length >= 6;
  bool get _passwordsMatch =>
      _confirmPasswordText.isNotEmpty &&
      _newPasswordText == _confirmPasswordText;

  @override
  void initState() {
    super.initState();
    _newPasswordText = controller.newPasswordController.text;
    _confirmPasswordText = controller.confirmPasswordController.text;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Change Password"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColor.borderColor, height: 1),
        ),
      ),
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
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFE86346),
                          AppColor.primaryOrange,
                          AppColor.primaryOrangeDark,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primaryOrange.withValues(alpha: 0.28),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      size: 36,
                      color: Colors.white,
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
                  "Choose a strong password that you haven't used before to keep your account secure.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColor.subtitleColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                _buildFieldLabel("New Password"),
                const SizedBox(height: 8),
                _buildPasswordField(
                  fieldController: controller.newPasswordController,
                  hint: "Enter new password",
                  obscure: obscureNew,
                  onToggle: () => setState(() => obscureNew = !obscureNew),
                  onChanged: (val) => setState(() => _newPasswordText = val),
                  icon: Icons.lock_outline_rounded,
                ),
                const SizedBox(height: 16),
                _buildFieldLabel("Confirm Password"),
                const SizedBox(height: 8),
                _buildPasswordField(
                  fieldController: controller.confirmPasswordController,
                  hint: "Re-enter new password",
                  obscure: obscureConfirm,
                  onToggle: () =>
                      setState(() => obscureConfirm = !obscureConfirm),
                  onChanged: (val) =>
                      setState(() => _confirmPasswordText = val),
                  icon: Icons.verified_user_outlined,
                  isConfirm: true,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: Column(
                    children: [
                      _buildRequirementRow(
                        label: "At least 6 characters",
                        met: _hasMinLength,
                      ),
                      const SizedBox(height: 6),
                      _buildRequirementRow(
                        label: "Passwords match",
                        met: _passwordsMatch,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFE86346),
                        AppColor.primaryOrange,
                        AppColor.primaryOrangeDark,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.primaryOrange.withValues(alpha: 0.30),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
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
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline_rounded, size: 19),
                        SizedBox(width: 8),
                        Text(
                          "Update Password",
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primaryOrangeLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColor.primaryOrange.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColor.primaryOrange,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "You'll be asked to sign in again after updating your password.",
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColor.textColor,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColor.darkNavy,
      ),
    );
  }

  Widget _buildRequirementRow({required String label, required bool met}) {
    final color = met ? AppColor.successGreen : AppColor.subtitleColor;
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: met ? FontWeight.w600 : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required TextEditingController fieldController,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
    required ValueChanged<String> onChanged,
    required IconData icon,
    bool isConfirm = false,
  }) {
    return TextFormField(
      controller: fieldController,
      obscureText: obscure,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            size: 20,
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
