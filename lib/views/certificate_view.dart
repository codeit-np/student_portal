import 'package:codeit/controller/certificate_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class CertificateView extends GetView<CertificateController> {
  const CertificateView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text("My Certificates"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: () => controller.getCertificated(),
              icon: const Icon(Icons.refresh_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColor.backgroundColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColor.primaryOrange),
          );
        }

        final certificates = controller.certificates.value.data;

        if (certificates.isEmpty) {
          return AppEmptyState(
            icon: Icons.workspace_premium_outlined,
            title: "No certificates yet",
            subtitle:
                "Complete your enrolled courses to unlock verified Code IT certificates.",
            actionLabel: "View My Courses",
            onAction: () => Get.toNamed(AppRoutes.mycourse),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => controller.getCertificated(),
          color: AppColor.primaryOrange,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Achievement Summary Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0F172A),
                          Color(0xFF1E293B),
                          Color(0xFF3A1D12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.darkNavy.withValues(alpha: 0.14),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColor.primaryOrange.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColor.primaryOrange.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: Color(0xFFFFB284),
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${certificates.length} ${certificates.length == 1 ? 'Certificate' : 'Certificates'} Earned",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Verified credentials for your completed Code IT courses.",
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.white70,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Certificates List
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final cert = certificates[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _ModernCertificateCard(
                          certificate: cert,
                          onEmailPressed: () {
                            CustomDialogs.confirmation(
                              title: "Send Certificate",
                              message:
                                  "Do you want us to send this certificate to your registered email?",
                              confirmText: "Send",
                              cancelText: "Cancel",
                              onConfirm: () async {
                                Loader.show(context);
                                try {
                                  await controller.getCertificate(
                                    cert.certicateId,
                                  );
                                } finally {
                                  Loader.hide();
                                }
                              },
                            );
                          },
                          onDownloadPressed:
                              (cert.downloadCertificate != null &&
                                  cert.downloadCertificate!.trim().isNotEmpty)
                              ? () => _openDownloadUrl(
                                  cert.downloadCertificate!.trim(),
                                )
                              : null,
                        ),
                      );
                    },
                    childCount: certificates.length,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _openDownloadUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        CustomDialogs.quickError(message: "Could not open certificate link.");
      }
    } catch (_) {
      CustomDialogs.quickError(message: "Invalid certificate link.");
    }
  }
}

class _ModernCertificateCard extends StatelessWidget {
  final dynamic certificate;
  final VoidCallback onEmailPressed;
  final VoidCallback? onDownloadPressed;

  const _ModernCertificateCard({
    required this.certificate,
    required this.onEmailPressed,
    this.onDownloadPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColor.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkNavy.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Accent Bar
          Container(
            height: 6,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColor.primaryOrange,
                  Color(0xFFF59E0B),
                  AppColor.primaryOrangeDark,
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFFF4EC),
                            Color(0xFFFFE5D3),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        size: 28,
                        color: AppColor.primaryOrange,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "CERTIFICATE OF COMPLETION",
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppColor.primaryOrange,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            certificate.courseName ?? "Course Name",
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColor.darkNavy,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const StatusPill(
                      label: "Verified",
                      color: AppColor.successGreen,
                      icon: Icons.verified_rounded,
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Recipient & Date Metadata Grid
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColor.backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _metaItem(
                          icon: Icons.person_outline_rounded,
                          label: "Issued To",
                          value: certificate.issuedTo ?? "N/A",
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 36,
                        color: AppColor.borderColor,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      Expanded(
                        child: _metaItem(
                          icon: Icons.calendar_today_rounded,
                          label: "Completed On",
                          value: certificate.courseCompletionDate ?? "N/A",
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onEmailPressed,
                        icon: const Icon(Icons.email_outlined, size: 18),
                        label: const Text("Send to Email"),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                    if (onDownloadPressed != null) ...[
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: onDownloadPressed,
                        icon: const Icon(
                          Icons.open_in_new_rounded,
                          size: 18,
                          color: AppColor.darkNavy,
                        ),
                        label: const Text(
                          "View",
                          style: TextStyle(
                            color: AppColor.darkNavy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColor.borderColor),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: AppColor.primaryOrange),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColor.subtitleColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColor.darkNavy,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
