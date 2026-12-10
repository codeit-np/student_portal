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
    final subtotal = _parseAmount(receipt.amount).round();
    final vat = (subtotal * 0.13).round();
    final total = subtotal + vat;

    final formattedSubtotal = _formatNumber(subtotal);
    final formattedVat = _formatNumber(vat);
    final formattedTotal = _formatNumber(total);
    final amountInWords = _numberToWords(total);

    const borderSide = BorderSide(color: Color(0xFF1E293B), width: 1);
    const thinDivider = Divider(height: 1, thickness: 1, color: Color(0xFF1E293B));

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CODEIT APPSWARE',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.black,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF1E293B), width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // RECEIPT Header
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'RECEIPT',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                thinDivider,

                // Top Notice
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text: 'This is a Receipt, not a VAT Bill. ',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(
                          text:
                              'If you require an original VAT invoice, please contact CodeIT Administration or visit the CodeIT main office.\n',
                        ),
                        TextSpan(
                          text: 'Call: +977-25-575163',
                          style: TextStyle(
                            color: Color(0xFF1D4ED8),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                thinDivider,

                // Seller Info & Receipt Metadata
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 11,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'CodeIT Appsware',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Prithvi Path, Dharan\nPhone: 025-575163\nEmail: info@codeit.com.np',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black87,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 2,
                                runSpacing: 4,
                                children: [
                                  const Text(
                                    'VAT No: ',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                  for (final digit in [
                                    '6',
                                    '1',
                                    '6',
                                    '1',
                                    '6',
                                    '2',
                                    '5',
                                    '0',
                                    '1',
                                  ])
                                    Container(
                                      width: 14,
                                      height: 16,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: const Color(0xFF1E293B),
                                          width: 0.9,
                                        ),
                                      ),
                                      child: Text(
                                        digit,
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(width: 1, color: const Color(0xFF1E293B)),
                      Expanded(
                        flex: 9,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _metaRow(
                                'Receipt No:',
                                '${receipt.receiptId ?? '-'}',
                              ),
                              const SizedBox(height: 4),
                              _metaRow(
                                'Date:',
                                '${receipt.enrolledDate ?? 'N/A'}',
                              ),
                              const SizedBox(height: 4),
                              _metaRow('Pay Mode:', 'Online Payment'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                thinDivider,

                // Buyer Information
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Buyer Information',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.black,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Name: ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(text: studentName),
                                ],
                              ),
                            ),
                          ),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.black,
                              ),
                              children: [
                                TextSpan(
                                  text: 'VAT/PAN No: ',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(text: 'N/A'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Colors.black,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Address: ',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const TextSpan(text: '—   |   '),
                            const TextSpan(
                              text: 'Phone: ',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: studentPhone),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                thinDivider,

                // Items Table Header
                Container(
                  decoration: const BoxDecoration(
                    border: Border(bottom: borderSide),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _tableHeaderCell('S.N.', flex: 2, align: TextAlign.center),
                        _verticalLine(),
                        _tableHeaderCell('HS CODE', flex: 3, align: TextAlign.center),
                        _verticalLine(),
                        _tableHeaderCell('PARTICULARS', flex: 10),
                        _verticalLine(),
                        _tableHeaderCell('QTY', flex: 2, align: TextAlign.right),
                        _verticalLine(),
                        _tableHeaderCell('RATE', flex: 3, align: TextAlign.right),
                        _verticalLine(),
                        _tableHeaderCell('AMOUNT', flex: 3, align: TextAlign.right),
                      ],
                    ),
                  ),
                ),

                // Items Table Row
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _tableBodyCell('1', flex: 2, align: TextAlign.center),
                      _verticalLine(),
                      _tableBodyCell('—', flex: 3, align: TextAlign.center),
                      _verticalLine(),
                      _tableBodyCell(
                        '${receipt.courseName ?? 'Course'}\nMode: Online',
                        flex: 10,
                      ),
                      _verticalLine(),
                      _tableBodyCell('1', flex: 2, align: TextAlign.right),
                      _verticalLine(),
                      _tableBodyCell(
                        formattedSubtotal,
                        flex: 3,
                        align: TextAlign.right,
                      ),
                      _verticalLine(),
                      _tableBodyCell(
                        formattedSubtotal,
                        flex: 3,
                        align: TextAlign.right,
                      ),
                    ],
                  ),
                ),
                thinDivider,

                // Amount in Words + Subtotal / VAT / Total
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 11,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Amount in words: NPR $amountInWords RUPEES ONLY',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.black87,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'E.&O.E.',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _verticalLine(),
                      Expanded(
                        flex: 9,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            children: [
                              _totalRow('Subtotal:', formattedSubtotal),
                              const SizedBox(height: 5),
                              _totalRow('VAT @ 13%:', formattedVat),
                              const SizedBox(height: 6),
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: Color(0xFF1E293B),
                              ),
                              const SizedBox(height: 6),
                              _totalRow(
                                'Total:',
                                formattedTotal,
                                bold: true,
                                fontSize: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                thinDivider,

                // Bottom Legal Footer
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text:
                              'Thank you for choosing Code IT. This is a system-generated payment receipt and is ',
                        ),
                        TextSpan(
                          text: 'not',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(
                          text:
                              ' a VAT invoice under Nepal\'s Value Added Tax Act, 2052. For an official VAT bill, please contact CodeIT Administration or visit the CodeIT main office (',
                        ),
                        TextSpan(
                          text: '+977-25-575163',
                          style: TextStyle(color: Color(0xFF1D4ED8)),
                        ),
                        TextSpan(text: ').'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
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
                    studentName: studentName,
                    studentPhone: studentPhone,
                    formattedSubtotal: formattedSubtotal,
                    formattedVat: formattedVat,
                    formattedTotal: formattedTotal,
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

  Widget _verticalLine() => Container(width: 1, color: const Color(0xFF1E293B));

  Widget _metaRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _tableHeaderCell(
    String text, {
    required int flex,
    TextAlign align = TextAlign.left,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
        child: Text(
          text,
          textAlign: align,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _tableBodyCell(
    String text, {
    required int flex,
    TextAlign align = TextAlign.left,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(5, 8, 5, 18),
        child: Text(
          text,
          textAlign: align,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.black87,
            height: 1.35,
          ),
        ),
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
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            color: Colors.black,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
