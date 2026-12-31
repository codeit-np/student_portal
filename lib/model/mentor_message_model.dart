class MentorBatchGroup {
  MentorBatchGroup({
    required this.id,
    required this.name,
    this.courseName,
    this.mentorName,
    required this.mentorStatus,
    required this.unreadCount,
  });

  final int id;
  final String name;
  final String? courseName;
  final String? mentorName;
  final String mentorStatus;
  final int unreadCount;

  factory MentorBatchGroup.fromJson(Map<String, dynamic> json) {
    return MentorBatchGroup(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? 'Batch',
      courseName: json['course_name']?.toString(),
      mentorName: json['mentor_name']?.toString(),
      mentorStatus: json['mentor_status']?.toString() ?? 'offline',
      unreadCount: int.tryParse(json['unread_count']?.toString() ?? '') ?? 0,
    );
  }
}

class MentorMessageItem {
  MentorMessageItem({
    required this.id,
    required this.senderType,
    required this.senderName,
    required this.message,
    this.attachmentUrl,
    required this.time,
  });

  final int id;
  final String senderType;
  final String senderName;
  final String message;
  final String? attachmentUrl;
  final String time;

  bool get isStudent => senderType == 'student';

  static String _formatCreatedAt(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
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
    final hStr = h12.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$m $d, $hStr:$min $period';
  }

  factory MentorMessageItem.fromJson(Map<String, dynamic> json) {
    final rawTime = json['time']?.toString();
    final rawCreatedAt = json['created_at']?.toString();
    final senderType = json['sender_type']?.toString() ?? 'student';
    return MentorMessageItem(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      senderType: senderType,
      senderName: senderType == 'student'
          ? 'You'
          : (json['sender_name']?.toString() ?? 'Mentor'),
      message: json['message']?.toString() ?? '',
      attachmentUrl: json['attachment_url']?.toString(),
      time: (rawTime != null && rawTime.isNotEmpty)
          ? rawTime
          : _formatCreatedAt(rawCreatedAt),
    );
  }
}

class MentorMessagesResponse {
  MentorMessagesResponse({
    this.selectedGroupId,
    required this.classGroups,
    required this.messages,
    required this.mentorStatus,
  });

  final int? selectedGroupId;
  final List<MentorBatchGroup> classGroups;
  final List<MentorMessageItem> messages;
  final String mentorStatus;

  factory MentorMessagesResponse.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final groupsRaw = payload['batches'] ?? payload['class_groups'];
    final messagesRaw = payload['messages'];
    final Iterable<dynamic> messageValues = messagesRaw is List
        ? messagesRaw
        : (messagesRaw is Map ? messagesRaw.values : const []);

    final groups = groupsRaw is List
        ? groupsRaw
              .whereType<Map>()
              .map(
                (e) => MentorBatchGroup.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
        : <MentorBatchGroup>[];

    final selectedId = int.tryParse(
      (payload['selected_class_group_id'] ?? payload['selected_group_id'])
              ?.toString() ??
          '',
    );

    String status = payload['mentorStatus']?.toString() ?? '';
    if (status.isEmpty && groups.isNotEmpty) {
      final matched = groups.firstWhere(
        (g) => g.id == selectedId,
        orElse: () => groups.first,
      );
      status = matched.mentorStatus;
    }
    if (status.isEmpty) status = 'offline';

    return MentorMessagesResponse(
      selectedGroupId: selectedId,
      classGroups: groups,
      messages: messageValues
          .whereType<Map>()
          .map(
            (e) => MentorMessageItem.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      mentorStatus: status,
    );
  }
}
