class UpcomingClassesModel {
  UpcomingClassesModel({
    required this.sucess,
    required this.data,
  });

  final bool? sucess;
  final List<Datum> data;

  factory UpcomingClassesModel.fromJson(Map<String, dynamic> json) {
    final rawSuccess = json["sucess"] ?? json["success"];
    final parsedSuccess = rawSuccess is bool
        ? rawSuccess
        : (rawSuccess == 1 || rawSuccess?.toString().toLowerCase() == 'true');
    final rawData = json["data"];
    return UpcomingClassesModel(
      sucess: parsedSuccess,
      data: rawData is List
          ? rawData
              .whereType<Map>()
              .map((x) => Datum.fromJson(Map<String, dynamic>.from(x)))
              .toList()
          : [],
    );
  }
}

class Datum {
  Datum({
    required this.startsIn,
    required this.courseImage,
    required this.upcomingId,
    required this.courseId,
    required this.courseName,
    required this.startDate,
    required this.courseDuration,
    required this.classTime,
    required this.availableSeats,
    required this.offerPrice,
    required this.actualPrice,
    required this.discount,
    required this.demoVideoId,
  });

  final String? startsIn;
  final String? courseImage;
  final int? upcomingId;
  final int? courseId;
  final String? courseName;
  final String? startDate;
  final String? courseDuration;
  final String? classTime;
  final String? availableSeats;
  final String? offerPrice;
  final String? actualPrice;
  final String? discount;
  final String? demoVideoId;

  factory Datum.fromJson(Map<String, dynamic> json) {
    return Datum(
      startsIn: (json["Starts in"] ?? json["starts_in"])?.toString(),
      courseImage: json["course_image"]?.toString(),
      upcomingId: int.tryParse(json["upcoming_id"]?.toString() ?? ''),
      courseId: int.tryParse(json["course_id"]?.toString() ?? ''),
      courseName: json["course_name"]?.toString(),
      startDate: json["start_date"]?.toString(),
      courseDuration: json["course_duration"]?.toString(),
      classTime: json["class_time"]?.toString(),
      availableSeats:
          (json["available_Seats"] ?? json["available_seats"])?.toString(),
      offerPrice: json["offer_price"]?.toString(),
      actualPrice: json["actual_price"]?.toString(),
      discount: json["discount"]?.toString(),
      demoVideoId: json["demo_video_id"]?.toString(),
    );
  }
}
