class StudentAttendanceResponse {
  StudentAttendanceResponse({
    required this.success,
    required this.activeSessions,
    required this.history,
  });

  final bool success;
  final List<StudentAttendance> activeSessions;
  final List<StudentAttendance> history;

  factory StudentAttendanceResponse.fromJson(Map<String, dynamic> json) {
    final activeRaw = json['active_sessions'];
    final historyRaw = json['history'];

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
