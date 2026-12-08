import 'package:codeit/controller/terms_condition_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

class TermsConditionView extends GetView<TermsConditionController> {
  const TermsConditionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(title: const Text("Terms & Conditions")),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.primaryOrange),
            );
          }
          final htmlData = controller.terms.value.data;
          if (htmlData == null || htmlData.toString().trim().isEmpty) {
            return const AppEmptyState(
              icon: Icons.description_outlined,
              title: "Terms & Conditions",
              subtitle: "Unable to load terms and conditions right now.",
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: AppSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Html(data: htmlData),
            ),
          );
        }),
      ),
    );
  }
}
