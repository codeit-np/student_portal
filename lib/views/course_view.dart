import 'package:cached_network_image/cached_network_image.dart';
import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/controller/video_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CourseView extends StatefulWidget {
  const CourseView({super.key});

  @override
  State<CourseView> createState() => _CourseViewState();
}

class _CourseViewState extends State<CourseView> {
  final CourseController controller = Get.find<CourseController>();
  final VideoController videoController = Get.find<VideoController>();
  String _searchQuery = "";

  void _playVideo(dynamic video) {
    final rawId = video.videoId?.toString() ?? "";
    if (rawId.trim().isEmpty) {
      CustomDialogs.quickError(message: "Video link is unavailable.");
      return;
    }
    videoController.initPlayer(rawId, videoArg: video);
    Get.toNamed(AppRoutes.video, arguments: video);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Scaffold(
            backgroundColor: AppColor.backgroundColor,
            body: Center(
              child: CircularProgressIndicator(color: AppColor.primaryOrange),
            ),
          );
        }

        final courseDetails = controller.course.value.courseDetails;
        final allVideos = courseDetails?.videos ?? [];
        final enrollmentId = courseDetails?.enrollmentId;
        final filteredVideos = _searchQuery.trim().isEmpty
            ? allVideos
            : allVideos.where((v) {
                final title = (v.title ?? "").toLowerCase();
                final posted = (v.posted ?? "").toLowerCase();
                final q = _searchQuery.trim().toLowerCase();
                return title.contains(q) || posted.contains(q);
              }).toList();

        return RefreshIndicator(
          color: AppColor.primaryOrange,
          onRefresh: () async {
            if (enrollmentId != null) {
              await controller.getCourse(enrollmentId);
            }
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Collapsible Hero App Bar
              SliverAppBar(
                expandedHeight: 230,
                pinned: true,
                backgroundColor: AppColor.darkNavy,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.45),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => Get.back(),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: courseDetails?.course?.image ?? '',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColor.darkNavy,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColor.primaryOrange,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColor.darkNavy,
                          child: const Icon(
                            Icons.play_lesson_rounded,
                            size: 64,
                            color: Colors.white38,
                          ),
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x440F172A),
                              Color(0xEE0F172A),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                              child: Text(
                                "${allVideos.length} Recorded Lessons",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              courseDetails?.course?.name ?? "Course Videos",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                                letterSpacing: -0.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Course Metadata & Quick Start CTA
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppSurfaceCard(
                        padding: const EdgeInsets.all(16),
                        radius: 18,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                if (courseDetails?.mentor != null &&
                                    courseDetails!.mentor
                                        .toString()
                                        .trim()
                                        .isNotEmpty)
                                  Expanded(
                                    child: _infoChip(
                                      icon: Icons.person_outline_rounded,
                                      label: "Mentor",
                                      value: courseDetails.mentor.toString(),
                                    ),
                                  ),
                                if (courseDetails?.mentor != null &&
                                    courseDetails!.mentor
                                        .toString()
                                        .trim()
                                        .isNotEmpty)
                                  Container(
                                    width: 1,
                                    height: 36,
                                    color: AppColor.borderColor,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                Expanded(
                                  child: _infoChip(
                                    icon: Icons.video_library_outlined,
                                    label: "Total Lessons",
                                    value: "${allVideos.length} Videos",
                                  ),
                                ),
                              ],
                            ),
                            if (allVideos.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _playVideo(allVideos.first),
                                  icon: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 20,
                                  ),
                                  label: const Text("Watch Latest Lesson"),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Course Content",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColor.darkNavy,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            "${filteredVideos.length} of ${allVideos.length}",
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColor.subtitleColor,
                            ),
                          ),
                        ],
                      ),
                      if (allVideos.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        TextField(
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                          decoration: InputDecoration(
                            hintText: "Search lessons by title or date...",
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded),
                                    onPressed: () =>
                                        setState(() => _searchQuery = ""),
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),

              // Lessons List
              if (allVideos.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyState(
                    icon: Icons.video_library_outlined,
                    title: "No videos yet",
                    subtitle:
                        "Recorded class sessions will appear here once uploaded.",
                  ),
                )
              else if (filteredVideos.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: "No matching lessons",
                    subtitle: "Try a different keyword or date.",
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final video = filteredVideos[index];
                        final originalIndex = allVideos.indexOf(video) + 1;
                        return _ModernLessonCard(
                          index: originalIndex,
                          video: video,
                          onTap: () => _playVideo(video),
                        );
                      },
                      childCount: filteredVideos.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _infoChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColor.primaryOrangeLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColor.primaryOrange),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColor.subtitleColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColor.darkNavy,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModernLessonCard extends StatelessWidget {
  final int index;
  final dynamic video;
  final VoidCallback onTap;

  const _ModernLessonCard({
    required this.index,
    required this.video,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkNavy.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColor.primaryOrangeLight,
                      Color(0xFFFFE5D3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    index.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColor.primaryOrange,
                      fontSize: 15,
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
                      video.title ?? "Untitled Lesson",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColor.darkNavy,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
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
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColor.primaryOrange,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.primaryOrange.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
