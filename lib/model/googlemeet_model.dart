class GooglemeetModel {
    GooglemeetModel({
        required this.success,
        required this.data,
    });

    final bool? success;
    final List<Datum> data;

    factory GooglemeetModel.fromJson(Map<String, dynamic> json){ 
        return GooglemeetModel(
            success: json["success"],
            data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        );
    }

}

class Datum {
    Datum({
        required this.id,
        required this.courseName,
        required this.mentorName,
        required this.classTime,
        required this.meetLink,
        this.admissionId,
        this.startDate,
        this.hasStarted,
        this.canJoin,
        this.joinOpensAt,
        this.joinMessage,
        this.isJoined = false,
        this.activeAttendanceId,
        this.whatsappLink,
        this.videosCount,
    });

    final int? id;
    final int? admissionId;
    final String? courseName;
    final String? mentorName;
    final String? classTime;
    final String? meetLink;
    final String? startDate;
    final bool? hasStarted;
    final bool? canJoin;
    final DateTime? joinOpensAt;
    final String? joinMessage;
    final bool isJoined;
    final int? activeAttendanceId;
    final String? whatsappLink;
    final int? videosCount;

    factory Datum.fromJson(Map<String, dynamic> json){ 
        final activeAtt = json["active_attendance"];
        return Datum(
            id: int.tryParse(json["id"]?.toString() ?? ''),
            admissionId: int.tryParse(json["admission_id"]?.toString() ?? ''),
            courseName: json["course_name"],
            mentorName: json["mentor_name"],
            classTime: json["class_time"],
            meetLink: json["meet_link"],
            startDate: json["start_date"]?.toString(),
            hasStarted: json["has_started"] is bool
                ? json["has_started"] as bool
                : null,
            canJoin: json["can_join"] is bool
                ? json["can_join"] as bool
                : null,
            joinOpensAt: json["join_opens_at"] != null
                ? DateTime.tryParse(json["join_opens_at"].toString())?.toLocal()
                : null,
            joinMessage: json["join_message"]?.toString(),
            isJoined: json["is_joined"] == true,
            activeAttendanceId: activeAtt is Map
                ? int.tryParse(activeAtt["id"]?.toString() ?? '')
                : null,
            whatsappLink: (json["whatsapp_link"] ??
                    json["whatsapp_group"] ??
                    json["group_link"])
                ?.toString(),
            videosCount: int.tryParse(
              (json["videos_count"] ?? json["lessons"])?.toString() ?? '',
            ),
        );
    }

}
