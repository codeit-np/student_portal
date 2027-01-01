class InternRoomResponse {
  InternRoomResponse({
    required this.joinedBatches,
    required this.activeClockIn,
    required this.daysAttended,
    required this.totalMinutes,
    required this.batches,
    required this.history,
    required this.certificateRequests,
    required this.documentTypes,
  });

  final int joinedBatches;
  final int activeClockIn;
  final int daysAttended;
  final int totalMinutes;
  final List<InternBatch> batches;
  final List<InternLogItem> history;
  final List<InternCertificateReq> certificateRequests;
  final Map<String, String> documentTypes;

  factory InternRoomResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final stats = data['stats'] is Map
        ? Map<String, dynamic>.from(data['stats'] as Map)
        : <String, dynamic>{};

    final batchesRaw = data['batches'];
    final historyRaw = data['history'];
    final reqsRaw = data['certificate_requests'];
    final docTypesRaw = data['document_types'];

    return InternRoomResponse(
      joinedBatches:
          int.tryParse(stats['joined_batches']?.toString() ?? '') ?? 0,
      activeClockIn:
          int.tryParse(stats['active_clock_in']?.toString() ?? '') ?? 0,
      daysAttended:
          int.tryParse(stats['days_attended']?.toString() ?? '') ?? 0,
      totalMinutes:
          int.tryParse(stats['total_minutes']?.toString() ?? '') ?? 0,
      batches: batchesRaw is List
          ? batchesRaw
                .whereType<Map>()
                .map((e) => InternBatch.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : [],
      history: historyRaw is List
          ? historyRaw
                .whereType<Map>()
                .map(
                  (e) => InternLogItem.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : [],
      certificateRequests: reqsRaw is List
          ? reqsRaw
                .whereType<Map>()
                .map(
                  (e) => InternCertificateReq.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : [],
      documentTypes: docTypesRaw is Map
          ? docTypesRaw.map(
              (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
            )
          : {
              'completion_certificate': 'Completion Certificate',
              'experience_letter': 'Experience Letter',
              'recommendation_letter': 'Recommendation Letter',
              'all_documents': 'All Documents',
            },
    );
  }
}

class InternActiveSession {
  InternActiveSession({
    required this.id,
    this.clockedInAt,
    this.shiftStatus,
    this.shiftStatusLabel,
  });

  final int id;
  final DateTime? clockedInAt;
  final String? shiftStatus;
  final String? shiftStatusLabel;

  factory InternActiveSession.fromJson(Map<String, dynamic> json) {
    return InternActiveSession(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      clockedInAt: json['clocked_in_at'] != null
          ? DateTime.tryParse(json['clocked_in_at'].toString())?.toLocal()
          : null,
      shiftStatus: json['shift_status']?.toString(),
      shiftStatusLabel: json['shift_status_label']?.toString(),
    );
  }
}

class InternBatch {
  InternBatch({
    required this.id,
    required this.name,
    this.roleTitle,
    this.department,
    this.workMode,
    this.shiftTime,
    required this.enforceShiftWindow,
    this.mentorName,
    this.startDate,
    this.endDate,
    this.meetLink,
    this.whatsappLink,
    this.description,
    this.isCompleted = false,
    required this.isClockedIn,
    this.activeSession,
    required this.todayMinutes,
    required this.totalSessions,
    required this.totalDays,
    required this.totalMinutes,
  });

  final int id;
  final String name;
  final String? roleTitle;
  final String? department;
  final String? workMode;
  final String? shiftTime;
  final bool enforceShiftWindow;
  final String? mentorName;
  final String? startDate;
  final String? endDate;
  final String? meetLink;
  final String? whatsappLink;
  final String? description;
  final bool isCompleted;
  final bool isClockedIn;
  final InternActiveSession? activeSession;
  final int todayMinutes;
  final int totalSessions;
  final int totalDays;
  final int totalMinutes;

  factory InternBatch.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map
        ? Map<String, dynamic>.from(json['stats'] as Map)
        : <String, dynamic>{};
    return InternBatch(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? 'Intern Batch',
      roleTitle: json['role_title']?.toString(),
      department: json['department']?.toString(),
      workMode: json['work_mode']?.toString(),
      shiftTime: json['shift_time']?.toString(),
      enforceShiftWindow: json['enforce_shift_window'] == true,
      mentorName: json['mentor_name']?.toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      meetLink: json['meet_link']?.toString(),
      whatsappLink: json['whatsapp_link']?.toString(),
      description: json['description']?.toString(),
      isCompleted: json['is_completed'] == true,
      isClockedIn: json['is_clocked_in'] == true,
      activeSession: json['active_session'] is Map
          ? InternActiveSession.fromJson(
              Map<String, dynamic>.from(json['active_session'] as Map),
            )
          : null,
      todayMinutes: int.tryParse(json['today_minutes']?.toString() ?? '') ?? 0,
      totalSessions: int.tryParse(stats['sessions']?.toString() ?? '') ?? 0,
      totalDays: int.tryParse(stats['days']?.toString() ?? '') ?? 0,
      totalMinutes: int.tryParse(stats['minutes']?.toString() ?? '') ?? 0,
    );
  }
}

class InternLogItem {
  InternLogItem({
    required this.id,
    required this.internGroupId,
    this.batchName,
    this.date,
    this.nepaliDate,
    this.clockedInAt,
    this.clockedOutAt,
    required this.durationMinutes,
    required this.durationFormatted,
    this.shiftStatus,
    this.shiftStatusLabel,
    this.note,
  });

  final int id;
  final int internGroupId;
  final String? batchName;
  final String? date;
  final String? nepaliDate;
  final String? clockedInAt;
  final String? clockedOutAt;
  final int durationMinutes;
  final String durationFormatted;
  final String? shiftStatus;
  final String? shiftStatusLabel;
  final String? note;

  factory InternLogItem.fromJson(Map<String, dynamic> json) {
    return InternLogItem(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      internGroupId:
          int.tryParse(json['intern_group_id']?.toString() ?? '') ?? 0,
      batchName: json['batch_name']?.toString(),
      date: json['date']?.toString(),
      nepaliDate: json['nepali_date']?.toString(),
      clockedInAt: json['clocked_in_at']?.toString(),
      clockedOutAt: json['clocked_out_at']?.toString(),
      durationMinutes:
          int.tryParse(json['duration_minutes']?.toString() ?? '') ?? 0,
      durationFormatted: json['duration_formatted']?.toString() ?? '0m',
      shiftStatus: json['shift_status']?.toString(),
      shiftStatusLabel: json['shift_status_label']?.toString(),
      note: json['note']?.toString(),
    );
  }
}

class InternCertificateReq {
  InternCertificateReq({
    required this.id,
    required this.internGroupId,
    this.batchName,
    required this.documentType,
    required this.documentTypeLabel,
    required this.status,
    required this.statusLabel,
    this.studentNote,
    this.adminRemark,
    this.requestedAt,
    required this.downloads,
  });

  final int id;
  final int internGroupId;
  final String? batchName;
  final String documentType;
  final String documentTypeLabel;
  final String status;
  final String statusLabel;
  final String? studentNote;
  final String? adminRemark;
  final DateTime? requestedAt;
  final Map<String, String> downloads;

  factory InternCertificateReq.fromJson(Map<String, dynamic> json) {
    final dlRaw = json['downloads'];
    return InternCertificateReq(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      internGroupId:
          int.tryParse(json['intern_group_id']?.toString() ?? '') ?? 0,
      batchName: json['batch_name']?.toString(),
      documentType: json['document_type']?.toString() ?? '',
      documentTypeLabel: json['document_type_label']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      statusLabel: json['status_label']?.toString() ?? 'Pending',
      studentNote: json['student_note']?.toString(),
      adminRemark: json['admin_remark']?.toString(),
      requestedAt: json['requested_at'] != null
          ? DateTime.tryParse(json['requested_at'].toString())?.toLocal()
          : null,
      downloads: dlRaw is Map
          ? dlRaw.map((k, v) => MapEntry(k.toString(), v?.toString() ?? ''))
          : {},
    );
  }
}
