import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

class ConfirmationView extends StatelessWidget {
  const ConfirmationView({super.key});

  @override
  Widget build(BuildContext context) {
    final courseController = Get.find<CourseController>();

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColor.successBg,
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      size: 72,
                      color: AppColor.successGreen,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Thank You!",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColor.darkNavy,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Your course enrollment request was submitted successfully.",
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColor.subtitleColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  AppSurfaceCard(
                    padding: const EdgeInsets.all(22),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.school_rounded,
                          size: 42,
                          color: AppColor.primaryOrange,
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Welcome to Code IT",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColor.darkNavy,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "We've received your payment receipt and will verify it within 24 hours.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColor.subtitleColor,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () async {
                        Loader.show(context);
                        try {
                          await courseController.getCourses();
                        } finally {
                          Loader.hide();
                        }
                        Get.offAllNamed(AppRoutes.dashboard);
                      },
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text("Go to Dashboard"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
