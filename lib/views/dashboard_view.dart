import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:codeit/controller/attendance_controller.dart';
import 'package:codeit/controller/auth_controller.dart';
import 'package:codeit/controller/certificate_controller.dart';
import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/controller/googlemeet_controller.dart';
import 'package:codeit/controller/notice_controller.dart';
import 'package:codeit/controller/storage_controller.dart';
import 'package:codeit/model/attendance_model.dart';
import 'package:codeit/model/googlemeet_model.dart';
import 'package:codeit/model/notice_model.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/app_strings.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/views/ask_mentor_view.dart';
import 'package:codeit/views/attendance_report_view.dart';
import 'package:codeit/views/intern_room_view.dart';
import 'package:codeit/views/interview_prep_view.dart';
import 'package:codeit/views/rewards_view.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final courseController = Get.find<CourseController>();
    final authController = Get.find<AuthController>();
    final certificateController = Get.find<CertificateController>();
    final googleMeetController = Get.put(GoogleMeetController());
    final attendanceController = Get.put(AttendanceController());
    final noticeController = Get.put(NoticeController());
    final box = GetStorage();
    final biometricSupport = box.read("biometricSupport");

    return Obx(() {
      final user = authController.profile.value.user;
      final userName = (user?.name?.trim().isNotEmpty ?? false)
          ? user!.name!.trim()
          : "Student";
      final firstName = userName.split(RegExp(r'\s+')).first;
      final initials = userName
          .split(RegExp(r'\s+'))
          .where((p) => p.isNotEmpty)
          .take(2)
          .map((p) => p[0].toUpperCase())
          .join();

      return Scaffold(
        backgroundColor: AppColor.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          toolbarHeight: 64,
          leading: Builder(
            builder: (context) => Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Center(
                child: InkWell(
                  onTap: () => Scaffold.of(context).openDrawer(),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColor.primaryOrangeLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColor.primaryOrange.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Icon(
                      Icons.menu_rounded,
                      color: AppColor.primaryOrange,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
          title: Image.asset(AppStrings.logo, width: 102),
          actions: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColor.primaryOrangeLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColor.primaryOrange.withValues(alpha: 0.25),
                ),
              ),
              child: const Text(
                "v5.0.10",
                style: TextStyle(
                  color: AppColor.primaryOrange,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE86346), AppColor.primaryOrange],
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials.isEmpty ? "S" : initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(color: AppColor.borderColor, height: 1),
          ),
        ),
        drawer: _buildDrawer(
          authController: authController,
          courseController: courseController,
          biometricSupport: biometricSupport,
          initials: initials.isEmpty ? "S" : initials,
        ),
        body:
            courseController.isLoading.value &&
                courseController.courses.value.data.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppColor.primaryOrange),
              )
            : RefreshIndicator(
                color: AppColor.primaryOrange,
                onRefresh: () async {
                  await Future.wait([
                    courseController.getCourses(),
                    googleMeetController.getLiveClasses(),
                    certificateController.getCertificated(),
                    attendanceController.fetchAttendance(),
                    noticeController.fetchNotices(),
                  ]);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 880),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (noticeController.notices.isNotEmpty) ...[
                            _buildNoticesSection(noticeController.notices),
                            const SizedBox(height: 16),
                          ],

                          // Vibrant Gradient Hero Banner
                          _buildHeroBanner(firstName),

                          // Live Classes Section (Top Action Priority)
                          if (googleMeetController.liveClasses.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                const Text(
                                  "Live Classes",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColor.darkNavy,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const StatusPill(
                                  label: "LIVE NOW",
                                  color: AppColor.successGreen,
                                  icon: Icons.sensors_rounded,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  googleMeetController.liveClasses.length,
                              itemBuilder: (context, index) {
                                final liveItem =
                                    googleMeetController.liveClasses[index];
                                final matchedCourse = courseController
                                    .courses
                                    .value
                                    .data
                                    .cast<dynamic>()
                                    .firstWhere(
                                      (c) =>
                                          (c.courseName
                                                  ?.toString()
                                                  .trim()
                                                  .toLowerCase() ??
                                              '') ==
                                          (liveItem.courseName
                                                  ?.trim()
                                                  .toLowerCase() ??
                                              ''),
                                      orElse: () => null,
                                    );
                                final activeSession = attendanceController
                                    .activeSessionFor(
                                      classGroupId: liveItem.id,
                                      courseName: liveItem.courseName,
                                    );
                                final resolvedAdmissionId =
                                    liveItem.admissionId ??
                                    matchedCourse?.enrollmentId;
                                final activeAttId =
                                    activeSession?.id ??
                                    liveItem.activeAttendanceId;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _LiveClassCard(
                                    data: liveItem,
                                    courseController: courseController,
                                    activeSession: activeSession,
                                    onJoin: () => attendanceController
                                        .joinClassAndOpenMeet(
                                          admissionId: resolvedAdmissionId,
                                          fallbackMeetLink: liveItem.meetLink,
                                          openMeetUrl: _launchUrl,
                                        ),
                                    onEndClass: activeAttId != null
                                        ? () => attendanceController.endSession(
                                            activeAttId,
                                          )
                                        : null,
                                    onOpenGroup: (url) => _launchUrl(url),
                                  ),
                                );
                              },
                            ),
                          ],
                          const SizedBox(height: 18),

                          // Colorful Quick Actions Strip
                          _buildQuickActions(courseController),
                          const SizedBox(height: 12),

                          // Direct Ask Mentor Card
                          InkWell(
                            onTap: () => Get.to(() => const AskMentorView()),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColor.primaryOrange.withValues(
                                    alpha: 0.25,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColor.primaryOrangeLight,
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: const Icon(
                                      Icons.forum_rounded,
                                      color: AppColor.primaryOrange,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Ask Your Mentor',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: AppColor.darkNavy,
                                          ),
                                        ),
                                        SizedBox(height: 1),
                                        Text(
                                          'Having a problem in class? Message your batch mentor.',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: AppColor.subtitleColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 15,
                                    color: AppColor.primaryOrange,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Vibrant Gradient Bento Stat Cards
                          Row(
                            children: [
                              Expanded(
                                child: _buildGradientStatCard(
                                  icon: Icons.menu_book_rounded,
                                  colors: const [
                                    AppColor.darkNavy,
                                    Color(0xFF334155),
                                  ],
                                  shadowColor: AppColor.darkNavy,
                                  title: 'Active Courses',
                                  value:
                                      '${courseController.activeCourses.value}',
                                  onTap: () => Get.toNamed(AppRoutes.mycourse),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildGradientStatCard(
                                  icon: Icons.workspace_premium_rounded,
                                  colors: const [
                                    Color(0xFFE86346),
                                    AppColor.primaryOrangeDark,
                                  ],
                                  shadowColor: AppColor.primaryOrange,
                                  title: 'Certificates',
                                  value:
                                      '${certificateController.certificates.value.data.length}',
                                  onTap: () =>
                                      Get.toNamed(AppRoutes.certificates),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // My Courses Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'My Courses',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColor.darkNavy,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  courseController.getCourses();
                                  Get.toNamed(AppRoutes.mycourse);
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFE86346),
                                        AppColor.primaryOrange,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'See All',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          if (courseController.courses.value.data.isEmpty)
                            AppSurfaceCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 28,
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.school_outlined,
                                    size: 42,
                                    color: AppColor.subtitleColor.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    "No enrolled courses yet",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.darkNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    "Your enrolled courses and recorded videos will appear here.",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColor.subtitleColor,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.builder(
                              itemCount:
                                  courseController.courses.value.data.length > 4
                                  ? 4
                                  : courseController.courses.value.data.length,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                final course =
                                    courseController.courses.value.data[index];
                                return _buildModernCourseCard(
                                  course,
                                  courseController,
                                );
                              },
                            ),
                          if (googleMeetController.liveClasses.isNotEmpty &&
                              (_hasCurrentClassAttendance(
                                attendanceController,
                                googleMeetController.liveClasses,
                              ))) ...[
                            const SizedBox(height: 24),
                            _buildAttendanceSection(
                              attendanceController,
                              googleMeetController.liveClasses,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      );
    });
  }

  String _formatNoticeDate(DateTime dt) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[dt.weekday - 1]}, ${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  Widget _buildNoticesSection(List<StudentNotice> notices) {
    return Column(
      children: notices.map((notice) {
        final isCancel = notice.isCancel;
        final bg = isCancel ? const Color(0xFFFFF1F2) : const Color(0xFFFFFBEB);
        final border = isCancel
            ? const Color(0xFFFECDD3)
            : const Color(0xFFFDE68A);
        final iconBg = isCancel
            ? const Color(0xFFFFE4E6)
            : const Color(0xFFFEF3C7);
        final iconFg = isCancel
            ? const Color(0xFFE11D48)
            : const Color(0xFFB45309);
        final titleFg = isCancel
            ? const Color(0xFF881337)
            : const Color(0xFF78350F);
        final bodyFg = isCancel
            ? const Color(0xFF9F1239)
            : const Color(0xFF92400E);
        final pillFg = isCancel
            ? const Color(0xFFBE123C)
            : const Color(0xFF92400E);
        final batchLabel = (notice.courseName?.trim().isNotEmpty ?? false)
            ? notice.courseName!.trim()
            : (notice.batchName?.trim() ?? '');

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isCancel ? Icons.event_busy_rounded : Icons.campaign_rounded,
                  color: iconFg,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          notice.title,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: titleFg,
                          ),
                        ),
                        if (batchLabel.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: iconBg,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              batchLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: pillFg,
                              ),
                            ),
                          ),
                        if (notice.noticeDate != null)
                          Text(
                            _formatNoticeDate(notice.noticeDate!),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColor.subtitleColor,
                            ),
                          ),
                        if (notice.nepaliDate != null &&
                            notice.nepaliDate!.isNotEmpty)
                          Text(
                            '(${notice.nepaliDate!})',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: pillFg,
                            ),
                          ),
                      ],
                    ),
                    if (notice.message.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        notice.message.trim(),
                        style: TextStyle(
                          fontSize: 13,
                          color: bodyFg,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHeroBanner(String firstName) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColor.darkNavy,
            AppColor.primaryOrangeDark,
            AppColor.primaryOrange,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryOrange.withValues(alpha: 0.24),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -45,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE86346).withValues(alpha: 0.22),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Text(
                    "STUDENT PORTAL",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Welcome back, $firstName!",
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Pick up where you left off, join live sessions, and download your certificates.",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(CourseController courseController) {
    final actions = [
      (
        icon: Icons.play_lesson_rounded,
        label: 'Courses',
        color: AppColor.primaryOrange,
        bg: AppColor.primaryOrangeLight,
        onTap: () {
          courseController.getCourses();
          Get.toNamed(AppRoutes.mycourse);
        },
      ),
      (
        icon: Icons.event_available_rounded,
        label: 'Upcoming',
        color: AppColor.darkNavy,
        bg: const Color(0xFFF1F5F9),
        onTap: () => Get.toNamed(AppRoutes.upcoming),
      ),
      (
        icon: Icons.workspace_premium_rounded,
        label: 'Certificates',
        color: const Color(0xFF9333EA),
        bg: const Color(0xFFFAF5FF),
        onTap: () => Get.toNamed(AppRoutes.certificates),
      ),
      (
        icon: Icons.receipt_long_rounded,
        label: 'Receipts',
        color: AppColor.successGreen,
        bg: AppColor.successBg,
        onTap: () => Get.toNamed(AppRoutes.receipts),
      ),
    ];

    return Row(
      children: actions.map((item) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: item == actions.last ? 0 : 10),
            child: InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: item.bg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: item.color.withValues(alpha: 0.22)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: item.color,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: item.color.withValues(alpha: 0.28),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(item.icon, color: Colors.white, size: 19),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: item.color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGradientStatCard({
    required IconData icon,
    required List<Color> colors,
    required Color shadowColor,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.26),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                Icon(
                  Icons.arrow_outward_rounded,
                  size: 18,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernCourseCard(
    dynamic course,
    CourseController courseController,
  ) {
    final isPending = course.status?.toLowerCase() == "pending";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkNavy.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          if (course.status?.toLowerCase() == "approved" &&
              course.enrollmentId != null) {
            courseController.getCourse(course.enrollmentId!);
            Get.toNamed(AppRoutes.course);
          } else {
            CustomDialogs.warning(
              title: "Pending Approval",
              message:
                  "Your enrollment is being processed. We'll notify you once approved.",
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: CachedNetworkImage(
                    imageUrl: course.courseImage ?? '',
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey.shade100,
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColor.primaryOrange,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColor.backgroundColor,
                      child: const Icon(
                        Icons.school_outlined,
                        color: AppColor.subtitleColor,
                      ),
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
                      course.courseName ?? 'Untitled Course',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 14,
                          color: AppColor.subtitleColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            course.mentorName ?? 'N/A',
                            style: const TextStyle(
                              fontSize: 12,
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
                        Flexible(
                          child: StatusPill(
                            label: isPending ? "Pending" : "Approved",
                            color: isPending
                                ? AppColor.primaryOrange
                                : AppColor.successGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primaryOrangeLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.play_circle_fill_rounded,
                                size: 14,
                                color: AppColor.primaryOrange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "${course.lessons ?? 0} Videos",
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primaryOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColor.subtitleColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer({
    required AuthController authController,
    required CourseController courseController,
    required dynamic biometricSupport,
    required String initials,
  }) {
    final user = authController.profile.value.user;
    return Drawer(
      backgroundColor: AppColor.darkNavy,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColor.primaryOrange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.code_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'CODE IT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColor.primaryOrange.withValues(
                            alpha: 0.2,
                          ),
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Color(0xFFF49781),
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name ?? '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email ?? '',
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Divider(color: Colors.white12),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerSectionLabel('LEARNING'),
                  _buildDrawerItem(
                    icon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    selected: true,
                    onTap: () => Get.back(),
                  ),
                  _buildDrawerItem(
                    icon: Icons.menu_book_rounded,
                    title: 'My Courses',
                    onTap: () {
                      Get.back();
                      courseController.getCourses();
                      Get.toNamed(AppRoutes.mycourse);
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.fact_check_rounded,
                    title: 'My Attendance',
                    onTap: () {
                      Get.back();
                      Get.to(() => const AttendanceReportView());
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.forum_rounded,
                    title: 'Ask Mentor',
                    onTap: () {
                      Get.back();
                      Get.to(() => const AskMentorView());
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.workspaces_rounded,
                    title: 'Intern Room',
                    onTap: () {
                      Get.back();
                      Get.to(() => const InternRoomView());
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.quiz_rounded,
                    title: 'Interview Prep',
                    onTap: () {
                      Get.back();
                      Get.to(() => const InterviewPrepView());
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.explore_rounded,
                    title: 'Upcoming Classes',
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.upcoming);
                    },
                  ),
                  const Divider(color: Colors.white12, height: 20),
                  _buildDrawerSectionLabel('RECORDS'),
                  _buildDrawerItem(
                    icon: Icons.workspace_premium_rounded,
                    title: 'Certificates',
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.certificates);
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.receipt_long_rounded,
                    title: 'Payment Receipts',
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.receipts);
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.card_giftcard_rounded,
                    title: 'Rewards',
                    onTap: () {
                      Get.back();
                      Get.to(() => const RewardsView());
                    },
                  ),
                  const Divider(color: Colors.white12, height: 20),
                  _buildDrawerSectionLabel('ACCOUNT & SETTINGS'),
                  _buildDrawerItem(
                    icon: Icons.lock_outline_rounded,
                    title: 'Change Password',
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.resetPassword);
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.description_outlined,
                    title: 'Terms & Conditions',
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.terms);
                    },
                  ),
                  if (biometricSupport == true)
                    Obx(
                      () => SwitchListTile(
                        activeThumbColor: AppColor.primaryOrange,
                        title: const Text(
                          "Biometric Login",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        value: authController.biometric.value,
                        onChanged: (bool value) {
                          if (value) {
                            authController.enableBiomatric();
                          } else {
                            authController.disableBiomatric();
                          }
                        },
                        secondary: const Icon(
                          Icons.fingerprint_rounded,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  _buildDrawerItem(
                    icon: Icons.delete_outline_rounded,
                    title: 'Delete Account',
                    onTap: () {
                      Get.back();
                      Get.toNamed(AppRoutes.deleteaccount);
                    },
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white12),
            _buildDrawerItem(
              icon: Icons.logout_rounded,
              title: 'Logout',
              onTap: () {
                CustomDialogs.confirmation(
                  title: "Logout",
                  message: "Do you want to continue?",
                  onConfirm: () {
                    final biometricSupported =
                        GetStorage().read("biometricSupport") == true;
                    if (!biometricSupported) {
                      StorageController().deleteToken();
                    }
                    authController.reset();
                    Get.offAllNamed(AppRoutes.login);
                  },
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerSectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: selected
            ? AppColor.primaryOrange.withValues(alpha: 0.2)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          leading: Icon(
            icon,
            color: selected ? AppColor.primaryOrange : Colors.white70,
            size: 20,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  bool _matchesCurrentClasses(
    int? classGroupId,
    String? courseName,
    List<Datum> liveClasses,
  ) {
    final normCourse = courseName?.trim().toLowerCase() ?? '';
    return liveClasses.any((live) {
      if (classGroupId != null && live.id != null) {
        return classGroupId == live.id;
      }
      final liveCourse = live.courseName?.trim().toLowerCase() ?? '';
      return normCourse.isNotEmpty && normCourse == liveCourse;
    });
  }

  bool _hasCurrentClassAttendance(
    AttendanceController attendanceController,
    List<Datum> liveClasses,
  ) {
    return attendanceController.history.any(
          (a) =>
              _matchesCurrentClasses(a.classGroupId, a.courseName, liveClasses),
        ) ||
        attendanceController.batches.any(
          (b) =>
              _matchesCurrentClasses(b.classGroupId, b.courseName, liveClasses),
        ) ||
        attendanceController.activeSessions.any(
          (a) =>
              _matchesCurrentClasses(a.classGroupId, a.courseName, liveClasses),
        );
  }

  Widget _buildAttendanceSection(
    AttendanceController attendanceController,
    List<Datum> liveClasses,
  ) {
    final records = attendanceController.history
        .where(
          (a) =>
              _matchesCurrentClasses(a.classGroupId, a.courseName, liveClasses),
        )
        .take(10)
        .toList();
    final batches = attendanceController.batches
        .where(
          (b) =>
              _matchesCurrentClasses(b.classGroupId, b.courseName, liveClasses),
        )
        .toList();
    return AppSurfaceCard(
      padding: const EdgeInsets.all(18),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColor.primaryOrangeLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.fact_check_rounded,
                  size: 18,
                  color: AppColor.primaryOrange,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Class Attendance',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Recorded when you join a live class. Open sessions end after 3 hours.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColor.subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => Get.to(() => const AttendanceReportView()),
                style: TextButton.styleFrom(
                  foregroundColor: AppColor.primaryOrange,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  backgroundColor: AppColor.primaryOrangeLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.bar_chart_rounded, size: 16),
                label: const Text(
                  'View Report',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (batches.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Export PDF:',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColor.subtitleColor,
                  ),
                ),
                ...batches.map(
                  (b) => Builder(
                    builder: (btnCtx) => InkWell(
                      onTap: () => AttendanceReportView.exportBatchPdf(
                        btnCtx,
                        btnCtx,
                        attendanceController,
                        b.classGroupId,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.backgroundColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColor.borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.picture_as_pdf_rounded,
                              size: 13,
                              color: AppColor.primaryOrange,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              b.courseName ?? b.batchName ?? 'Report',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColor.darkNavy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColor.borderColor),
          const SizedBox(height: 10),
          if (records.isEmpty)
            const Text(
              'No session history recorded yet.',
              style: TextStyle(fontSize: 12.5, color: AppColor.subtitleColor),
            )
          else
            ...records.map(
              (att) => _buildAttendanceRow(att, attendanceController),
            ),
        ],
      ),
    );
  }

  Widget _buildAttendanceRow(
    StudentAttendance att,
    AttendanceController attendanceController,
  ) {
    String fmtTime(DateTime? dt) {
      if (dt == null) return '-';
      final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final min = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      return '$hour12:$min $period';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  att.courseName ?? 'Live Class',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkNavy,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (att.isActive)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.successBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 7, color: AppColor.successGreen),
                      SizedBox(width: 4),
                      Text(
                        'In Class',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColor.successGreen,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Text(
                  att.durationLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: att.autoEnded
                        ? AppColor.warningAmber
                        : AppColor.darkNavy,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${att.date ?? '-'} • ${fmtTime(att.joinedAt)} - ${att.endedAt != null ? fmtTime(att.endedAt) : 'Ongoing'}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColor.subtitleColor,
                  ),
                ),
              ),
              if (att.isActive)
                SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    onPressed: () => attendanceController.endSession(att.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.successGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'End Class',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else
                const Text(
                  'Completed',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColor.subtitleColor,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String? url) async {
    var trimmed = url?.trim() ?? '';
    if (trimmed.isEmpty) {
      CustomDialogs.quickError(message: 'Meeting link is not available');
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
        final fallback = await launchUrl(uri, mode: LaunchMode.platformDefault);
        if (!fallback) {
          CustomDialogs.quickError(message: 'Could not open the meeting link');
        }
      }
    } catch (_) {
      CustomDialogs.quickError(message: 'Could not open the meeting link');
    }
  }
}

class _LiveClassCard extends StatefulWidget {
  final Datum data;
  final CourseController courseController;
  final StudentAttendance? activeSession;
  final VoidCallback onJoin;
  final VoidCallback? onEndClass;
  final void Function(String url) onOpenGroup;

  const _LiveClassCard({
    required this.data,
    required this.courseController,
    this.activeSession,
    required this.onJoin,
    this.onEndClass,
    required this.onOpenGroup,
  });

  @override
  State<_LiveClassCard> createState() => _LiveClassCardState();
}

class _LiveClassCardState extends State<_LiveClassCard> {
  Timer? _timer;
  String? _countdownText;
  String? _joinRemainingText;
  String? _opensAtLabel;
  bool _isLiveNow = false;
  bool _isEnded = false;
  bool _canJoinNow = true;

  String _formatTime12h(DateTime dt) {
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hStr = h12.toString().padLeft(2, '0');
    final mStr = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hStr:$mStr $period';
  }

  @override
  void initState() {
    super.initState();
    _updateCountdown();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateCountdown(),
    );
  }

  @override
  void didUpdateWidget(covariant _LiveClassCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data.classTime != widget.data.classTime) {
      _updateCountdown();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateCountdown() {
    final raw = widget.data.classTime?.trim() ?? '';
    final parsed = _parseTimeRange(raw);
    if (parsed == null) {
      if (_countdownText != null || _isLiveNow || _isEnded) {
        setState(() {
          _countdownText = null;
          _isLiveNow = false;
          _isEnded = false;
        });
      }
      return;
    }

    final now = DateTime.now();
    final parsedStartDate = widget.data.startDate != null
        ? DateTime.tryParse(widget.data.startDate!)
        : null;
    final baseDay =
        (parsedStartDate != null &&
            DateTime(
              parsedStartDate.year,
              parsedStartDate.month,
              parsedStartDate.day,
            ).isAfter(DateTime(now.year, now.month, now.day)))
        ? parsedStartDate
        : now;

    final start = DateTime(
      baseDay.year,
      baseDay.month,
      baseDay.day,
      parsed.$1,
      parsed.$2,
    );
    var end = parsed.$3 != null
        ? DateTime(
            baseDay.year,
            baseDay.month,
            baseDay.day,
            parsed.$3!,
            parsed.$4!,
          )
        : start.add(const Duration(minutes: 90));
    if (end.isBefore(start)) {
      end = end.add(const Duration(days: 1));
    }

    if (!now.isBefore(start) && now.isBefore(end)) {
      if (!_isLiveNow ||
          _isEnded ||
          !_canJoinNow ||
          _countdownText != 'Class Started') {
        setState(() {
          _isLiveNow = true;
          _isEnded = false;
          _canJoinNow = true;
          _joinRemainingText = null;
          _countdownText = 'Class Started';
        });
      }
      return;
    }

    if (!now.isBefore(end)) {
      if (_isLiveNow ||
          !_isEnded ||
          _canJoinNow ||
          _countdownText != 'Class Ended') {
        setState(() {
          _isLiveNow = false;
          _isEnded = true;
          _canJoinNow = false;
          _joinRemainingText = null;
          _countdownText = 'Class Ended';
        });
      }
      return;
    }

    final diff = start.difference(now);
    final d = diff.inDays;
    final h = (diff.inHours % 24).toString().padLeft(2, '0');
    final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
    final nextText = d > 0
        ? 'Starts in  ${d}d ${h}h ${m}m ${s}s'
        : 'Starts in  ${h}h ${m}m ${s}s';

    final opensAt =
        widget.data.joinOpensAt ?? start.subtract(const Duration(minutes: 15));
    final opensLabel = _formatTime12h(opensAt);
    final isJoined = widget.activeSession != null || widget.data.isJoined;
    final allowed = isJoined || !now.isBefore(opensAt);
    String? nextJoinRem;
    if (!allowed) {
      final jDiff = opensAt.difference(now);
      final jd = jDiff.inDays;
      final jhRaw = jDiff.inHours % 24;
      final jm = (jDiff.inMinutes % 60).toString().padLeft(2, '0');
      final js = (jDiff.inSeconds % 60).toString().padLeft(2, '0');
      nextJoinRem = jd > 0
          ? '${jd}d ${jhRaw}h ${jm}m'
          : jhRaw > 0
          ? '${jhRaw}h ${jm}m ${js}s'
          : '${jm}m ${js}s';
    }

    if (_isLiveNow ||
        _isEnded ||
        _canJoinNow != allowed ||
        _joinRemainingText != nextJoinRem ||
        _opensAtLabel != opensLabel ||
        _countdownText != nextText) {
      setState(() {
        _isLiveNow = false;
        _isEnded = false;
        _canJoinNow = allowed;
        _joinRemainingText = nextJoinRem;
        _opensAtLabel = opensLabel;
        _countdownText = nextText;
      });
    }
  }

  (int, int, int?, int?)? _parseTimeRange(String input) {
    final matches = RegExp(
      r'(\d{1,2})(?::(\d{2}))?\s*(am|pm)?',
      caseSensitive: false,
    ).allMatches(input).toList();
    if (matches.isEmpty) return null;

    int to24Hour(int hour, String? period) {
      if (period == null) return hour % 24;
      final lower = period.toLowerCase();
      if (lower == 'pm' && hour < 12) return hour + 12;
      if (lower == 'am' && hour == 12) return 0;
      return hour;
    }

    final m1 = matches.first;
    final p1 = m1.group(3) ?? (matches.length > 1 ? matches[1].group(3) : null);
    final sh = to24Hour(int.parse(m1.group(1)!), p1);
    final sm = int.tryParse(m1.group(2) ?? '0') ?? 0;

    if (matches.length > 1) {
      final m2 = matches[1];
      final eh = to24Hour(int.parse(m2.group(1)!), m2.group(3));
      final em = int.tryParse(m2.group(2) ?? '0') ?? 0;
      return (sh, sm, eh, em);
    }
    return (sh, sm, null, null);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final courseName = data.courseName?.trim() ?? 'Live Class';
    final matchedCourse = widget.courseController.courses.value.data
        .cast<dynamic>()
        .firstWhere(
          (c) =>
              (c.courseName?.toString().trim().toLowerCase() ?? '') ==
              courseName.toLowerCase(),
          orElse: () => null,
        );
    final videoCount = data.videosCount ?? matchedCourse?.lessons;
    final hasStarted = data.hasStarted ?? true;
    final whatsappUrl = hasStarted ? (data.whatsappLink?.trim() ?? '') : '';
    final hasMeet = (data.meetLink?.trim().isNotEmpty ?? false);

    final isJoined = widget.activeSession != null || data.isJoined;
    final canPressJoin =
        hasMeet && (_canJoinNow || isJoined || (data.canJoin ?? false));
    final joinLabel = !hasMeet
        ? 'Join Google Meet'
        : _isEnded
        ? 'Google Meet · Class Ended'
        : !canPressJoin && _joinRemainingText != null
        ? (_opensAtLabel != null
              ? 'Join Google Meet · $_opensAtLabel NPT ($_joinRemainingText)'
              : 'Join Google Meet · $_joinRemainingText')
        : isJoined
        ? 'Rejoin Google Meet'
        : 'Join Google Meet';

    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: const Color(0xFF0B1324),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkNavy.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -36,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.primaryOrange.withValues(alpha: 0.16),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top pills: Google Meet Live + Class Time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.video_call_rounded,
                            size: 14,
                            color: Color(0xFF34A853),
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Google Meet Live',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF10B981,
                          ).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              size: 13,
                              color: Color(0xFF6EE7B7),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                data.classTime ?? 'N/A',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFA7F3D0),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Course Title
                Text(
                  courseName,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                // Mentor + Countdown Pill (shared wrapping row for compactness)
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cast_for_education_rounded,
                          size: 14.5,
                          color: AppColor.primaryOrange,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          data.mentorName ?? 'Mentor',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                    if (_countdownText != null)
                      Builder(
                        builder: (context) {
                          final Color accent = _isLiveNow
                              ? AppColor.successGreen
                              : _isEnded
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFFF59E0B);
                          final Color textColor = _isLiveNow
                              ? const Color(0xFFA7F3D0)
                              : _isEnded
                              ? Colors.white70
                              : const Color(0xFFFDE68A);
                          final IconData statusIcon = _isLiveNow
                              ? Icons.sensors_rounded
                              : _isEnded
                              ? Icons.check_circle_outline_rounded
                              : Icons.hourglass_bottom_rounded;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, size: 13, color: textColor),
                                const SizedBox(width: 5),
                                Text(
                                  _countdownText!,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 11),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
                const SizedBox(height: 10),

                // Bottom Action Row(s): Join Google Meet + End Class + Group + Video Count
                Builder(
                  builder: (context) {
                    final joinButton = SizedBox(
                      height: 40,
                      child: ElevatedButton.icon(
                        onPressed: canPressJoin ? widget.onJoin : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryOrange,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFF1E293B),
                          disabledForegroundColor: Colors.white70,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 40),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          side: !canPressJoin
                              ? BorderSide(
                                  color: Colors.white.withValues(alpha: 0.12),
                                )
                              : BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        icon: Icon(
                          !hasMeet
                              ? Icons.videocam_off_rounded
                              : !canPressJoin
                              ? Icons.lock_rounded
                              : Icons.videocam_rounded,
                          size: 16,
                        ),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Text(
                            joinLabel,
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    );

                    Widget buildGroupButton({required bool expanded}) {
                      final btn = SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () => widget.onOpenGroup(whatsappUrl),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D9488),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.chat_rounded, size: 16),
                          label: const Text(
                            'Group',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                      return expanded ? Expanded(child: btn) : btn;
                    }

                    final videoBadge = videoCount == null
                        ? null
                        : InkWell(
                            onTap: matchedCourse?.enrollmentId != null
                                ? () {
                                    widget.courseController.getCourse(
                                      matchedCourse.enrollmentId!,
                                    );
                                    Get.toNamed(AppRoutes.course);
                                  }
                                : null,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: 44,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.play_circle_fill_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$videoCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );

                    final stackActions =
                        !canPressJoin || widget.onEndClass != null;

                    if (stackActions) {
                      final secondaryActions = <Widget>[
                        if (widget.onEndClass != null)
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: ElevatedButton.icon(
                                onPressed: widget.onEndClass,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColor.successGreen,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.stop_circle_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'End Class',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (whatsappUrl.isNotEmpty) ...[
                          if (widget.onEndClass != null)
                            const SizedBox(width: 8),
                          buildGroupButton(expanded: true),
                        ],
                        if (videoBadge != null) ...[
                          if (widget.onEndClass != null ||
                              whatsappUrl.isNotEmpty)
                            const SizedBox(width: 8),
                          videoBadge,
                        ],
                      ];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          joinButton,
                          if (secondaryActions.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Row(children: secondaryActions),
                          ],
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: joinButton),
                        if (whatsappUrl.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          buildGroupButton(expanded: false),
                        ],
                        if (videoBadge != null) ...[
                          const SizedBox(width: 8),
                          videoBadge,
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
