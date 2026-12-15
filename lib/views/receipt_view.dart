import 'package:codeit/controller/auth_controller.dart';
import 'package:codeit/controller/receipt_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/utils/receipt_pdf.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

class ReceiptView extends GetView<ReceiptController> {
  const ReceiptView({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text("Payment Receipts"),
        actions: [
          IconButton(
            onPressed: () => controller.getReceipts(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColor.primaryOrange),
          );
        }

        if (controller.receipts.value.data.isEmpty) {
          return const AppEmptyState(
            icon: Icons.receipt_long_outlined,
            title: "No receipts yet",
            subtitle: "Your payment receipts will appear here once enrolled.",
          );
        }

        final user = authController.profile.value.user;
        final studentName = user?.name ?? "Student";
        final studentPhone = user?.phone ?? "N/A";

        return RefreshIndicator(
          onRefresh: () async => controller.getReceipts(),
          color: AppColor.primaryOrange,
          child: ListView.builder(
            padding: const EdgeInsets.all(14),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: controller.receipts.value.data.length,
            itemBuilder: (context, index) {
              final receipt = controller.receipts.value.data[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: _ReceiptDocumentCard(
                  receipt: receipt,
                  studentName: studentName,
                  studentPhone: studentPhone,
                ),
              );
            },
          ),
        );
      }),
    );
  }
}

class _ReceiptDocumentCard extends StatelessWidget {
  final dynamic receipt;
  final String studentName;
  final String studentPhone;

  const _ReceiptDocumentCard({
    required this.receipt,
    required this.studentName,
    required this.studentPhone,
  });

  double _parseAmount(dynamic raw) {
    if (raw == null) return 0;
    final cleaned = raw.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0;
  }

  String _formatNumber(int value) {
    final str = value.toString();
    final reg = RegExp(r'\B(?=(\d{3})+(?!\d))');
    return str.replaceAllMapped(reg, (m) => ',');
  }

  String _numberToWords(int number) {
    if (number == 0) return 'ZERO';
    const ones = [
      '',
      'ONE',
      'TWO',
      'THREE',
      'FOUR',
      'FIVE',
      'SIX',
      'SEVEN',
      'EIGHT',
      'NINE',
      'TEN',
      'ELEVEN',
      'TWELVE',
      'THIRTEEN',
      'FOURTEEN',
      'FIFTEEN',
      'SIXTEEN',
      'SEVENTEEN',
      'EIGHTEEN',
      'NINETEEN',
    ];
    const tens = [
      '',
      '',
      'TWENTY',
      'THIRTY',
      'FORTY',
      'FIFTY',
      'SIXTY',
      'SEVENTY',
      'EIGHTY',
      'NINETY',
    ];

    String convertBelowThousand(int n) {
      if (n == 0) return '';
      if (n < 20) return ones[n];
      if (n < 100) {
        final t = tens[n ~/ 10];
        final r = n % 10;
        return r == 0 ? t : '$t ${ones[r]}';
      }
      final h = '${ones[n ~/ 100]} HUNDRED';
      final r = n % 100;
      return r == 0 ? h : '$h ${convertBelowThousand(r)}';
    }

    final parts = <String>[];
    var n = number;

    if (n >= 1000000) {
      parts.add('${convertBelowThousand(n ~/ 1000000)} MILLION');
      n %= 1000000;
    }
    if (n >= 1000) {
      parts.add('${convertBelowThousand(n ~/ 1000)} THOUSAND');
      n %= 1000;
    }
    if (n > 0) {
      parts.add(convertBelowThousand(n));
    }
    return parts.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final amount = _parseAmount(receipt.amount).round();
    final formattedAmount = _formatNumber(amount);
    final amountInWords = _numberToWords(amount);
    final receiptNo = receipt.receiptId != null
        ? 'CIT-${receipt.receiptId.toString().padLeft(6, '0')}'
        : '-';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkNavy.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Header: Seller Info (left) + RECEIPT & Meta (right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 11,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CODEIT APPSWARE',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Prithvi Path, Dharan\nPhone: 025-575163\nEmail: info@codeit.com.np',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColor.subtitleColor,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'PAN No: 616162501',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColor.darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'RECEIPT',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _rightMetaRow('Receipt No:', receiptNo),
                    const SizedBox(height: 3),
                    _rightMetaRow('Date:', '${receipt.enrolledDate ?? 'N/A'}'),
                    const SizedBox(height: 3),
                    _rightMetaRow('Pay Mode:', 'Online Payment'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 2, thickness: 1.6, color: Color(0xFF1E293B)),
          const SizedBox(height: 14),

          // Received From
          const Text(
            'Received From',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: AppColor.darkNavy,
            ),
          ),
          const SizedBox(height: 6),
          _labelValueLine('Name:', studentName),
          const SizedBox(height: 3),
          _labelValueLine('Phone:', studentPhone),
          const SizedBox(height: 3),
          _labelValueLine('Address:', '—'),
          const SizedBox(height: 16),

          // Items Table
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColor.borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  color: const Color(0xFFF8FAFC),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 32,
                        child: Text(
                          'S.N.',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColor.darkNavy,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Particulars',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColor.darkNavy,
                          ),
                        ),
                      ),
                      Text(
                        'Amount (Rs.)',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColor.darkNavy,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColor.borderColor,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 11,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 32,
                        child: Text(
                          '1',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColor.textColor,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${receipt.courseName ?? 'Course'}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColor.darkNavy,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Mode: Online',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColor.subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formattedAmount,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColor.darkNavy,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Amount in words + Totals Breakdown
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 10,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    'Amount in words: NPR $amountInWords RUPEES ONLY',
                    style: const TextStyle(
                      fontSize: 10,
                      fontStyle: FontStyle.italic,
                      color: AppColor.textColor,
                      height: 1.45,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 11,
                child: Column(
                  children: [
                    _totalRow('Course Fee', 'Rs. $formattedAmount'),
                    const SizedBox(height: 5),
                    _totalRow('Discount', '- Rs. 0'),
                    const SizedBox(height: 5),
                    _totalRow('Sub Total (Taxable)', 'Rs. $formattedAmount'),
                    const SizedBox(height: 5),
                    _totalRow('VAT (13%)', 'Rs. 0'),
                    const SizedBox(height: 7),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColor.borderColor,
                    ),
                    const SizedBox(height: 7),
                    _totalRow('Total', 'Rs. $formattedAmount', bold: true),
                    const SizedBox(height: 7),
                    _totalRow(
                      'Total Paid',
                      'Rs. $formattedAmount',
                      bold: true,
                      fontSize: 12,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: AppColor.borderColor),
          const SizedBox(height: 10),

          // Bottom Legal Footer
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(
                fontSize: 9.5,
                color: AppColor.subtitleColor,
                height: 1.45,
              ),
              children: [
                TextSpan(
                  text:
                      'This is an automatically generated receipt. If you need an original bill, please contact our Administration at ',
                ),
                TextSpan(
                  text: '+977-25-575163',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkNavy,
                  ),
                ),
                TextSpan(text: ' (Sun–Fri, 10 AM – 5 PM).'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            height: 46,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE86346),
                  AppColor.primaryOrange,
                  AppColor.primaryOrangeDark,
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColor.primaryOrange.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                final box = context.findRenderObject() as RenderBox?;
                final bounds = box != null
                    ? box.localToGlobal(Offset.zero) & box.size
                    : null;
                Loader.show(context);
                try {
                  final bytes = await ReceiptPdf.generate(
                    receipt: receipt,
                    receiptNo: receiptNo,
                    studentName: studentName,
                    studentPhone: studentPhone,
                    formattedAmount: formattedAmount,
                    amountInWords: amountInWords,
                  );
                  await Printing.sharePdf(
                    bytes: bytes,
                    filename: 'receipt_${receipt.receiptId ?? 'codeit'}.pdf',
                    bounds: bounds,
                  );
                } catch (e, st) {
                  debugPrint('PDF export error: $e\n$st');
                  CustomDialogs.quickError(
                    message: 'Failed to export receipt PDF: $e',
                  );
                } finally {
                  Loader.hide();
                }
              },
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
              label: const Text(
                'Download Receipt (PDF)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rightMetaRow(String label, String value) {
    return RichText(
      textAlign: TextAlign.right,
      text: TextSpan(
        style: const TextStyle(fontSize: 10.5, color: AppColor.darkNavy),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(color: AppColor.subtitleColor),
          ),
        ],
      ),
    );
  }

  Widget _labelValueLine(String label, String value) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 11, color: AppColor.textColor),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColor.darkNavy,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }

  Widget _totalRow(
    String label,
    String value, {
    bool bold = false,
    double fontSize = 10.5,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              color: bold ? AppColor.darkNavy : AppColor.subtitleColor,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: AppColor.darkNavy,
          ),
        ),
      ],
    );
  }
}
