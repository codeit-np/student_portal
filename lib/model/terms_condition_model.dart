class TermsConditionModel {
  TermsConditionModel({
    required this.sucess,
    required this.data,
  });

  final bool? sucess;
  final String? data;

  factory TermsConditionModel.fromJson(Map<String, dynamic> json) {
    final rawData = json["data"];
    String? parsedData;
    if (rawData is String) {
      parsedData = rawData;
    } else if (rawData is Map) {
      parsedData = (rawData["content"] ??
              rawData["description"] ??
              rawData["terms"] ??
              rawData["body"])
          ?.toString();
    } else if (rawData != null) {
      parsedData = rawData.toString();
    }

    return TermsConditionModel(
      sucess: (json["sucess"] ?? json["success"]) as bool?,
      data: parsedData,
    );
  }
}
