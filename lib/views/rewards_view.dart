import 'package:codeit/controller/auth_controller.dart';
import 'package:codeit/controller/reward_controller.dart';
import 'package:codeit/model/reward_model.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_strings.dart';
import 'package:codeit/utils/helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class RewardsView extends StatelessWidget {
  const RewardsView({super.key});

  Future<void> _copyText(String label, String text) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    CustomDialogs.success(
      title: 'Copied',
      message: '$label copied to clipboard.',
    );
  }

  Future<void> _confirmRedeem(
    BuildContext context,
    RewardController controller,
    RedeemableCourseItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Redeem Course?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Redeem "${item.courseName}" (${item.modeLabel}) for Rs. ${item.cost} from your reward balance?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primaryOrange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.redeemCourse(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<RewardController>()
        ? Get.find<RewardController>()
        : Get.put(RewardController());

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Rewards & Referrals',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColor.darkNavy,
        elevation: 0,
      ),
      body: RefreshIndicator(
        color: AppColor.primaryOrange,
        onRefresh: controller.fetchRewards,
        child: Obx(() {
          if (controller.isLoading.value &&
              controller.rewardData.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.primaryOrange),
            );
          }

          final data = controller.rewardData.value;
          if (data == null) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Center(
                  child: Text(
                    'Could not load rewards. Pull to retry.',
                    style: TextStyle(color: AppColor.subtitleColor),
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Code IT Branded Credit-Card-Style Reward Wallet
              Builder(
                builder: (context) {
                  final userName = Get.isRegistered<AuthController>()
                      ? (Get.find<AuthController>()
                                .profile
                                .value
                                .user
                                ?.name
                                ?.trim() ??
                            '')
                      : '';
                  final holderName = userName.isNotEmpty
                      ? userName.toUpperCase()
                      : 'CODE IT MEMBER';

                  return Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF0B1120),
                          Color(0xFF172033),
                          Color(0xFF7C2D12),
                          AppColor.primaryOrange,
                        ],
                        stops: [0.0, 0.45, 0.78, 1.0],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.primaryOrange.withValues(alpha: 0.28),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Overlapping card-network style circles
                        Positioned(
                          right: -28,
                          top: -28,
                          child: Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 28,
                          bottom: -44,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColor.primaryOrange.withValues(
                                alpha: 0.22,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Row: Code IT Logo + EMV Chip & Contactless
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Image.asset(
                                            AppStrings.logo,
                                            height: 18,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            'REWARD CARD',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.78,
                                              ),
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      // Metallic EMV-style chip
                                      Container(
                                        width: 34,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFFFDE68A),
                                              Color(0xFFF59E0B),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                        child: Center(
                                          child: Container(
                                            width: 18,
                                            height: 12,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                              border: Border.all(
                                                color: const Color(0xFF92400E)
                                                    .withValues(alpha: 0.55),
                                                width: 1,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Transform.rotate(
                                        angle: 1.5708,
                                        child: Icon(
                                          Icons.wifi_rounded,
                                          color: Colors.white.withValues(
                                            alpha: 0.75,
                                          ),
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),

                              // Balance
                              Text(
                                'AVAILABLE BALANCE',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.68),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Rs. ${data.balance.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Card-style Referral Number + Holder Name
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'CODEIT  ••••  ${data.referralCode}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.88,
                                        ),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      holderName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.78,
                                        ),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Divider(
                                height: 1,
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                              const SizedBox(height: 12),

                              // Bottom Stats
                              Row(
                                children: [
                                  _walletStat(
                                    'EARNED',
                                    'Rs. ${data.totalEarned.toStringAsFixed(0)}',
                                  ),
                                  _walletStat(
                                    'REDEEMED',
                                    'Rs. ${data.totalRedeemed.toStringAsFixed(0)}',
                                  ),
                                  _walletStat(
                                    'REFERRALS',
                                    '${data.referralsCount}',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // Referral Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColor.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Invite Friends & Earn',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Earn Rs. ${data.referralBonus.toStringAsFixed(0)} per referral and Rs. ${data.enrollmentBonus.toStringAsFixed(0)} enrollment bonus.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColor.subtitleColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColor.borderColor),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              data.referralCode,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: AppColor.darkNavy,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                _copyText('Referral code', data.referralCode),
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Copy Code'),
                          ),
                        ],
                      ),
                    ),
                    if (data.referralUrl.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _copyText('Referral link', data.referralUrl),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColor.primaryOrange,
                            side: BorderSide(
                              color: AppColor.primaryOrange.withValues(
                                alpha: 0.4,
                              ),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.link_rounded, size: 17),
                          label: const Text(
                            'Copy Referral Link',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Redeemable Courses
              const Text(
                'Redeem Courses',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColor.darkNavy,
                ),
              ),
              const SizedBox(height: 10),
              if (data.redeemableCourses.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: const Text(
                    'No courses available to redeem with your current balance yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                )
              else
                ...data.redeemableCourses.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColor.borderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.courseName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.darkNavy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.modeLabel}${item.duration != null ? ' · ${item.duration}' : ''} · Rs. ${item.cost}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColor.subtitleColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: controller.isRedeeming.value
                              ? null
                              : () => _confirmRedeem(context, controller, item),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primaryOrange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Redeem',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // History
              const SizedBox(height: 18),
              const Text(
                'Reward History',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColor.darkNavy,
                ),
              ),
              const SizedBox(height: 10),
              if (data.history.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: const Text(
                    'No reward transactions yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                )
              else
                ...data.history.map((tx) {
                  final credit = tx.isCredit;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColor.borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: credit
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            credit
                                ? Icons.arrow_downward_rounded
                                : Icons.arrow_upward_rounded,
                            size: 18,
                            color: credit
                                ? AppColor.successGreen
                                : AppColor.errorRed,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.description ?? tx.courseName ?? tx.type,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.darkNavy,
                                ),
                              ),
                              if (tx.dateAd != null)
                                Text(
                                  tx.dateAd!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColor.subtitleColor,
                                  ),
                                ),
                              if (tx.dateBs != null && tx.dateBs!.isNotEmpty)
                                Text(
                                  tx.dateBs!,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColor.primaryOrange,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '${credit ? '+' : '-'}Rs. ${tx.amount.abs().toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: credit
                                ? AppColor.successGreen
                                : AppColor.errorRed,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          );
        }),
      ),
    );
  }

  Widget _walletStat(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
