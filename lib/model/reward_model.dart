class RewardDashboardData {
  RewardDashboardData({
    required this.balance,
    required this.totalEarned,
    required this.totalRedeemed,
    required this.enrollmentBonus,
    required this.referralBonus,
    required this.referralCode,
    required this.referralUrl,
    required this.referralsCount,
    required this.redeemableCourses,
    required this.history,
  });

  final double balance;
  final double totalEarned;
  final double totalRedeemed;
  final double enrollmentBonus;
  final double referralBonus;
  final String referralCode;
  final String referralUrl;
  final int referralsCount;
  final List<RedeemableCourseItem> redeemableCourses;
  final List<RewardHistoryItem> history;

  factory RewardDashboardData.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final redeemableRaw = data['redeemable_courses'];
    final historyRaw = data['history'];

    return RewardDashboardData(
      balance: double.tryParse(data['balance']?.toString() ?? '') ?? 0,
      totalEarned:
          double.tryParse(data['total_earned']?.toString() ?? '') ?? 0,
      totalRedeemed:
          double.tryParse(data['total_redeemed']?.toString() ?? '') ?? 0,
      enrollmentBonus:
          double.tryParse(data['enrollment_bonus']?.toString() ?? '') ?? 0,
      referralBonus:
          double.tryParse(data['referral_bonus']?.toString() ?? '') ?? 0,
      referralCode: data['referral_code']?.toString() ?? '',
      referralUrl: data['referral_url']?.toString() ?? '',
      referralsCount:
          int.tryParse(data['referrals_count']?.toString() ?? '') ?? 0,
      redeemableCourses: redeemableRaw is List
          ? redeemableRaw
                .whereType<Map>()
                .map(
                  (e) => RedeemableCourseItem.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : [],
      history: historyRaw is List
          ? historyRaw
                .whereType<Map>()
                .map(
                  (e) =>
                      RewardHistoryItem.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : [],
    );
  }
}

class RedeemableCourseItem {
  RedeemableCourseItem({
    required this.courseId,
    required this.courseName,
    this.slug,
    this.duration,
    required this.mode,
    required this.modeLabel,
    this.classGroupId,
    required this.cost,
  });

  final int courseId;
  final String courseName;
  final String? slug;
  final String? duration;
  final String mode;
  final String modeLabel;
  final int? classGroupId;
  final int cost;

  factory RedeemableCourseItem.fromJson(Map<String, dynamic> json) {
    return RedeemableCourseItem(
      courseId: int.tryParse(json['course_id']?.toString() ?? '') ?? 0,
      courseName: json['course_name']?.toString() ?? 'Course',
      slug: json['slug']?.toString(),
      duration: json['duration']?.toString(),
      mode: json['mode']?.toString() ?? 'recorded',
      modeLabel: json['mode_label']?.toString() ?? 'Recorded',
      classGroupId: int.tryParse(json['class_group_id']?.toString() ?? ''),
      cost: int.tryParse(json['cost']?.toString() ?? '') ?? 0,
    );
  }
}

class RewardHistoryItem {
  RewardHistoryItem({
    required this.id,
    required this.type,
    required this.amount,
    this.description,
    this.courseName,
    this.dateAd,
    this.dateBs,
  });

  final int id;
  final String type;
  final double amount;
  final String? description;
  final String? courseName;
  final String? dateAd;
  final String? dateBs;

  bool get isCredit => amount >= 0;

  factory RewardHistoryItem.fromJson(Map<String, dynamic> json) {
    return RewardHistoryItem(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      type: json['type']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
      description: json['description']?.toString(),
      courseName: json['course_name']?.toString(),
      dateAd: json['date_ad']?.toString(),
      dateBs: json['date_bs']?.toString(),
    );
  }
}
