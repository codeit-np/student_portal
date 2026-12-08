import 'package:codeit/controller/terms_condition_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

class TermsConditionView extends GetView<TermsConditionController> {
  const TermsConditionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text("Terms & Conditions"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () => controller.getTermsCondition(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColor.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColor.borderColor),
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  color: AppColor.darkNavy,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.primaryOrange),
            );
          }

          final htmlData = controller.terms.value.data;
          if (htmlData == null || htmlData.trim().isEmpty) {
            return AppEmptyState(
              icon: Icons.description_outlined,
              title: "Terms & Conditions",
              subtitle: "Unable to load terms and conditions right now.",
              actionLabel: "Try Again",
              onAction: () => controller.getTermsCondition(),
            );
          }

          return RefreshIndicator(
            color: AppColor.primaryOrange,
            onRefresh: () async => controller.getTermsCondition(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Modern Header Card
                  Container(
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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColor.primaryOrange.withValues(
                              alpha: 0.2,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColor.primaryOrange.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.gavel_rounded,
                            color: Color(0xFFFFB284),
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "LEGAL & POLICIES",
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFFFB284),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Terms & Conditions",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Please read our student portal guidelines carefully.",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Clean Styled HTML Document Card
                  AppSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    radius: 22,
                    child: Html(
                      data: htmlData,
                      style: {
                        "body": Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                          color: AppColor.textColor,
                          fontSize: FontSize(14),
                          lineHeight: LineHeight.number(1.55),
                        ),
                        "h1": Style(
                          color: AppColor.darkNavy,
                          fontSize: FontSize(19),
                          fontWeight: FontWeight.w800,
                          margin: Margins.only(top: 12, bottom: 8),
                        ),
                        "h2": Style(
                          color: AppColor.darkNavy,
                          fontSize: FontSize(17),
                          fontWeight: FontWeight.w800,
                          margin: Margins.only(top: 12, bottom: 6),
                        ),
                        "h3": Style(
                          color: AppColor.primaryOrange,
                          fontSize: FontSize(15),
                          fontWeight: FontWeight.w700,
                          margin: Margins.only(top: 10, bottom: 6),
                        ),
                        "p": Style(
                          color: AppColor.textColor,
                          margin: Margins.only(bottom: 10),
                        ),
                        "li": Style(
                          color: AppColor.textColor,
                          margin: Margins.only(bottom: 6),
                        ),
                        "a": Style(
                          color: AppColor.primaryOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
