import 'package:cached_network_image/cached_network_image.dart';
import 'package:codeit/controller/course_controller.dart';
import 'package:codeit/controller/video_controller.dart';
import 'package:codeit/model/course_note_model.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class CourseView extends StatefulWidget {
  const CourseView({super.key});

  @override
  State<CourseView> createState() => _CourseViewState();
}

class _CourseViewState extends State<CourseView> {
  final CourseController controller = Get.find<CourseController>();
  final VideoController videoController = Get.find<VideoController>();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  int _selectedTab = 0; // 0 = Lessons, 1 = Notes

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openNoteUrl(String? url) async {
    final trimmed = url?.trim() ?? '';
    if (trimmed.isEmpty) {
      CustomDialogs.quickError(message: "Resource link is unavailable.");
      return;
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
          CustomDialogs.quickError(message: "Could not open this resource.");
        }
      }
    } catch (_) {
      CustomDialogs.quickError(message: "Invalid resource link.");
    }
  }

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
        final watchedCount = videoController.countWatched(allVideos);
        final courseProgress =
            allVideos.isEmpty ? 0.0 : watchedCount / allVideos.length;
        final progressPercent = (courseProgress * 100).round();
        final allNotes = controller.courseNotes;
        final enrollmentId = courseDetails?.enrollmentId;
        final q = _searchQuery.trim().toLowerCase();

        final filteredVideos = q.isEmpty
            ? allVideos
            : allVideos.where((v) {
                final title = (v.title ?? "").toLowerCase();
                final posted = (v.posted ?? "").toLowerCase();
                return title.contains(q) || posted.contains(q);
              }).toList();

        final filteredNotes = q.isEmpty
            ? allNotes.toList()
            : allNotes.where((n) {
                final title = (n.noteTitle ?? "").toLowerCase();
                final desc = (n.noteDescription ?? "").toLowerCase();
                final posted = (n.postedOn ?? "").toLowerCase();
                return title.contains(q) ||
                    desc.contains(q) ||
                    posted.contains(q);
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
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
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
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Your Progress",
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.darkNavy,
                                    ),
                                  ),
                                  Text(
                                    "$watchedCount / ${allVideos.length} Watched ($progressPercent%)",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.primaryOrange,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: courseProgress,
                                  minHeight: 8,
                                  backgroundColor: AppColor.primaryOrangeLight,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    AppColor.primaryOrange,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _playVideo(allVideos.last),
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
                      const SizedBox(height: 18),
                      _buildSegmentedTabs(
                        videoCount: allVideos.length,
                        noteCount: allNotes.length,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedTab == 0
                                ? "Course Syllabus"
                                : "Study Notes & Resources",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColor.darkNavy,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            _selectedTab == 0
                                ? "${filteredVideos.length} of ${allVideos.length}"
                                : "${filteredNotes.length} of ${allNotes.length}",
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColor.subtitleColor,
                            ),
                          ),
                        ],
                      ),
                      if ((_selectedTab == 0 && allVideos.isNotEmpty) ||
                          (_selectedTab == 1 && allNotes.isNotEmpty)) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _searchController,
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                          decoration: InputDecoration(
                            hintText: _selectedTab == 0
                                ? "Search lessons by title or date..."
                                : "Search notes by title or topic...",
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = "");
                                    },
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
            ),
          ),

              // Active Tab Content
              if (_selectedTab == 0) ...[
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
                          final rawId = video.videoId?.toString() ?? '';
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 820),
                              child: _ModernLessonCard(
                                index: originalIndex,
                                video: video,
                                isWatched: videoController.isWatched(rawId),
                                progress: videoController.getProgress(rawId),
                                onTap: () => _playVideo(video),
                              ),
                            ),
                          );
                        },
                        childCount: filteredVideos.length,
                      ),
                    ),
                  ),
              ] else ...[
                if (controller.isNotesLoading.value && allNotes.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColor.primaryOrange,
                      ),
                    ),
                  )
                else if (allNotes.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyState(
                      icon: Icons.description_outlined,
                      title: "No notes yet",
                      subtitle:
                          "Study notes and links shared by your mentor will appear here.",
                    ),
                  )
                else if (filteredNotes.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyState(
                      icon: Icons.search_off_rounded,
                      title: "No matching notes",
                      subtitle: "Try a different keyword or topic.",
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final note = filteredNotes[index];
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 820),
                              child: _ModernNoteCard(
                                note: note,
                                onOpenFile: note.resolvedFileUrl != null
                                    ? () => _openNoteUrl(note.resolvedFileUrl)
                                    : null,
                                onOpenLink: note.resolvedLinkUrl != null
                                    ? () => _openNoteUrl(note.resolvedLinkUrl)
                                    : null,
                              ),
                            ),
                          );
                        },
                        childCount: filteredNotes.length,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSegmentedTabs({
    required int videoCount,
    required int noteCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Row(
        children: [
          _segmentButton(
            index: 0,
            icon: Icons.play_circle_outline_rounded,
            label: "Videos",
            count: videoCount,
          ),
          const SizedBox(width: 4),
          _segmentButton(
            index: 1,
            icon: Icons.description_outlined,
            label: "Notes",
            count: noteCount,
          ),
        ],
      ),
    );
  }

  Widget _segmentButton({
    required int index,
    required IconData icon,
    required String label,
    required int count,
  }) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (_selectedTab == index) return;
          _searchController.clear();
          setState(() {
            _selectedTab = index;
            _searchQuery = "";
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColor.darkNavy : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: isSelected
                    ? AppColor.primaryOrange
                    : AppColor.subtitleColor,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColor.darkNavy,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColor.primaryOrange
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : AppColor.subtitleColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
  final bool isWatched;
  final double progress;
  final VoidCallback onTap;

  const _ModernLessonCard({
    required this.index,
    required this.video,
    this.isWatched = false,
    this.progress = 0.0,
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
                      Color(0xFFFADBD4),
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
                        if (isWatched) ...[
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: AppColor.successGreen,
                          ),
                          const SizedBox(width: 3),
                          const Text(
                            "Watched",
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColor.successGreen,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (!isWatched && progress > 0.02) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 4,
                          backgroundColor: const Color(0xFFF1F5F9),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColor.primaryOrange,
                          ),
                        ),
                      ),
                    ],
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

class _ModernNoteCard extends StatelessWidget {
  final CourseNote note;
  final VoidCallback? onOpenFile;
  final VoidCallback? onOpenLink;

  const _ModernNoteCard({
    required this.note,
    this.onOpenFile,
    this.onOpenLink,
  });

  String _cleanDescription(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    return raw
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final isFile = note.isFile;
    final description = _cleanDescription(note.noteDescription);
    final accentColor = isFile ? AppColor.primaryOrange : const Color(0xFF0D9488);
    final badgeLabel = isFile ? note.fileExtension : 'LINK';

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
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColor.backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: Icon(
                    isFile
                        ? Icons.picture_as_pdf_rounded
                        : Icons.link_rounded,
                    color: accentColor,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badgeLabel,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColor.darkNavy,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (note.postedOn != null &&
                              note.postedOn!.trim().isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 12,
                                  color: AppColor.subtitleColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  note.postedOn!,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColor.subtitleColor,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        note.noteTitle?.trim().isNotEmpty == true
                            ? note.noteTitle!.trim()
                            : 'Study Note',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColor.darkNavy,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColor.subtitleColor,
                  height: 1.45,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (onOpenFile != null || onOpenLink != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (onOpenFile != null)
                    Expanded(
                      child: SizedBox(
                        height: 39,
                        child: ElevatedButton.icon(
                          onPressed: onOpenFile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.darkNavy,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.download_rounded, size: 16),
                          label: Text(
                            'Open ${note.fileExtension}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (onOpenFile != null && onOpenLink != null)
                    const SizedBox(width: 8),
                  if (onOpenLink != null)
                    Expanded(
                      child: SizedBox(
                        height: 39,
                        child: OutlinedButton.icon(
                          onPressed: onOpenLink,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColor.darkNavy,
                            side: const BorderSide(color: AppColor.borderColor),
                            backgroundColor: AppColor.backgroundColor,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.open_in_new_rounded, size: 15),
                          label: const Text(
                            'Open Link',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
