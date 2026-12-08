import 'package:codeit/controller/auth_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

class DeleteAccountView extends StatefulWidget {
  const DeleteAccountView({super.key});

  @override
  State<DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<DeleteAccountView> {
  bool _isChecked = false;
  String? _selectedReason;
  final TextEditingController _reasonController = TextEditingController();

  final List<String> _quickReasons = const [
    'Completed my course',
    'No longer using the app',
    'Privacy concerns',
    'Other',
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(title: const Text('Delete Account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: AppSurfaceCard(
                padding: const EdgeInsets.all(24),
                radius: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColor.errorRed.withValues(alpha: 0.14),
                              AppColor.errorRed.withValues(alpha: 0.05),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete_forever_rounded,
                          size: 48,
                          color: AppColor.errorRed,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Delete Your Account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'This action is permanent and cannot be undone.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColor.subtitleColor,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // What will be removed box
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColor.errorRed.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColor.errorRed.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: AppColor.errorRed,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'What will be permanently deleted:',
                                  style: TextStyle(
                                    color: AppColor.errorRed,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _impactItem('Access to all enrolled courses & videos'),
                          const SizedBox(height: 6),
                          _impactItem('Certificates & payment receipt history'),
                          const SizedBox(height: 6),
                          _impactItem('Your student profile & saved preferences'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Reason Section
                    const Text(
                      'Reason for leaving (Optional)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColor.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _quickReasons.map((reason) {
                        final selected = _selectedReason == reason;
                        return ChoiceChip(
                          label: Text(reason),
                          selected: selected,
                          onSelected: (val) {
                            setState(() {
                              _selectedReason = val ? reason : null;
                              if (val && reason != 'Other') {
                                _reasonController.text = reason;
                              } else if (val && reason == 'Other') {
                                _reasonController.clear();
                              }
                            });
                          },
                          selectedColor: AppColor.darkNavy,
                          backgroundColor: AppColor.backgroundColor,
                          side: BorderSide(
                            color: selected
                                ? AppColor.darkNavy
                                : AppColor.borderColor,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : AppColor.textColor,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          showCheckmark: false,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _reasonController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Share any additional feedback...',
                        filled: true,
                        fillColor: AppColor.backgroundColor,
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Confirmation Checkbox Card
                    InkWell(
                      onTap: () => setState(() => _isChecked = !_isChecked),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: _isChecked
                              ? AppColor.errorRed.withValues(alpha: 0.06)
                              : AppColor.backgroundColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _isChecked
                                ? AppColor.errorRed.withValues(alpha: 0.4)
                                : AppColor.borderColor,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Checkbox(
                              value: _isChecked,
                              activeColor: AppColor.errorRed,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              onChanged: (value) {
                                setState(() => _isChecked = value ?? false);
                              },
                            ),
                            const Expanded(
                              child: Text(
                                'I understand that deleting my account is permanent and all my data will be lost.',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColor.textColor,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Delete Button
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isChecked
                            ? () {
                                CustomDialogs.confirmation(
                                  title: 'Confirm Deletion',
                                  message:
                                      'Are you sure you want to permanently delete your account?',
                                  confirmText: 'Yes, Delete',
                                  cancelText: 'Cancel',
                                  onConfirm: () async {
                                    Loader.show(context);
                                    try {
                                      await authController.deleteAccount();
                                    } finally {
                                      Loader.hide();
                                    }
                                  },
                                );
                              }
                            : null,
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        label: const Text('Delete My Account'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.errorRed,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          disabledForegroundColor: Colors.grey.shade500,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Keep Account Button
                    SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColor.borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Keep My Account',
                          style: TextStyle(
                            color: AppColor.darkNavy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _impactItem(String text) {
    return Row(
      children: [
        const Icon(
          Icons.remove_circle_outline_rounded,
          size: 15,
          color: AppColor.errorRed,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColor.textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
