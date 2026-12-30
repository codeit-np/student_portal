class StudentNotice {
  StudentNotice({
    required this.id,
    this.classGroupId,
    this.batchName,
    this.courseName,
    required this.type,
    required this.title,
    required this.message,
    this.noticeDate,
    this.nepaliDate,
    this.expiresAt,
    this.createdAt,
  });

  final int id;
  final int? classGroupId;
  final String? batchName;
  final String? courseName;
  final String type;
  final String title;
  final String message;
  final DateTime? noticeDate;
  final String? nepaliDate;
  final DateTime? expiresAt;
  final DateTime? createdAt;

  bool get isCancel => type == 'class_off' || type == 'holiday';

  factory StudentNotice.fromJson(Map<String, dynamic> json) {
    return StudentNotice(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      classGroupId: int.tryParse(json['class_group_id']?.toString() ?? ''),
      batchName: json['batch_name']?.toString(),
      courseName: json['course_name']?.toString(),
      type: json['type']?.toString() ?? 'general',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      noticeDate: json['notice_date'] != null
          ? DateTime.tryParse(json['notice_date'].toString())
          : null,
      nepaliDate: json['nepali_date']?.toString(),
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'].toString())?.toLocal()
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())?.toLocal()
          : null,
    );
  }
}
