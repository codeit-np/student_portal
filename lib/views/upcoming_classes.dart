import 'package:cached_network_image/cached_network_image.dart';
import 'package:codeit/controller/upcoming_class_controller.dart';
import 'package:codeit/controller/video_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UpcomingClasses extends GetView<UpcomingClassController> {
  const UpcomingClasses({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(title: const Text("Upcoming Classes")),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColor.primaryOrange),
          );
        }

        final classes = controller.upcomingClasses.value.data;
        if (classes.isEmpty) {
          return AppEmptyState(
            icon: Icons.event_available_outlined,
            title: "No upcoming classes",
            subtitle: "Check back soon for new upcoming classes.",
            actionLabel: "Retry",
            onAction: () => controller.getUpcomingClasses(),
          );
        }

        return RefreshIndicator(
          color: AppColor.primaryOrange,
          onRefresh: () async => controller.getUpcomingClasses(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 640;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Upcoming Classes',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColor.darkNavy,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Live interactive sessions on Google Meet with full recorded video access.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColor.subtitleColor,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.backgroundColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColor.borderColor),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 15,
                                  color: AppColor.subtitleColor,
                                ),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Registration is not available in the app. New enrollments happen outside the app.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColor.subtitleColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: isTablet
                          ? _buildTabletGrid(classes)
                          : ListView.builder(
                              itemCount: classes.length,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _buildClassCard(classes[index]),
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildTabletGrid(List<dynamic> classes) {
    final rows = <Widget>[];
    for (var i = 0; i < classes.length; i += 2) {
      final first = classes[i];
      final second = (i + 1 < classes.length) ? classes[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildClassCard(first, expandBody: true)),
                const SizedBox(width: 16),
                Expanded(
                  child: second != null
                      ? _buildClassCard(second, expandBody: true)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildClassCard(dynamic course, {bool expandBody = false}) {
    final title = course.courseName?.toString() ?? 'Course';
    final videoId = course.demoVideoId?.toString() ?? '';

    final details = Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColor.darkNavy,
              height: 1.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          _infoRow(
            Icons.calendar_today_outlined,
            'Starts: ${course.startDate ?? 'N/A'}',
          ),
          const SizedBox(height: 6),
          _infoRow(Icons.videocam_outlined, 'Mode: Online (Google Meet)'),
          const SizedBox(height: 6),
          _infoRow(
            Icons.hourglass_bottom_rounded,
            'Duration: ${course.courseDuration ?? 'N/A'}',
          ),
          const SizedBox(height: 6),
          _infoRow(
            Icons.access_time_rounded,
            'Time: ${course.classTime ?? 'N/A'}',
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColor.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkNavy.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(
                  imageUrl: course.courseImage ?? '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColor.primaryOrange,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColor.backgroundColor,
                    child: const Icon(Icons.school_outlined, size: 48),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primaryOrange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.rocket_launch_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            course.startsIn ?? 'Soon',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (expandBody) Expanded(child: details) else details,
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColor.borderColor)),
            ),
            child: TextButton.icon(
              onPressed: () {
                if (videoId.trim().isEmpty) {
                  CustomDialogs.quickError(
                    message: "Demo video is not available.",
                  );
                  return;
                }
                final videoController = Get.find<VideoController>();
                videoController.initPlayer(videoId);
                Get.toNamed(AppRoutes.demoVideo, arguments: title);
              },
              icon: const Icon(
                Icons.play_circle_fill_rounded,
                color: AppColor.primaryOrange,
              ),
              label: const Text(
                'Watch Demo Video',
                style: TextStyle(
                  color: AppColor.primaryOrange,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColor.subtitleColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, color: AppColor.textColor),
          ),
        ),
      ],
    );
  }
}
