import 'package:codeit/model/receipt_model.dart';
import 'package:codeit/utils/receipt_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ReceiptPdf.generate produces valid PDF bytes', () async {
    final receipt = Datum(
      receiptId: 101,
      courseName: 'MERN Stack Development',
      amount: '15000',
      enrolledDate: '2026-12-08',
      download: null,
    );

    final bytes = await ReceiptPdf.generate(
      receipt: receipt,
      receiptNo: 'CIT-000101',
      studentName: 'Sajal Shrestha',
      studentPhone: '9800000000',
      formattedAmount: '15,000',
      amountInWords: 'FIFTEEN THOUSAND',
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
