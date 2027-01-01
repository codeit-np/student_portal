import 'dart:typed_data';

import 'package:codeit/controller/intern_room_controller.dart';
import 'package:codeit/model/intern_room_model.dart';
import 'package:codeit/services/intern_room_service.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

class InternRoomView extends StatefulWidget {
  const InternRoomView({super.key});

  @override
  State<InternRoomView> createState() => _InternRoomViewState();
}

class _InternRoomViewState extends State<InternRoomView> {
  late final InternRoomController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<InternRoomController>()
        ? Get.find<InternRoomController>()
        : Get.put(InternRoomController());
  }

  Future<void> _openUrl(String? rawUrl) async {
    if (rawUrl == null || rawUrl.trim().isEmpty) return;
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openPdfBytes(
    Future<Uint8List> Function() fetcher,
    String filename, {
    PdfPageFormat format = PdfPageFormat.a4,
  }) async {
    Loader.show(context);
    try {
      final bytes = await fetcher();
      Loader.hide();
      if (bytes.isEmpty) {
        CustomDialogs.quickError(message: 'Empty PDF received from server.');
        return;
      }
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: filename,
        format: format,
      );
    } catch (e) {
      Loader.hide();
      CustomDialogs.quickError(message: 'Failed to export PDF: $e');
    }
  }

  Future<void> _showClockOutDialog(InternBatch batch) async {
    final noteCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Clock Out — ${batch.name}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: noteCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Optional: What did you work on today?',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.errorRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clock Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _controller.clockOut(batch.id, note: noteCtrl.text);
    }
    noteCtrl.dispose();
  }

  Future<void> _showRequestCertificateDialog(InternBatch batch) async {
    final docTypes = _controller.documentTypes;
    String selectedType = docTypes.keys.isNotEmpty
        ? docTypes.keys.first
        : 'completion_certificate';
    final noteCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            18,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Request Internship Document',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColor.darkNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                batch.name,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColor.subtitleColor,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Document Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: docTypes.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(
                          e.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setModalState(() => selectedType = val);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Any note for admin/mentor...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    await _controller.requestCertificate(
                      internGroupId: batch.id,
                      documentType: selectedType,
                      studentNote: noteCtrl.text,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Submit Request',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Intern Room',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColor.darkNavy,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Export All Logs PDF',
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () => _openPdfBytes(
              () => InternRoomService.downloadExportPdf(
                internGroupId: _controller.selectedBatchFilterId.value,
              ),
              'intern_attendance.pdf',
              format: PdfPageFormat.a4.landscape,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColor.primaryOrange,
        onRefresh: () => _controller.fetchInternRoom(),
        child: Obx(() {
          if (_controller.isLoading.value && _controller.batches.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.primaryOrange),
            );
          }

          final totalMins = _controller.totalMinutes.value;
          final hrs = totalMins ~/ 60;
          final mins = totalMins % 60;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Hero Banner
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
                      ),
                      child: const Text(
                        'Internship Workspace',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Intern Room',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Clock in/out for your internship shifts, join meetings, track hours, and request certificates.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.84),
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // KPI Strip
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
                    icon: Icons.workspaces_rounded,
                    color: AppColor.primaryOrange,
                    label: 'Intern Batches',
                    value: '${_controller.joinedBatches.value}',
                  ),
                  _kpiCard(
                    icon: Icons.timer_rounded,
                    color: AppColor.successGreen,
                    label: 'Active Clock-In',
                    value: '${_controller.activeClockIn.value}',
                  ),
                  _kpiCard(
                    icon: Icons.calendar_today_rounded,
                    color: const Color(0xFF0284C7),
                    label: 'Days Attended',
                    value: '${_controller.daysAttended.value}',
                  ),
                  _kpiCard(
                    icon: Icons.schedule_rounded,
                    color: const Color(0xFFD97706),
                    label: 'Total Hours',
                    value: '${hrs}h ${mins}m',
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Intern Batches
              const Text(
                'My Intern Batches',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColor.darkNavy,
                ),
              ),
              const SizedBox(height: 10),

              if (_controller.batches.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: const Text(
                    'You are not assigned to any active intern batch yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                )
              else
                ..._controller.batches.map(
                  (batch) => _InternBatchCard(
                    batch: batch,
                    isActionLoading: _controller.isActionLoading.value,
                    onClockIn: () => _controller.clockIn(batch.id),
                    onClockOut: () => _showClockOutDialog(batch),
                    onOpenMeet: () => _openUrl(batch.meetLink),
                    onOpenGroup: () => _openUrl(batch.whatsappLink),
                    onExportPdf: () => _openPdfBytes(
                      () => InternRoomService.downloadExportPdf(
                        internGroupId: batch.id,
                      ),
                      'intern_attendance_${batch.id}.pdf',
                      format: PdfPageFormat.a4.landscape,
                    ),
                    onRequestCert: () => _showRequestCertificateDialog(batch),
                  ),
                ),

              // Certificate Requests
              if (_controller.certificateRequests.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text(
                  'Certificate Requests',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColor.darkNavy,
                  ),
                ),
                const SizedBox(height: 10),
                ..._controller.certificateRequests.map(
                  (req) => _CertificateRequestCard(
                    req: req,
                    onDownload: (docType) => _openPdfBytes(
                      () => InternRoomService.downloadCertificatePdf(
                        requestId: req.id,
                        docType: docType,
                      ),
                      '${docType}_${req.id}.pdf',
                      format: docType == 'completion_certificate'
                          ? PdfPageFormat.a4.landscape
                          : PdfPageFormat.a4,
                    ),
                  ),
                ),
              ],

              // Attendance History
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Shift History',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColor.darkNavy,
                    ),
                  ),
                  Text(
                    '${_controller.history.length} logs',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_controller.history.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: const Text(
                    'No shift attendance logs yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                )
              else
                ..._controller.history.map((log) => _InternLogTile(log: log)),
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

class _InternBatchCard extends StatelessWidget {
  const _InternBatchCard({
    required this.batch,
    required this.isActionLoading,
    required this.onClockIn,
    required this.onClockOut,
    required this.onOpenMeet,
    required this.onOpenGroup,
    required this.onExportPdf,
    required this.onRequestCert,
  });

  final InternBatch batch;
  final bool isActionLoading;
  final VoidCallback onClockIn;
  final VoidCallback onClockOut;
  final VoidCallback onOpenMeet;
  final VoidCallback onOpenGroup;
  final VoidCallback onExportPdf;
  final VoidCallback onRequestCert;

  @override
  Widget build(BuildContext context) {
    final totalH = batch.totalMinutes ~/ 60;
    final totalM = batch.totalMinutes % 60;
    final hasMeet = batch.meetLink?.trim().isNotEmpty ?? false;
    final hasGroup = batch.whatsappLink?.trim().isNotEmpty ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: batch.isClockedIn
              ? AppColor.successGreen.withValues(alpha: 0.45)
              : AppColor.borderColor,
        ),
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
                      batch.name,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                      ),
                    ),
                    if (batch.roleTitle != null || batch.department != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          [
                            if (batch.roleTitle != null) batch.roleTitle!,
                            if (batch.department != null) batch.department!,
                          ].join(' · '),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColor.subtitleColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: batch.isClockedIn
                      ? const Color(0xFFECFDF5)
                      : batch.isCompleted
                      ? const Color(0xFFEEF2FF)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  batch.isClockedIn
                      ? 'Clocked In'
                      : batch.isCompleted
                      ? 'Completed'
                      : 'Not Clocked In',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: batch.isClockedIn
                        ? const Color(0xFF065F46)
                        : batch.isCompleted
                        ? const Color(0xFF3730A3)
                        : AppColor.subtitleColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              if (batch.shiftTime != null)
                Text(
                  'Shift: ${batch.shiftTime}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColor.subtitleColor,
                  ),
                ),
              if (batch.mentorName != null)
                Text(
                  'Mentor: ${batch.mentorName}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColor.subtitleColor,
                  ),
                ),
              Text(
                'Total: ${batch.totalDays}d (${totalH}h ${totalM}m)',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColor.darkNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: isActionLoading
                        ? null
                        : (batch.isClockedIn
                              ? onClockOut
                              : (batch.isCompleted ? null : onClockIn)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: batch.isClockedIn
                          ? AppColor.errorRed
                          : AppColor.primaryOrange,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFE2E8F0),
                      disabledForegroundColor: AppColor.subtitleColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(
                      batch.isClockedIn
                          ? Icons.stop_circle_rounded
                          : batch.isCompleted
                          ? Icons.check_circle_outline_rounded
                          : Icons.play_circle_fill_rounded,
                      size: 17,
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        batch.isClockedIn
                            ? 'Clock Out'
                            : batch.isCompleted
                            ? 'Batch Completed'
                            : 'Clock In',
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (hasMeet) ...[
                const SizedBox(width: 8),
                SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: onOpenMeet,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColor.darkNavy,
                      side: const BorderSide(color: AppColor.borderColor),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.videocam_rounded, size: 17),
                    label: const Text('Meet'),
                  ),
                ),
              ],
              if (hasGroup) ...[
                const SizedBox(width: 8),
                SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: onOpenGroup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D9488),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.chat_rounded, size: 16),
                    label: const Text('Group'),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: OutlinedButton.icon(
                    onPressed: onExportPdf,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColor.darkNavy,
                      side: const BorderSide(color: AppColor.borderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 15),
                    label: const Text(
                      'Export PDF',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: OutlinedButton.icon(
                    onPressed: onRequestCert,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColor.primaryOrange,
                      side: BorderSide(
                        color: AppColor.primaryOrange.withValues(alpha: 0.4),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.workspace_premium_rounded, size: 15),
                    label: const Text(
                      'Request Cert',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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
}

class _CertificateRequestCard extends StatelessWidget {
  const _CertificateRequestCard({required this.req, required this.onDownload});

  final InternCertificateReq req;
  final void Function(String docType) onDownload;

  @override
  Widget build(BuildContext context) {
    final isApproved = req.status == 'approved';
    final isRejected = req.status == 'rejected';
    final fg = isApproved
        ? const Color(0xFF065F46)
        : isRejected
        ? const Color(0xFF991B1B)
        : const Color(0xFF92400E);
    final bg = isApproved
        ? const Color(0xFFECFDF5)
        : isRejected
        ? const Color(0xFFFEF2F2)
        : const Color(0xFFFFFBEB);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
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
                  req.documentTypeLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkNavy,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  req.statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          if (req.batchName != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                req.batchName!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColor.subtitleColor,
                ),
              ),
            ),
          if (req.adminRemark != null && req.adminRemark!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Remark: ${req.adminRemark}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColor.subtitleColor,
                ),
              ),
            ),
          if (req.downloads.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: req.downloads.keys.map((docType) {
                final label = docType
                    .split('_')
                    .map(
                      (w) => w.isEmpty
                          ? ''
                          : '${w[0].toUpperCase()}${w.substring(1)}',
                    )
                    .join(' ');
                return OutlinedButton.icon(
                  onPressed: () => onDownload(docType),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColor.primaryOrange,
                    side: BorderSide(
                      color: AppColor.primaryOrange.withValues(alpha: 0.4),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 15),
                  label: Text(label, style: const TextStyle(fontSize: 11.5)),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _InternLogTile extends StatelessWidget {
  const _InternLogTile({required this.log});

  final InternLogItem log;

  @override
  Widget build(BuildContext context) {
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
                  '${log.date ?? '-'}  (${log.batchName ?? 'Intern'})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkNavy,
                  ),
                ),
                if (log.nepaliDate != null && log.nepaliDate!.isNotEmpty)
                  Text(
                    log.nepaliDate!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColor.primaryOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  '${log.clockedInAt ?? '-'} – ${log.clockedOutAt ?? 'Running'}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColor.subtitleColor,
                  ),
                ),
                if (log.note != null && log.note!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      log.note!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColor.darkNavy,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: AppColor.primaryOrangeLight,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              log.durationFormatted,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColor.primaryOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
