import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/controller/video_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoView extends StatefulWidget {
  const VideoView({super.key});

  @override
  State<VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<VideoView> {
  final VideoController controller = Get.find<VideoController>();
  final CourseController courseController = Get.find<CourseController>();

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg != null && controller.currentVideo.value == null) {
      controller.currentVideo.value = arg;
    }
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
      final currentVideo = controller.currentVideo.value ?? Get.arguments;
      final videos =
          courseController.course.value.courseDetails?.videos ?? [];

      return Scaffold(
        backgroundColor: AppColor.backgroundColor,
        appBar: AppBar(title: const Text("Class Videos")),
        body: Column(
          children: [
            if (playerCtrl == null || hasError)
              _buildErrorPlayerBox()
            else
              Container(
                color: Colors.black,
                child: YoutubePlayer(
                  key: ValueKey(
                    "yt_${controller.currentVideoId.value}_${controller.playerVersion.value}",
                  ),
                  controller: playerCtrl,
                  aspectRatio: 16 / 9,
                ),
              ),
            Expanded(child: _buildContentBody(currentVideo, videos)),
          ],
        ),
      );
    });
  }

  Widget _buildErrorPlayerBox() {
    return Container(
      color: AppColor.darkNavy,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
                    : "Video playback encountered an error.",
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: controller.isRetrying.value
                        ? null
                        : controller.retryFromLastPosition,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(
                      controller.isRetrying.value
                          ? "Retrying..."
                          : "Retry Video",
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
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

  Widget _buildContentBody(dynamic currentVideo, List<dynamic> videos) {
    final activeId = controller.currentVideoId.value;
    final title = currentVideo?.title?.toString() ?? "Untitled Video";
    final posted = currentVideo?.posted?.toString() ?? "N/A";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSurfaceCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const StatusPill(
                            label: "Now Playing",
                            color: AppColor.primaryOrange,
                            icon: Icons.play_circle_fill,
                          ),
                          InkWell(
                            onTap: () => controller.toggleWatched(activeId),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: controller.isWatched(activeId)
                                    ? AppColor.successBg
                                    : AppColor.backgroundColor,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: controller.isWatched(activeId)
                                      ? AppColor.successGreen.withValues(
                                          alpha: 0.35,
                                        )
                                      : AppColor.borderColor,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    controller.isWatched(activeId)
                                        ? Icons.check_circle_rounded
                                        : Icons.check_circle_outline_rounded,
                                    size: 13,
                                    color: controller.isWatched(activeId)
                                        ? AppColor.successGreen
                                        : AppColor.subtitleColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    controller.isWatched(activeId)
                                        ? "Watched"
                                        : "Mark Watched",
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: controller.isWatched(activeId)
                                          ? AppColor.successGreen
                                          : AppColor.subtitleColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _openInYoutube(activeId),
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.open_in_new_rounded,
                              size: 15,
                              color: AppColor.subtitleColor,
                            ),
                            SizedBox(width: 4),
                            Text(
                              "Open in YouTube",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColor.subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkNavy,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: AppColor.subtitleColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Posted: $posted",
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColor.subtitleColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Course Playlist",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColor.darkNavy,
                ),
              ),
              Text(
                "${videos.length} Videos",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColor.subtitleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.builder(
            itemCount: videos.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final otherVideo = videos[index];
              final otherNormId = controller.normalizeVideoId(
                otherVideo.videoId ?? "",
              );
              final isCurrentVideo =
                  otherNormId.isNotEmpty && otherNormId == activeId;

              return _VideoListItem(
                index: index + 1,
                video: otherVideo,
                isPlaying: isCurrentVideo,
                isWatched: controller.isWatched(otherNormId),
                onTap: () {
                  if (!isCurrentVideo) {
                    final rawId = otherVideo.videoId ?? "";
                    if (rawId.trim().isEmpty) {
                      CustomDialogs.quickError(
                        message: "Video link is unavailable.",
                      );
                      return;
                    }
                    controller.loadVideo(rawId, videoArg: otherVideo);
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _VideoListItem extends StatelessWidget {
  final int index;
  final dynamic video;
  final bool isPlaying;
  final bool isWatched;
  final VoidCallback onTap;

  const _VideoListItem({
    required this.index,
    required this.video,
    required this.isPlaying,
    this.isWatched = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isPlaying ? AppColor.primaryOrangeLight : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPlaying
              ? AppColor.primaryOrange.withValues(alpha: 0.4)
              : AppColor.borderColor,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isPlaying
                      ? AppColor.primaryOrange
                      : AppColor.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: isPlaying
                      ? const Icon(
                          Icons.graphic_eq_rounded,
                          color: Colors.white,
                          size: 20,
                        )
                      : Text(
                          "$index",
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColor.darkNavy,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title ?? "Untitled Video",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            isPlaying ? FontWeight.w700 : FontWeight.w600,
                        color: isPlaying
                            ? AppColor.primaryOrangeDark
                            : AppColor.darkNavy,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: AppColor.subtitleColor,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "Posted: ${video.posted ?? 'N/A'}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColor.subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isWatched && !isPlaying)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: AppColor.successGreen,
                  ),
                ),
              Icon(
                isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_fill_rounded,
                color: isPlaying
                    ? AppColor.primaryOrange
                    : AppColor.subtitleColor.withValues(alpha: 0.6),
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
