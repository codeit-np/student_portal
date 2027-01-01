import 'package:codeit/controller/attendance_controller.dart';
import 'package:codeit/model/attendance_model.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/attendance_report_pdf.dart';
import 'package:codeit/utils/helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

String _fmtDateTime(DateTime dt) {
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
  final m = months[dt.month - 1];
  final d = dt.day.toString().padLeft(2, '0');
  final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final min = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '$m $d, $h12:$min $period';
}

String _fmtTimeOnly(DateTime dt) {
  final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final min = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '$h12:$min $period';
}

class AttendanceReportView extends StatelessWidget {
  const AttendanceReportView({super.key});

  static Future<void> exportBatchPdf(
    BuildContext context,
    BuildContext btnCtx,
    AttendanceController controller,
    int classGroupId,
  ) async {
    Loader.show(context);
    try {
      final report = await controller.fetchAttendanceReport(classGroupId);
      if (report == null) {
        Loader.hide();
        CustomDialogs.quickError(message: 'Failed to load attendance report.');
        return;
      }
      final bytes = await AttendanceReportPdf.generate(report);
      var safeName = (report.batchName ?? 'batch')
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
          .replaceAll(RegExp(r'^_+|_+$'), '');
      if (safeName.isEmpty) safeName = 'batch';
      Loader.hide();
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: 'attendance_report_$safeName.pdf',
      );
    } catch (e) {
      Loader.hide();
      CustomDialogs.quickError(message: 'Failed to export PDF: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AttendanceController>()
        ? Get.find<AttendanceController>()
        : Get.put(AttendanceController());

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'My Class Attendance',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColor.darkNavy,
        elevation: 0,
      ),
      body: RefreshIndicator(
        color: AppColor.primaryOrange,
        onRefresh: controller.fetchAttendance,
        child: Obx(() {
          if (controller.isLoading.value &&
              controller.batches.isEmpty &&
              controller.history.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.primaryOrange),
            );
          }

          final totalMins = controller.totalMinutes.value;
          final totalH = totalMins ~/ 60;
          final remM = totalMins % 60;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Hero Header
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E293B),
                      AppColor.primaryOrange,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            size: 13,
                            color: Color(0xFF6EE7B7),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Live Class Tracking',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'My Class Attendance',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Track your attended sessions, internship eligibility (>=80% on internship courses), and export PDF reports.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // KPI Strip (2x2)
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: 76,
                ),
                children: [
                  _kpiCard(
                    icon: Icons.layers_rounded,
                    color: AppColor.primaryOrange,
                    label: 'Batches',
                    value: '${controller.batches.length}',
                  ),
                  _kpiCard(
                    icon: Icons.event_available_rounded,
                    color: const Color(0xFF0284C7),
                    label: 'Total Joins',
                    value: '${controller.totalSessions.value}',
                  ),
                  _kpiCard(
                    icon: Icons.schedule_rounded,
                    color: const Color(0xFFD97706),
                    label: 'Total Duration',
                    value: '${totalH}h ${remM}m',
                  ),
                  _kpiCard(
                    icon: Icons.workspace_premium_rounded,
                    color: AppColor.successGreen,
                    label: 'Intern Qualified',
                    value: '${controller.qualifiedBatches.value}',
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Reminder Banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFD97706),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Important: Remember to click End Class after your class ends or if you leave early — otherwise it may be marked absent. (Minimum 30 minutes counts as Present.)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF78350F),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Attendance by Batch
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Attendance by Batch',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColor.darkNavy,
                    ),
                  ),
                  Text(
                    '${controller.batches.length} ${controller.batches.length == 1 ? 'batch' : 'batches'}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (controller.batches.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: const Text(
                    'No batch attendance reports available yet. Join a live class from your Dashboard to start tracking.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                )
              else
                ...controller.batches.map(
                  (b) => _BatchSummaryCard(
                    batch: b,
                    onViewReport: () => Get.to(
                      () => BatchAttendanceDetailView(
                        classGroupId: b.classGroupId,
                        initialTitle: b.courseName ?? b.batchName ?? 'Report',
                      ),
                    ),
                    onExportPdf: (btnCtx) => exportBatchPdf(
                      context,
                      btnCtx,
                      controller,
                      b.classGroupId,
                    ),
                  ),
                ),

              const SizedBox(height: 18),

              // Session History
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Sessions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColor.darkNavy,
                    ),
                  ),
                  Text(
                    '${controller.history.length} records',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (controller.history.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: const Text(
                    'No session history yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                )
              else
                ...controller.history.map(
                  (att) => _SessionHistoryTile(
                    att: att,
                    onEnd: att.isActive
                        ? () => controller.endSession(att.id)
                        : null,
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _kpiCard({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColor.subtitleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColor.darkNavy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchSummaryCard extends StatelessWidget {
  const _BatchSummaryCard({
    required this.batch,
    required this.onViewReport,
    required this.onExportPdf,
  });

  final AttendanceBatchSummary batch;
  final VoidCallback onViewReport;
  final void Function(BuildContext btnCtx) onExportPdf;

  @override
  Widget build(BuildContext context) {
    final pct = batch.presentPercent.clamp(0, 100).toDouble();
    final barColor = pct >= 80
        ? AppColor.successGreen
        : pct >= 50
            ? const Color(0xFFF59E0B)
            : AppColor.errorRed;

    Widget internBadge;
    if (!batch.internshipAvailable) {
      internBadge = _badge('No Internship', Colors.grey.shade700, Colors.grey.shade100);
    } else if (batch.qualified == true) {
      internBadge = _badge('Qualified', const Color(0xFF065F46), const Color(0xFFECFDF5));
    } else {
      internBadge = _badge('< 80% Intern', const Color(0xFF991B1B), const Color(0xFFFEF2F2));
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      batch.courseName ?? 'Course',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (batch.batchName != null) batch.batchName!,
                        if (batch.mentorName != null) batch.mentorName!,
                      ].join(' · '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColor.subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              internBadge,
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Present: ${batch.presentDays} / ${batch.totalClasses} days',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColor.darkNavy,
                ),
              ),
              Text(
                '${pct.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: pct >= 80 ? AppColor.successGreen : AppColor.darkNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pct / 100.0,
              minHeight: 7,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Absent: ${batch.absentDays}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColor.errorRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (batch.shortDays > 0) ...[
                const SizedBox(width: 12),
                Text(
                  'Short (<30m): ${batch.shortDays}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFFD97706),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColor.borderColor),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: onViewReport,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColor.darkNavy,
                      side: const BorderSide(color: AppColor.borderColor),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: const Text(
                      'View Report',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Builder(
                  builder: (btnCtx) => SizedBox(
                    height: 40,
                    child: ElevatedButton.icon(
                      onPressed: () => onExportPdf(btnCtx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                      label: const Text(
                        'Export PDF',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _SessionHistoryTile extends StatelessWidget {
  const _SessionHistoryTile({required this.att, this.onEnd});

  final StudentAttendance att;
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final timeStr = att.joinedAt != null
        ? _fmtDateTime(att.joinedAt!)
        : (att.date ?? '');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: (att.isActive ? AppColor.successGreen : AppColor.primaryOrange)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              att.isActive ? Icons.sensors_rounded : Icons.check_circle_outline,
              color: att.isActive ? AppColor.successGreen : AppColor.primaryOrange,
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  att.courseName ?? att.batchName ?? 'Live Class',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$timeStr · ${att.isActive ? 'In Progress' : att.durationLabel}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColor.subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          if (onEnd != null)
            SizedBox(
              height: 34,
              child: ElevatedButton(
                onPressed: onEnd,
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
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BatchAttendanceDetailView extends StatefulWidget {
  const BatchAttendanceDetailView({
    super.key,
    required this.classGroupId,
    required this.initialTitle,
  });

  final int classGroupId;
  final String initialTitle;

  @override
  State<BatchAttendanceDetailView> createState() =>
      _BatchAttendanceDetailViewState();
}

class _BatchAttendanceDetailViewState extends State<BatchAttendanceDetailView> {
  late final AttendanceController _controller;
  AttendanceBatchSummary? _report;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<AttendanceController>()
        ? Get.find<AttendanceController>()
        : Get.put(AttendanceController());
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await _controller.fetchAttendanceReport(widget.classGroupId);
    if (mounted) {
      setState(() {
        _report = res;
        _loading = false;
      });
    }
  }

  Future<void> _exportPdf(BuildContext btnCtx) async {
    final report = _report;
    if (report == null) return;
    Loader.show(context);
    try {
      final bytes = await AttendanceReportPdf.generate(report);
      var safeName = (report.batchName ?? 'batch')
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
          .replaceAll(RegExp(r'^_+|_+$'), '');
      if (safeName.isEmpty) safeName = 'batch';
      Loader.hide();
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: 'attendance_report_$safeName.pdf',
      );
    } catch (e) {
      Loader.hide();
      CustomDialogs.quickError(message: 'Failed to export PDF: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _report;
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: Text(
          r?.courseName ?? widget.initialTitle,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColor.darkNavy,
        elevation: 0,
        actions: [
          if (r != null)
            Builder(
              builder: (btnCtx) => IconButton(
                icon: const Icon(Icons.picture_as_pdf_rounded),
                tooltip: 'Export PDF',
                onPressed: () => _exportPdf(btnCtx),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColor.primaryOrange),
            )
          : r == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Could not load attendance report.'),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _load,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Summary Header Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColor.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.courseName ?? 'Course',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColor.darkNavy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Batch: ${r.batchName ?? '-'}  ·  Mentor: ${r.mentorName ?? '-'}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColor.subtitleColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _miniStat('Total', '${r.totalClasses}d', AppColor.darkNavy),
                              _miniStat('Present', '${r.presentDays}d', AppColor.successGreen),
                              _miniStat('Short', '${r.shortDays}d', const Color(0xFFD97706)),
                              _miniStat('Absent', '${r.absentDays}d', AppColor.errorRed),
                              _miniStat(
                                'Rate',
                                '${r.presentPercent.toStringAsFixed(1)}%',
                                r.presentPercent >= 80
                                    ? AppColor.successGreen
                                    : AppColor.primaryOrange,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Day-by-Day Attendance Timeline',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (r.timeline.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColor.borderColor),
                        ),
                        child: const Text(
                          'No class sessions recorded for this batch yet.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColor.subtitleColor,
                          ),
                        ),
                      )
                    else
                      ...r.timeline.map((day) {
                        Color fg;
                        Color bg;
                        String label;
                        switch (day.status) {
                          case 'present':
                            fg = const Color(0xFF065F46);
                            bg = const Color(0xFFECFDF5);
                            label = 'Present';
                            break;
                          case 'live':
                            fg = const Color(0xFF065F46);
                            bg = const Color(0xFFECFDF5);
                            label = 'Live';
                            break;
                          case 'short':
                            fg = const Color(0xFF92400E);
                            bg = const Color(0xFFFFFBEB);
                            label = 'Short (<30m)';
                            break;
                          default:
                            fg = const Color(0xFF991B1B);
                            bg = const Color(0xFFFEF2F2);
                            label = 'Absent';
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColor.borderColor),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      day.date,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColor.darkNavy,
                                      ),
                                    ),
                                    if (day.nepaliDate != null &&
                                        day.nepaliDate!.isNotEmpty) ...[
                                      const SizedBox(height: 1),
                                      Text(
                                        day.nepaliDate!,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColor.primaryOrange,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 3),
                                    Text(
                                      day.sessions.isEmpty
                                          ? 'No join recorded'
                                          : day.sessions
                                              .map((s) {
                                                final st = s.joinedAt != null
                                                    ? _fmtTimeOnly(s.joinedAt!)
                                                    : '-';
                                                final en = s.endedAt != null
                                                    ? _fmtTimeOnly(s.endedAt!)
                                                    : 'Active';
                                                return '$st – $en (${s.durationMinutes}m)';
                                              })
                                              .join(', '),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColor.subtitleColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: fg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
    );
  }

  Widget _miniStat(String label, String val, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            val,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColor.subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}
