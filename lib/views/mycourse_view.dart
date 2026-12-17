import 'package:cached_network_image/cached_network_image.dart';
import 'package:codeit/controller/attendance_controller.dart';
import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class MycourseView extends StatefulWidget {
  const MycourseView({super.key});

  @override
  State<MycourseView> createState() => _MycourseViewState();
}

class _MycourseViewState extends State<MycourseView> {
  final CourseController controller = Get.find<CourseController>();
  final AttendanceController attendanceController =
      Get.isRegistered<AttendanceController>()
          ? Get.find<AttendanceController>()
          : Get.put(AttendanceController());
  String _searchQuery = "";
  String _selectedFilter = "All";

  void _openCourse(dynamic course) {
    if (course.status?.toLowerCase() == "approved" &&
        course.enrollmentId != null) {
      controller.getCourse(course.enrollmentId!);
      Get.toNamed(AppRoutes.course);
    } else {
      CustomDialogs.warning(
        title: "Pending Approval",
        message:
            "Your enrollment is being processed. We'll notify you once approved.",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text("My Courses"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: () => controller.getCourses(),
              icon: const Icon(Icons.refresh_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColor.backgroundColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final crossAxisCount = width < 600
              ? 1
              : (width < 900 ? 2 : (width < 1200 ? 3 : 4));

          return Obx(() {
            if (controller.isLoading.value &&
                controller.courses.value.data.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColor.primaryOrange),
              );
            }

            final allCourses = controller.courses.value.data;

            if (allCourses.isEmpty) {
              return const AppEmptyState(
                icon: Icons.school_outlined,
                title: "No courses enrolled yet",
                subtitle:
                    "Browse upcoming classes and enroll to start learning.",
              );
            }

            final approvedCount = allCourses
                .where((c) => c.status?.toLowerCase() == "approved")
                .length;
            final pendingCount = allCourses
                .where((c) => c.status?.toLowerCase() == "pending")
                .length;

            final filteredCourses = allCourses.where((c) {
              final status = c.status?.toLowerCase() ?? "";
              if (_selectedFilter == "Approved" && status != "approved") {
                return false;
              }
              if (_selectedFilter == "Pending" && status != "pending") {
                return false;
              }
              if (_searchQuery.trim().isNotEmpty) {
                final q = _searchQuery.trim().toLowerCase();
                final name = (c.courseName ?? "").toLowerCase();
                final mentor = (c.mentorName ?? "").toLowerCase();
                return name.contains(q) || mentor.contains(q);
              }
              return true;
            }).toList();

            return RefreshIndicator(
              color: AppColor.primaryOrange,
              onRefresh: () async => controller.getCourses(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // Search & Filter Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            onChanged: (v) => setState(() => _searchQuery = v),
                            decoration: InputDecoration(
                              hintText: "Search courses or mentors...",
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
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _filterChip(
                                  "All",
                                  allCourses.length,
                                ),
                                const SizedBox(width: 8),
                                _filterChip(
                                  "Approved",
                                  approvedCount,
                                ),
                                const SizedBox(width: 8),
                                _filterChip(
                                  "Pending",
                                  pendingCount,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (filteredCourses.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: AppEmptyState(
                        icon: Icons.search_off_rounded,
                        title: "No matching courses",
                        subtitle: "Try changing your search or filter.",
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      sliver: crossAxisCount == 1
                          ? SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final course = filteredCourses[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _ModernCourseCard(
                                      course: course,
                                      onTap: () => _openCourse(course),
                                    ),
                                  );
                                },
                                childCount: filteredCourses.length,
                              ),
                            )
                          : SliverToBoxAdapter(
                              child: _buildMultiColumnGrid(
                                filteredCourses,
                                crossAxisCount,
                              ),
                            ),
                    ),
                ],
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildMultiColumnGrid(List<dynamic> courses, int columns) {
    final rows = <Widget>[];
    for (var i = 0; i < courses.length; i += columns) {
      final rowChildren = <Widget>[];
      for (var col = 0; col < columns; col++) {
        final idx = i + col;
        if (col > 0) {
          rowChildren.add(const SizedBox(width: 16));
        }
        if (idx < courses.length) {
          final course = courses[idx];
          rowChildren.add(
            Expanded(
              child: _ModernCourseCard(
                course: course,
                expandBody: true,
                onTap: () => _openCourse(course),
              ),
            ),
          );
        } else {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rowChildren,
            ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _filterChip(String label, int count) {
    final isSelected = _selectedFilter == label;
    return ChoiceChip(
      label: Text("$label ($count)"),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedFilter = label),
      selectedColor: AppColor.primaryOrange,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: isSelected ? AppColor.primaryOrange : AppColor.borderColor,
      ),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColor.darkNavy,
        fontWeight: FontWeight.w700,
        fontSize: 12.5,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      showCheckmark: false,
    );
  }
}

class _ModernCourseCard extends StatelessWidget {
  final dynamic course;
  final VoidCallback onTap;
  final bool expandBody;

  const _ModernCourseCard({
    required this.course,
    required this.onTap,
    this.expandBody = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = course.status?.toLowerCase() == "pending";
    final duration = course.duration?.toString() ?? "";
    final whatsappUrl = course.whatsappLink?.toString().trim() ?? "";
    final hasStarted = course.classStatus != 'not_started';
    final showWhatsApp = !isPending && hasStarted && whatsappUrl.isNotEmpty;
    final meetUrl = course.meetLink?.toString().trim() ?? "";
    final isLiveNow = !isPending && course.isLive == true && meetUrl.isNotEmpty;
    final AttendanceController attendanceController =
        Get.isRegistered<AttendanceController>()
            ? Get.find<AttendanceController>()
            : Get.put(AttendanceController());

    final cardBody = Padding(
      padding: EdgeInsets.all(expandBody ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course.courseName ?? "Course Name",
            style: TextStyle(
              fontSize: expandBody ? 14.5 : 17,
              fontWeight: FontWeight.w800,
              color: AppColor.darkNavy,
              height: 1.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: expandBody ? 6 : 10),
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 14,
                color: AppColor.subtitleColor,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  course.mentorName ?? 'N/A',
                  style: TextStyle(
                    fontSize: expandBody ? 12 : 13,
                    color: AppColor.subtitleColor,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (duration.trim().isNotEmpty) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.schedule_rounded,
                  size: 13,
                  color: AppColor.subtitleColor,
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    duration,
                    style: TextStyle(
                      fontSize: expandBody ? 11.5 : 12,
                      color: AppColor.subtitleColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          if (isLiveNow) ...[
            const SizedBox(height: 12),
            Obx(() {
              final activeSession = attendanceController.activeSessionFor(
                courseName: course.courseName?.toString(),
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 40,
                    child: ElevatedButton.icon(
                      onPressed: () => attendanceController.joinClassAndOpenMeet(
                        admissionId: course.enrollmentId,
                        fallbackMeetLink: meetUrl,
                        openMeetUrl: (url) => _openWhatsApp(url ?? meetUrl),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.videocam_rounded, size: 17),
                      label: Text(
                        activeSession != null
                            ? 'Rejoin Live Class'
                            : 'Join Live Class',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (activeSession != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 38,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            attendanceController.endSession(activeSession.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.successGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.stop_circle_rounded, size: 16),
                        label: const Text(
                          'End Class',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            }),
          ],
          if (expandBody) const Spacer() else const SizedBox(height: 14),
          if (expandBody) const SizedBox(height: 10),
          const Divider(height: 1),
          SizedBox(height: expandBody ? 8 : 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isPending ? "Awaiting Verification" : "Continue Learning",
                  style: TextStyle(
                    fontSize: expandBody ? 12 : 13,
                    fontWeight: FontWeight.w700,
                    color: isPending
                        ? AppColor.subtitleColor
                        : AppColor.primaryOrange,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              if (showWhatsApp) ...[
                InkWell(
                  onTap: () => _openWhatsApp(whatsappUrl),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: expandBody ? 10 : 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D9488),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chat_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Group',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Icon(
                isPending
                    ? Icons.hourglass_top_rounded
                    : Icons.arrow_forward_rounded,
                size: expandBody ? 16 : 18,
                color: isPending
                    ? AppColor.subtitleColor
                    : AppColor.primaryOrange,
              ),
            ],
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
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
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                if (expandBody)
                  SizedBox(
                    height: 130,
                    width: double.infinity,
                    child: CachedNetworkImage(
                      imageUrl: course.courseImage ?? '',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey.shade100,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColor.primaryOrange,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColor.darkNavy,
                        child: const Icon(
                          Icons.school_outlined,
                          size: 40,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  )
                else
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: CachedNetworkImage(
                      imageUrl: course.courseImage ?? '',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey.shade100,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColor.primaryOrange,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColor.darkNavy,
                        child: const Icon(
                          Icons.school_outlined,
                          size: 48,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Color(0x990F172A),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isPending
                          ? AppColor.primaryOrange
                          : AppColor.successGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPending
                              ? Icons.schedule_rounded
                              : Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isPending ? "Pending" : "Approved",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.play_circle_fill_rounded,
                          size: 14,
                          color: AppColor.primaryOrange,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "${course.lessons ?? 0} Videos",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (expandBody) Expanded(child: cardBody) else cardBody,
          ],
        ),
      ),
    );
  }

  Future<void> _openWhatsApp(String url) async {
    var trimmed = url.trim();
    if (trimmed.isEmpty) {
      CustomDialogs.quickError(message: 'Group link is not available');
      return;
    }
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'https://$trimmed';
    }
    try {
      final uri = Uri.parse(trimmed);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        final fallback = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        if (!fallback) {
          CustomDialogs.quickError(message: 'Could not open WhatsApp group');
        }
      }
    } catch (_) {
      CustomDialogs.quickError(message: 'Invalid WhatsApp group link');
    }
  }
}
