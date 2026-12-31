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

  factory MentorMessageItem.fromJson(Map<String, dynamic> json) {
    return MentorMessageItem(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      senderType: json['sender_type']?.toString() ?? 'student',
      senderName: json['sender_name']?.toString() ?? 'Mentor',
      message: json['message']?.toString() ?? '',
      attachmentUrl: json['attachment_url']?.toString(),
      time: json['time']?.toString() ?? '',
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
    final groupsRaw = json['class_groups'];
    final messagesRaw = json['messages'];
    return MentorMessagesResponse(
      selectedGroupId: int.tryParse(
        json['selected_group_id']?.toString() ?? '',
      ),
      classGroups: groupsRaw is List
          ? groupsRaw
                .whereType<Map>()
                .map(
                  (e) =>
                      MentorBatchGroup.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : [],
      messages: messagesRaw is List
          ? messagesRaw
                .whereType<Map>()
                .map(
                  (e) =>
                      MentorMessageItem.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : [],
      mentorStatus: json['mentorStatus']?.toString() ?? 'offline',
    );
  }
}
