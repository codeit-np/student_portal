import 'package:codeit/controller/auth_controller.dart';
import 'package:codeit/controller/order_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/app_strings.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

class CheckoutView extends GetView<AuthController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final orderController = Get.find<OrderController>();
    final course = Get.arguments;
    final user = controller.profile.value.user;

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(title: const Text("Checkout")),
      body: Obx(() {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Order Summary Card
              AppSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          color: AppColor.primaryOrange,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Checkout Summary',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColor.darkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _detailRow(
                      'Course',
                      '${course?.courseName ?? ''}',
                      bold: true,
                    ),
                    const SizedBox(height: 12),
                    _detailRow('Batch Starts', '${course?.startDate ?? 'N/A'}'),
                    const SizedBox(height: 12),
                    _detailRow(
                      'Duration',
                      '${course?.courseDuration ?? 'N/A'}',
                    ),
                    const SizedBox(height: 12),
                    _detailRow('Mode', 'Online (Google Meet)'),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          child: Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColor.darkNavy,
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "Rs. ${course?.offerPrice ?? '0'}/-",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColor.primaryOrange,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  'Rs. ${course?.actualPrice ?? '0'}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColor.subtitleColor,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                StatusPill(
                                  label: 'Save ${course?.discount ?? ''}',
                                  color: AppColor.successGreen,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Student Details
              AppSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.account_circle_outlined,
                          color: AppColor.primaryOrange,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Student Details',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColor.darkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _studentItem('Full Name', user?.name ?? 'N/A'),
                    const SizedBox(height: 10),
                    _studentItem('Email', user?.email ?? 'N/A'),
                    const SizedBox(height: 10),
                    _studentItem('WhatsApp', user?.phone ?? 'N/A'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Fonepay QR
              AppSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      "Scan & Pay with Fonepay",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColor.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: Image.asset(
                        AppStrings.fonepay,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Bank Transfer
              _buildBankTransferBox(),

              const SizedBox(height: 16),

              // Receipt Upload
              AppSurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Upload Payment Receipt *",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColor.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: orderController.pickImage,
                      child: orderController.image.value != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Stack(
                                children: [
                                  Image.file(
                                    orderController.image.value!,
                                    width: double.infinity,
                                    height: 200,
                                    fit: BoxFit.cover,
                                  ),
                                  Positioned(
                                    right: 10,
                                    bottom: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black87,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        "Tap to change",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : SizedBox(
                              width: double.infinity,
                              height: 150,
                              child: CustomPaint(
                                painter: DashedBorderPainter(
                                  color: AppColor.subtitleColor,
                                  strokeWidth: 1.5,
                                  dashWidth: 6,
                                  dashSpace: 6,
                                  borderRadius: 14,
                                ),
                                child: const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.cloud_upload_outlined,
                                        color: AppColor.primaryOrange,
                                        size: 38,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Tap to upload screenshot',
                                        style: TextStyle(
                                          color: AppColor.darkNavy,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'PNG, JPG • Max 2MB',
                                        style: TextStyle(
                                          color: AppColor.subtitleColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Checkbox(
                          value: orderController.terms.value,
                          activeColor: AppColor.primaryOrange,
                          onChanged: (value) {
                            orderController.terms.value = value ?? false;
                          },
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Get.toNamed(AppRoutes.terms),
                            child: const Text.rich(
                              TextSpan(
                                text: "I agree to the ",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColor.textColor,
                                ),
                                children: [
                                  TextSpan(
                                    text: "Terms and Conditions",
                                    style: TextStyle(
                                      color: AppColor.primaryOrange,
                                      fontWeight: FontWeight.w700,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          if (orderController.image.value == null) {
                            CustomDialogs.warning(
                              title: "Receipt Required",
                              message:
                                  "Please upload your payment receipt to continue.",
                            );
                            return;
                          }
                          if (!orderController.terms.value) {
                            CustomDialogs.warning(
                              title: "Terms & Conditions",
                              message:
                                  "Please accept the Terms and Conditions to continue.",
                            );
                            return;
                          }
                          CustomDialogs.confirmation(
                            title: "Confirm Enrollment",
                            message:
                                "Submit your payment receipt and enroll in this course?",
                            onConfirm: () async {
                              Loader.show(context);
                              bool ok = false;
                              try {
                                ok = await orderController.placeOrder(
                                  orderController.image.value!,
                                  course.upcomingId,
                                );
                              } finally {
                                Loader.hide();
                              }
                              if (ok) {
                                Get.offAndToNamed(AppRoutes.confirmation);
                              }
                            },
                          );
                        },
                        child: const Text('Confirm Payment & Enroll'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Verification may take up to 24 hours. You will receive portal access upon verification.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColor.subtitleColor,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildBankTransferBox() {
    const accountNumber = '01600106885462000001';
    return AppSurfaceCard(
      padding: const EdgeInsets.all(20),
      color: AppColor.primaryOrangeLight,
      borderColor: AppColor.primaryOrange.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_rounded, color: AppColor.darkNavy),
              SizedBox(width: 8),
              Text(
                'Bank Transfer',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColor.darkNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _bankRow('Bank:', 'Nepal Bank Limited'),
          const SizedBox(height: 6),
          _bankRow('Account Name:', 'Code IT'),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text(
                'Ac/No: ',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColor.darkNavy,
                  fontSize: 13,
                ),
              ),
              const Expanded(
                child: Text(
                  accountNumber,
                  style: TextStyle(color: AppColor.darkNavy, fontSize: 13),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 16,
                  color: AppColor.primaryOrange,
                ),
                onPressed: () {
                  Clipboard.setData(const ClipboardData(text: accountNumber));
                  CustomDialogs.quickSuccess(message: "Account number copied");
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          _bankRow('Branch:', 'Dharan'),
        ],
      ),
    );
  }

  Widget _bankRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColor.darkNavy,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: AppColor.darkNavy, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value, {bool bold = false}) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColor.subtitleColor),
          ),
        ),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: AppColor.darkNavy,
            ),
          ),
        ),
      ],
    );
  }

  Widget _studentItem(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColor.subtitleColor),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColor.darkNavy,
          ),
        ),
      ],
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double borderRadius;

  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.dashWidth = 8.0,
    this.dashSpace = 6.0,
    this.borderRadius = 8.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(borderRadius),
        ),
      );

    final dashPath = Path();
    for (final pathMetric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < pathMetric.length) {
        dashPath.addPath(
          pathMetric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
