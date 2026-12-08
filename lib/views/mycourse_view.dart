import 'package:cached_network_image/cached_network_image.dart';
import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MycourseView extends StatefulWidget {
  const MycourseView({super.key});

  @override
  State<MycourseView> createState() => _MycourseViewState();
}

class _MycourseViewState extends State<MycourseView> {
  final CourseController controller = Get.find<CourseController>();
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
          final crossAxisCount = width < 640 ? 1 : (width < 1024 ? 2 : 3);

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
                          : SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.84,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final course = filteredCourses[index];
                                  return _ModernCourseCard(
                                    course: course,
                                    onTap: () => _openCourse(course),
                                  );
                                },
                                childCount: filteredCourses.length,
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

  const _ModernCourseCard({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isPending = course.status?.toLowerCase() == "pending";
    final duration = course.duration?.toString() ?? "";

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
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.courseName ?? "Course Name",
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColor.darkNavy,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 15,
                        color: AppColor.subtitleColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          course.mentorName ?? 'N/A',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColor.subtitleColor,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (duration.trim().isNotEmpty) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: AppColor.subtitleColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          duration,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColor.subtitleColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isPending ? "Awaiting Verification" : "Continue Learning",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isPending
                              ? AppColor.subtitleColor
                              : AppColor.primaryOrange,
                        ),
                      ),
                      Icon(
                        isPending
                            ? Icons.hourglass_top_rounded
                            : Icons.arrow_forward_rounded,
                        size: 18,
                        color: isPending
                            ? AppColor.subtitleColor
                            : AppColor.primaryOrange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
