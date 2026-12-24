import 'package:codeit/controller/auth_controller.dart';
import 'package:codeit/controller/receipt_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_routes.dart';
import 'package:codeit/utils/helper.dart';
import 'package:codeit/utils/receipt_pdf.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

class ReceiptView extends StatefulWidget {
  const ReceiptView({super.key});

  @override
  State<ReceiptView> createState() => _ReceiptViewState();
}

class _ReceiptViewState extends State<ReceiptView> {
  final ReceiptController controller = Get.find<ReceiptController>();
  final AuthController authController = Get.find<AuthController>();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  String _formatReceiptNo(dynamic id) {
    if (id == null) return '-';
    return 'CIT-${id.toString().padLeft(6, '0')}';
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

  Future<void> _downloadPdf({
    required BuildContext buttonContext,
    required dynamic receipt,
    required String studentName,
    required String studentPhone,
  }) async {
    final box = buttonContext.findRenderObject() as RenderBox?;
    final bounds = box != null
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    final amount = _parseAmount(receipt.amount).round();
    final formattedAmount = _formatNumber(amount);
    final amountInWords = _numberToWords(amount);
    final receiptNo = _formatReceiptNo(receipt.receiptId);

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
      CustomDialogs.quickError(message: 'Failed to export receipt PDF: $e');
    } finally {
      Loader.hide();
    }
  }

  void _showReceiptPreview({
    required dynamic receipt,
    required String studentName,
    required String studentPhone,
  }) {
    final amount = _parseAmount(receipt.amount).round();
    final formattedAmount = _formatNumber(amount);
    final amountInWords = _numberToWords(amount);
    final receiptNo = _formatReceiptNo(receipt.receiptId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.88,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColor.backgroundColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColor.borderColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Receipt #$receiptNo',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColor.darkNavy,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetCtx),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColor.borderColor),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(14),
                      child: _ReceiptDocumentCard(
                        receipt: receipt,
                        receiptNo: receiptNo,
                        studentName: studentName,
                        studentPhone: studentPhone,
                        formattedAmount: formattedAmount,
                        amountInWords: amountInWords,
                        onDownload: (btnCtx) => _downloadPdf(
                          buttonContext: btnCtx,
                          receipt: receipt,
                          studentName: studentName,
                          studentPhone: studentPhone,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColor.borderColor, height: 1),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColor.primaryOrange),
          );
        }

        final allReceipts = controller.receipts.value.data;
        if (allReceipts.isEmpty) {
          return AppEmptyState(
            icon: Icons.receipt_long_outlined,
            title: "No Receipts Available Yet",
            subtitle:
                "Once your course enrollment is approved, your official payment receipts will appear here.",
            actionLabel: "Browse Upcoming Classes",
            onAction: () => Get.toNamed(AppRoutes.upcoming),
          );
        }

        final user = authController.profile.value.user;
        final studentName = user?.name ?? "Student";
        final studentPhone = user?.phone ?? "N/A";
        final totalPaid = allReceipts.fold<int>(
          0,
          (sum, r) => sum + _parseAmount(r.amount).round(),
        );

        final q = _searchQuery.trim().toLowerCase();
        final filtered = q.isEmpty
            ? allReceipts
            : allReceipts.where((r) {
                final course = (r.courseName ?? '').toLowerCase();
                final ref = _formatReceiptNo(r.receiptId).toLowerCase();
                final rawId = (r.receiptId?.toString() ?? '').toLowerCase();
                return course.contains(q) ||
                    ref.contains(q) ||
                    rawId.contains(q);
              }).toList();

        return RefreshIndicator(
          onRefresh: () async => controller.getReceipts(),
          color: AppColor.primaryOrange,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // Header Banner Card
              AppSurfaceCard(
                padding: const EdgeInsets.all(18),
                radius: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.primaryOrangeLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColor.primaryOrange.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_rounded,
                            size: 13,
                            color: AppColor.primaryOrange,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Billing & Receipts',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColor.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Payment Receipts',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'View and download official payment receipts for your enrolled courses.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColor.subtitleColor,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.backgroundColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColor.borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'TOTAL PAID (${allReceipts.length})',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: AppColor.subtitleColor,
                            ),
                          ),
                          Text(
                            'Rs. ${_formatNumber(totalPaid)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColor.darkNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Search Toolbar
              AppSurfaceCard(
                padding: const EdgeInsets.all(12),
                radius: 16,
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      decoration: InputDecoration(
                        hintText: 'Search by course name or receipt #...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Showing ${filtered.length} of ${allReceipts.length} receipts',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColor.subtitleColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (_searchQuery.trim().isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: const Text(
                              'Reset',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColor.primaryOrange,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Receipts List or Empty Filter State
              if (filtered.isEmpty)
                AppSurfaceCard(
                  padding: const EdgeInsets.all(28),
                  radius: 20,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.search_off_rounded,
                          size: 26,
                          color: AppColor.subtitleColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No matching receipts found',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColor.darkNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Try searching with a different course name or receipt number.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColor.subtitleColor,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        child: const Text('Clear Search'),
                      ),
                    ],
                  ),
                )
              else
                ...filtered.map((receipt) {
                  final amount = _parseAmount(receipt.amount).round();
                  final formattedAmount = _formatNumber(amount);
                  final receiptNo = _formatReceiptNo(receipt.receiptId);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CompactReceiptCard(
                      courseName: receipt.courseName ?? 'Course',
                      receiptNo: receiptNo,
                      enrolledDate: receipt.enrolledDate ?? 'N/A',
                      formattedAmount: formattedAmount,
                      onPreview: () => _showReceiptPreview(
                        receipt: receipt,
                        studentName: studentName,
                        studentPhone: studentPhone,
                      ),
                      onDownload: (btnCtx) => _downloadPdf(
                        buttonContext: btnCtx,
                        receipt: receipt,
                        studentName: studentName,
                        studentPhone: studentPhone,
                      ),
                    ),
                  );
                }),
            ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _CompactReceiptCard extends StatelessWidget {
  final String courseName;
  final String receiptNo;
  final String enrolledDate;
  final String formattedAmount;
  final VoidCallback onPreview;
  final void Function(BuildContext btnCtx) onDownload;

  const _CompactReceiptCard({
    required this.courseName,
    required this.receiptNo,
    required this.enrolledDate,
    required this.formattedAmount,
    required this.onPreview,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkNavy.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onPreview,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColor.primaryOrangeLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColor.primaryOrange.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
                      color: AppColor.primaryOrange,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          courseName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColor.darkNavy,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '#$receiptNo',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.textColor,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 12,
                                  color: AppColor.primaryOrange,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  enrolledDate,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColor.subtitleColor,
                                  ),
                                ),
                              ],
                            ),
                            const Text(
                              '· Online Payment',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColor.subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColor.borderColor),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rs. $formattedAmount',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColor.darkNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: AppColor.successGreen,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Paid',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColor.successGreen,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton(
                        onPressed: onPreview,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColor.darkNavy,
                          side: const BorderSide(color: AppColor.borderColor),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'View',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Builder(
                        builder: (btnCtx) => ElevatedButton.icon(
                          onPressed: () => onDownload(btnCtx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primaryOrangeLight,
                            foregroundColor: AppColor.primaryOrange,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.download_rounded, size: 16),
                          label: const Text(
                            'Receipt',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptDocumentCard extends StatelessWidget {
  final dynamic receipt;
  final String receiptNo;
  final String studentName;
  final String studentPhone;
  final String formattedAmount;
  final String amountInWords;
  final void Function(BuildContext btnCtx) onDownload;

  const _ReceiptDocumentCard({
    required this.receipt,
    required this.receiptNo,
    required this.studentName,
    required this.studentPhone,
    required this.formattedAmount,
    required this.amountInWords,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                flex: 11,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CODEIT APPSWARE',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColor.darkNavy,
                        letterSpacing: 0.3,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Prithvi Path, Dharan\nPhone: 025-575163\nEmail: info@codeit.com.np',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColor.subtitleColor,
                        height: 1.45,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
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
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        'ABBREVIATED RECEIPT',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColor.darkNavy,
                          letterSpacing: 0.8,
                        ),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: RichText(
                            text: const TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Total ',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.darkNavy,
                                  ),
                                ),
                                TextSpan(
                                  text: '(Incl. 13% VAT)',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: AppColor.subtitleColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Rs. $formattedAmount',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColor.darkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    const Divider(
                      height: 1,
                      thickness: 1.2,
                      color: AppColor.darkNavy,
                    ),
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
                      'This is a computer-generated receipt. If you need the original, please contact ',
                ),
                TextSpan(
                  text: '025-575163',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkNavy,
                  ),
                ),
                TextSpan(text: '.'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Builder(
            builder: (btnCtx) => SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryOrange,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => onDownload(btnCtx),
                icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                label: const Text(
                  'Download Receipt (PDF)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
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
