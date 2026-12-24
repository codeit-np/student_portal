class StudentAttendanceResponse {
  StudentAttendanceResponse({
    required this.success,
    required this.activeSessions,
    required this.history,
    this.batches = const [],
    this.totalMinutes = 0,
    this.totalSessions = 0,
    this.qualifiedBatches = 0,
  });

  final bool success;
  final List<StudentAttendance> activeSessions;
  final List<StudentAttendance> history;
  final List<AttendanceBatchSummary> batches;
  final int totalMinutes;
  final int totalSessions;
  final int qualifiedBatches;

  factory StudentAttendanceResponse.fromJson(Map<String, dynamic> json) {
    final activeRaw = json['active_sessions'];
    final historyRaw = json['history'];
    final batchesRaw = json['batches'];

    return StudentAttendanceResponse(
      success: json['success'] == true,
      activeSessions: activeRaw is List
          ? activeRaw
                .whereType<Map>()
                .map((e) => StudentAttendance.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : [],
      history: historyRaw is List
          ? historyRaw
                .whereType<Map>()
                .map((e) => StudentAttendance.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : [],
      batches: batchesRaw is List
          ? batchesRaw
                .whereType<Map>()
                .map(
                  (e) => AttendanceBatchSummary.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : [],
      totalMinutes: int.tryParse(json['total_minutes']?.toString() ?? '') ?? 0,
      totalSessions: int.tryParse(json['total_sessions']?.toString() ?? '') ?? 0,
      qualifiedBatches:
          int.tryParse(json['qualified_batches']?.toString() ?? '') ?? 0,
    );
  }
}

class AttendanceBatchSummary {
  AttendanceBatchSummary({
    required this.classGroupId,
    this.batchName,
    this.courseName,
    this.mentorName,
    this.studentName,
    this.studentEmail,
    required this.internshipAvailable,
    this.qualified,
    required this.totalClasses,
    required this.presentDays,
    required this.shortDays,
    required this.absentDays,
    required this.presentPercent,
    required this.absentPercent,
    required this.totalMinutes,
    this.issuedNepaliDate,
    this.timeline = const [],
  });

  final int classGroupId;
  final String? batchName;
  final String? courseName;
  final String? mentorName;
  final String? studentName;
  final String? studentEmail;
  final bool internshipAvailable;
  final bool? qualified;
  final int totalClasses;
  final int presentDays;
  final int shortDays;
  final int absentDays;
  final double presentPercent;
  final double absentPercent;
  final int totalMinutes;
  final String? issuedNepaliDate;
  final List<AttendanceTimelineDay> timeline;

  factory AttendanceBatchSummary.fromJson(Map<String, dynamic> json) {
    final timelineRaw = json['timeline'];
    return AttendanceBatchSummary(
      classGroupId:
          int.tryParse(json['class_group_id']?.toString() ?? '') ?? 0,
      batchName: json['batch_name']?.toString(),
      courseName: json['course_name']?.toString(),
      mentorName: json['mentor_name']?.toString(),
      studentName: json['student_name']?.toString(),
      studentEmail: json['student_email']?.toString(),
      internshipAvailable: json['internship_available'] == true,
      qualified: json['qualified'] is bool ? json['qualified'] as bool : null,
      totalClasses: int.tryParse(json['total_classes']?.toString() ?? '') ?? 0,
      presentDays: int.tryParse(json['present_days']?.toString() ?? '') ?? 0,
      shortDays: int.tryParse(json['short_days']?.toString() ?? '') ?? 0,
      absentDays: int.tryParse(json['absent_days']?.toString() ?? '') ?? 0,
      presentPercent:
          double.tryParse(json['present_percent']?.toString() ?? '') ?? 0.0,
      absentPercent:
          double.tryParse(json['absent_percent']?.toString() ?? '') ?? 0.0,
      totalMinutes: int.tryParse(json['total_minutes']?.toString() ?? '') ?? 0,
      issuedNepaliDate: json['issued_nepali_date']?.toString(),
      timeline: timelineRaw is List
          ? timelineRaw
                .whereType<Map>()
                .map(
                  (e) => AttendanceTimelineDay.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : [],
    );
  }
}

class AttendanceTimelineDay {
  AttendanceTimelineDay({
    required this.date,
    this.nepaliDate,
    required this.status,
    required this.present,
    required this.durationMinutes,
    required this.autoEnded,
    required this.suspected,
    this.suspectedReason,
    this.sessions = const [],
  });

  final String date;
  final String? nepaliDate;
  final String status;
  final bool present;
  final int durationMinutes;
  final bool autoEnded;
  final bool suspected;
  final String? suspectedReason;
  final List<AttendanceReportSession> sessions;

  factory AttendanceTimelineDay.fromJson(Map<String, dynamic> json) {
    final sessionsRaw = json['sessions'];
    return AttendanceTimelineDay(
      date: json['date']?.toString() ?? '',
      nepaliDate: json['nepali_date']?.toString(),
      status: json['status']?.toString() ?? 'absent',
      present: json['present'] == true,
      durationMinutes:
          int.tryParse(json['duration_minutes']?.toString() ?? '') ?? 0,
      autoEnded: json['auto_ended'] == true,
      suspected: json['suspected'] == true,
      suspectedReason: json['suspected_reason']?.toString(),
      sessions: sessionsRaw is List
          ? sessionsRaw
                .whereType<Map>()
                .map(
                  (e) => AttendanceReportSession.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : [],
    );
  }
}

class AttendanceReportSession {
  AttendanceReportSession({
    this.joinedAt,
    this.endedAt,
    required this.durationMinutes,
    required this.autoEnded,
    required this.suspected,
    this.suspectedReason,
  });

  final DateTime? joinedAt;
  final DateTime? endedAt;
  final int durationMinutes;
  final bool autoEnded;
  final bool suspected;
  final String? suspectedReason;

  factory AttendanceReportSession.fromJson(Map<String, dynamic> json) {
    return AttendanceReportSession(
      joinedAt: json['joined_at'] != null
          ? DateTime.tryParse(json['joined_at'].toString())?.toLocal()
          : null,
      endedAt: json['ended_at'] != null
          ? DateTime.tryParse(json['ended_at'].toString())?.toLocal()
          : null,
      durationMinutes:
          int.tryParse(json['duration_minutes']?.toString() ?? '') ?? 0,
      autoEnded: json['auto_ended'] == true,
      suspected: json['suspected'] == true,
      suspectedReason: json['suspected_reason']?.toString(),
    );
  }
}

class StudentAttendance {
  StudentAttendance({
    required this.id,
    this.admissionId,
    this.classGroupId,
    this.courseName,
    this.batchName,
    this.date,
    this.joinedAt,
    this.endedAt,
    this.autoEndAt,
    required this.durationMinutes,
    required this.durationLabel,
    required this.autoEnded,
    required this.suspected,
    this.suspectedReason,
  });

  final int id;
  final int? admissionId;
  final int? classGroupId;
  final String? courseName;
  final String? batchName;
  final String? date;
  final DateTime? joinedAt;
  final DateTime? endedAt;
  final DateTime? autoEndAt;
  final int durationMinutes;
  final String durationLabel;
  final bool autoEnded;
  final bool suspected;
  final String? suspectedReason;

  bool get isActive => endedAt == null;

  factory StudentAttendance.fromJson(Map<String, dynamic> json) {
    return StudentAttendance(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      admissionId: int.tryParse(json['admission_id']?.toString() ?? ''),
      classGroupId: int.tryParse(json['class_group_id']?.toString() ?? ''),
      courseName: json['course_name']?.toString(),
      batchName: json['batch_name']?.toString(),
      date: json['date']?.toString(),
      joinedAt: json['joined_at'] != null
          ? DateTime.tryParse(json['joined_at'].toString())?.toLocal()
          : null,
      endedAt: json['ended_at'] != null
          ? DateTime.tryParse(json['ended_at'].toString())?.toLocal()
          : null,
      autoEndAt: json['auto_end_at'] != null
          ? DateTime.tryParse(json['auto_end_at'].toString())?.toLocal()
          : null,
      durationMinutes:
          int.tryParse(json['duration_minutes']?.toString() ?? '') ?? 0,
      durationLabel: json['duration_label']?.toString() ?? '0m',
      autoEnded: json['auto_ended'] == true,
      suspected: json['suspected'] == true,
      suspectedReason: json['suspected_reason']?.toString(),
    );
  }
}
