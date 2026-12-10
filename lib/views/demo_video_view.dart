import 'package:codeit/controller/video_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class DemoVideoView extends StatefulWidget {
  const DemoVideoView({super.key});

  @override
  State<DemoVideoView> createState() => _DemoVideoViewState();
}

class _DemoVideoViewState extends State<DemoVideoView> {
  final VideoController controller = Get.find<VideoController>();
  late final String courseTitle;

  @override
  void initState() {
    super.initState();
    courseTitle = Get.arguments?.toString() ?? "Course Demo";
  }

  @override
  void dispose() {
    controller.disposePlayer();
    super.dispose();
  }

  Future<void> _openInYoutube(String videoId) async {
    if (videoId.isEmpty) return;
    final uri = Uri.parse('https://www.youtube.com/watch?v=$videoId');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        CustomDialogs.quickError(message: "Could not open YouTube app.");
      }
    } catch (_) {
      CustomDialogs.quickError(message: "Could not open YouTube link.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final _ = controller.playerVersion.value;
      final playerCtrl = controller.playerController;
      final hasError = controller.hasError.value;

      return Scaffold(
        backgroundColor: AppColor.backgroundColor,
        appBar: AppBar(
          title: const Text("Demo Preview"),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: () => _openInYoutube(controller.currentVideoId.value),
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: AppColor.primaryOrange,
                ),
                label: const Text(
                  "YouTube",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColor.primaryOrange,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Theater Video Container
            if (playerCtrl == null || hasError)
              _buildErrorBox()
            else
              Container(
                color: Colors.black,
                child: YoutubePlayer(
                  key: ValueKey(
                    "demo_${controller.currentVideoId.value}_${controller.playerVersion.value}",
                  ),
                  controller: playerCtrl,
                  aspectRatio: 16 / 9,
                ),
              ),

            // Scrollable Preview Details
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Course Title & Badge Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF0F172A),
                            Color(0xFF1E293B),
                            Color(0xFF3A1D12),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.darkNavy.withValues(alpha: 0.14),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.primaryOrange,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.play_circle_fill_rounded,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      "DEMO SESSION",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  "FREE PREVIEW",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            courseTitle,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.25,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Explore the teaching style, curriculum structure, and project walkthrough in this demo session.",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.78),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Highlights Card
                    AppSurfaceCard(
                      padding: const EdgeInsets.all(20),
                      radius: 22,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "What You'll Experience",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColor.darkNavy,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _highlightTile(
                            icon: Icons.videocam_rounded,
                            color: const Color(0xFF2563EB),
                            bg: const Color(0xFFEFF6FF),
                            title: "Live Google Meet Sessions",
                            subtitle:
                                "Interactive classes with direct mentor Q&A",
                          ),
                          const SizedBox(height: 12),
                          _highlightTile(
                            icon: Icons.ondemand_video_rounded,
                            color: AppColor.primaryOrange,
                            bg: AppColor.primaryOrangeLight,
                            title: "Full Recorded Video Access",
                            subtitle:
                                "Rewatch every class anytime inside the portal",
                          ),
                          const SizedBox(height: 12),
                          _highlightTile(
                            icon: Icons.workspace_premium_rounded,
                            color: AppColor.successGreen,
                            bg: AppColor.successBg,
                            title: "Verified Certificate",
                            subtitle:
                                "Earn a Code IT completion certificate",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Gradient Back Button
                    Container(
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
                            color: AppColor.primaryOrange.withValues(
                              alpha: 0.3,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Get.back(),
                          borderRadius: BorderRadius.circular(14),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Back to Upcoming Batches",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildErrorBox() {
    return Container(
      color: AppColor.darkNavy,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColor.primaryOrange,
                size: 40,
              ),
              const SizedBox(height: 10),
              Text(
                controller.errorMessage.value.isNotEmpty
                    ? controller.errorMessage.value
                    : "Demo video encountered an error.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: controller.retryFromLastPosition,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text("Retry Video"),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () =>
                        _openInYoutube(controller.currentVideoId.value),
                    icon: const Icon(
                      Icons.open_in_new_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: const Text(
                      "YouTube",
                      style: TextStyle(color: Colors.white),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white38),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _highlightTile({
    required IconData icon,
    required Color color,
    required Color bg,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColor.darkNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColor.subtitleColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
