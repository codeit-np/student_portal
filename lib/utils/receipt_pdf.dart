import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ReceiptPdf {
  static Future<Uint8List> generate({
    required dynamic receipt,
    required String receiptNo,
    required String studentName,
    required String studentPhone,
    required String formattedAmount,
    required String amountInWords,
  }) async {
    final doc = pw.Document();
    const darkText = PdfColor.fromInt(0xFF0F172A);
    const bodyText = PdfColor.fromInt(0xFF1E293B);
    const mutedText = PdfColor.fromInt(0xFF64748B);
    const borderLight = PdfColor.fromInt(0xFFE2E8F0);
    const tableHeaderBg = PdfColor.fromInt(0xFFF8FAFC);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(22),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              border: pw.Border.all(color: borderLight, width: 1),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                // Top Header: Seller Info (left) + RECEIPT & Meta (right)
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'CODEIT APPSWARE',
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: darkText,
                            letterSpacing: 0.4,
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          'Prithvi Path, Dharan\nPhone: 025-575163\nEmail: info@codeit.com.np',
                          style: const pw.TextStyle(
                            fontSize: 9.5,
                            color: mutedText,
                            lineSpacing: 2.5,
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Text(
                          'PAN No: 616162501',
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            fontWeight: pw.FontWeight.bold,
                            color: darkText,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'ABBREVIATED RECEIPT',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: darkText,
                            letterSpacing: 0.8,
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        _rightMetaRow('Receipt No:', receiptNo, darkText, mutedText),
                        pw.SizedBox(height: 3),
                        _rightMetaRow(
                          'Date:',
                          '${receipt.enrolledDate ?? 'N/A'}',
                          darkText,
                          mutedText,
                        ),
                        pw.SizedBox(height: 3),
                        _rightMetaRow(
                          'Pay Mode:',
                          'Online Payment',
                          darkText,
                          mutedText,
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 14),
                pw.Divider(height: 1.5, thickness: 1.5, color: bodyText),
                pw.SizedBox(height: 14),

                // Received From
                pw.Text(
                  'Received From',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                    color: darkText,
                  ),
                ),
                pw.SizedBox(height: 6),
                _labelValueLine('Name:', studentName, darkText, bodyText),
                pw.SizedBox(height: 3),
                _labelValueLine('Phone:', studentPhone, darkText, bodyText),
                pw.SizedBox(height: 3),
                _labelValueLine('Address:', '-', darkText, bodyText),
                pw.SizedBox(height: 16),

                // Items Table
                pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: borderLight, width: 1),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(4),
                    ),
                  ),
                  child: pw.Table(
                    border: const pw.TableBorder(
                      horizontalInside: pw.BorderSide(
                        color: borderLight,
                        width: 1,
                      ),
                    ),
                    columnWidths: {
                      0: const pw.FlexColumnWidth(2),
                      1: const pw.FlexColumnWidth(11),
                      2: const pw.FlexColumnWidth(4),
                    },
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: tableHeaderBg,
                        ),
                        children: [
                          _tableHeaderCell('S.N.', darkText),
                          _tableHeaderCell('Particulars', darkText),
                          _tableHeaderCell(
                            'Amount (Rs.)',
                            darkText,
                            align: pw.TextAlign.right,
                          ),
                        ],
                      ),
                      pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            child: pw.Text(
                              '1',
                              style: const pw.TextStyle(
                                fontSize: 10,
                                color: bodyText,
                              ),
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  '${receipt.courseName ?? 'Course'}',
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold,
                                    color: darkText,
                                  ),
                                ),
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  'Mode: Online',
                                  style: const pw.TextStyle(
                                    fontSize: 9,
                                    color: mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            child: pw.Text(
                              formattedAmount,
                              textAlign: pw.TextAlign.right,
                              style: const pw.TextStyle(
                                fontSize: 10,
                                color: darkText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 16),

                // Amount in words + Totals Breakdown
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      flex: 11,
                      child: pw.Padding(
                        padding: const pw.EdgeInsets.only(right: 16),
                        child: pw.Text(
                          'Amount in words: NPR $amountInWords RUPEES ONLY',
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            fontStyle: pw.FontStyle.italic,
                            color: bodyText,
                            lineSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 9,
                      child: pw.Column(
                        children: [
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.RichText(
                                text: pw.TextSpan(
                                  children: [
                                    pw.TextSpan(
                                      text: 'Total ',
                                      style: pw.TextStyle(
                                        fontSize: 10,
                                        fontWeight: pw.FontWeight.bold,
                                        color: darkText,
                                      ),
                                    ),
                                    const pw.TextSpan(
                                      text: '(Incl. 13% VAT)',
                                      style: pw.TextStyle(
                                        fontSize: 8.5,
                                        color: mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              pw.Text(
                                'Rs. $formattedAmount',
                                style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  color: darkText,
                                ),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 7),
                          pw.Divider(
                            height: 1,
                            thickness: 1,
                            color: darkText,
                          ),
                          pw.SizedBox(height: 7),
                          _totalRow(
                            'Total Paid',
                            'Rs. $formattedAmount',
                            darkText,
                            darkText,
                            bold: true,
                            fontSize: 11,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Divider(height: 1, thickness: 0.8, color: borderLight),
                pw.SizedBox(height: 10),

                // Footer
                pw.RichText(
                  textAlign: pw.TextAlign.center,
                  text: pw.TextSpan(
                    style: const pw.TextStyle(
                      fontSize: 8.5,
                      color: mutedText,
                      lineSpacing: 2,
                    ),
                    children: [
                      const pw.TextSpan(
                        text:
                            'This is a computer-generated receipt. If you need the original, please contact ',
                      ),
                      pw.TextSpan(
                        text: '025-575163',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: darkText,
                        ),
                      ),
                      const pw.TextSpan(text: '.'),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _rightMetaRow(
    String label,
    String value,
    PdfColor darkText,
    PdfColor mutedText,
  ) {
    return pw.RichText(
      text: pw.TextSpan(
        style: pw.TextStyle(fontSize: 9.5, color: darkText),
        children: [
          pw.TextSpan(
            text: '$label ',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.TextSpan(
            text: value,
            style: pw.TextStyle(color: mutedText),
          ),
        ],
      ),
    );
  }

  static pw.Widget _labelValueLine(
    String label,
    String value,
    PdfColor darkText,
    PdfColor bodyText,
  ) {
    return pw.RichText(
      text: pw.TextSpan(
        style: pw.TextStyle(fontSize: 10, color: bodyText),
        children: [
          pw.TextSpan(
            text: '$label ',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: darkText,
            ),
          ),
          pw.TextSpan(text: value),
        ],
      ),
    );
  }

  static pw.Widget _tableHeaderCell(
    String text,
    PdfColor darkText, {
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 9.5,
          fontWeight: pw.FontWeight.bold,
          color: darkText,
        ),
      ),
    );
  }

  static pw.Widget _totalRow(
    String label,
    String value,
    PdfColor valueColor,
    PdfColor labelColor, {
    bool bold = false,
    double fontSize = 9.5,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: labelColor,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
