import 'package:codeit/controller/video_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:material_ui/material_ui.dart';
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

      if (playerCtrl == null || hasError) {
        return Scaffold(
          backgroundColor: AppColor.backgroundColor,
          appBar: AppBar(title: const Text("Demo Video")),
          body: Column(children: [_buildErrorBox(), _buildInfoCard()]),
        );
      }

      return YoutubePlayerBuilder(
        player: YoutubePlayer(
          key: ValueKey(
            "demo_${controller.currentVideoId.value}_${controller.playerVersion.value}",
          ),
          controller: playerCtrl,
          showVideoProgressIndicator: true,
          progressIndicatorColor: AppColor.primaryOrange,
          progressColors: const ProgressBarColors(
            playedColor: AppColor.primaryOrange,
            handleColor: AppColor.primaryOrange,
          ),
        ),
        builder: (context, player) {
          return Scaffold(
            backgroundColor: AppColor.backgroundColor,
            appBar: AppBar(title: const Text("Demo Video")),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    color: Colors.black,
                    child: AspectRatio(aspectRatio: 16 / 9, child: player),
                  ),
                  _buildInfoCard(),
                ],
              ),
            ),
          );
        },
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

  Widget _buildInfoCard() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: AppSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StatusPill(
              label: "Demo Session",
              color: AppColor.primaryOrange,
              icon: Icons.play_circle_fill,
            ),
            const SizedBox(height: 12),
            Text(
              courseTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColor.darkNavy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Preview this course before enrolling. Full recorded sessions and live Google Meet classes are unlocked after enrollment.",
              style: TextStyle(
                fontSize: 13,
                color: AppColor.subtitleColor,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
