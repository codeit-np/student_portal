import 'package:cached_network_image/cached_network_image.dart';
import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class MycourseView extends GetView<CourseController> {
  const MycourseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(title: const Text("My Courses")),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final crossAxisCount = width < 640 ? 1 : (width < 1024 ? 2 : 3);

          return Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: AppColor.primaryOrange),
              );
            }

            final courses = controller.courses.value.data;

            if (courses.isEmpty) {
              return const AppEmptyState(
                icon: Icons.school_outlined,
                title: "No courses enrolled yet",
                subtitle:
                    "Browse upcoming classes and enroll to start learning.",
              );
            }

            return RefreshIndicator(
              color: AppColor.primaryOrange,
              onRefresh: () async => controller.getCourses(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Row(
                        children: [
                          StatusPill(
                            label: "${courses.length} Enrolled Courses",
                            color: AppColor.primaryOrange,
                            icon: Icons.menu_book_rounded,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: crossAxisCount == 1
                        ? SliverList(
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final course = courses[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _CourseCard(
                                  course: course,
                                  onTap: () => _openCourse(course),
                                ),
                              );
                            }, childCount: courses.length),
                          )
                        : SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 0.92,
                                ),
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final course = courses[index];
                              return _CourseCard(
                                course: course,
                                onTap: () => _openCourse(course),
                              );
                            }, childCount: courses.length),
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
}

class _CourseCard extends StatelessWidget {
  final dynamic course;
  final VoidCallback onTap;

  const _CourseCard({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isPending = course.status?.toLowerCase() == "pending";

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
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.primaryOrange,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColor.backgroundColor,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        size: 48,
                        color: AppColor.subtitleColor,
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
                          size: 14,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isPending ? "Pending" : "Approved",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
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
                      height: 1.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 16,
                        color: AppColor.subtitleColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "Mentor: ${course.mentorName ?? 'N/A'}",
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColor.subtitleColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.play_circle_fill_rounded,
                            size: 18,
                            color: AppColor.primaryOrange,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "${course.lessons ?? 0} Videos",
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColor.darkNavy,
                            ),
                          ),
                        ],
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: AppColor.subtitleColor,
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
