import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ReceiptPdf {
  static Future<Uint8List> generate({
    required dynamic receipt,
    required String studentName,
    required String studentPhone,
    required String formattedSubtotal,
    required String formattedVat,
    required String formattedTotal,
    required String amountInWords,
  }) async {
    final doc = pw.Document();
    const borderColor = PdfColor.fromInt(0xFF1E293B);
    const brandColor = PdfColor.fromInt(0xFFDC4A2A);
    const linkBlue = PdfColor.fromInt(0xFF1D4ED8);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'CODEIT APPSWARE',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: brandColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  pw.Text(
                    'Receipt #${receipt.receiptId ?? '-'}',
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: borderColor,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Container(
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: borderColor, width: 1.4),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    // RECEIPT Header
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 8),
                      child: pw.Text(
                        'RECEIPT',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    pw.Divider(height: 1, thickness: 1, color: borderColor),

                    // Top Notice
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: pw.RichText(
                        textAlign: pw.TextAlign.center,
                        text: pw.TextSpan(
                          style: const pw.TextStyle(
                            fontSize: 9.5,
                            lineSpacing: 2,
                          ),
                          children: [
                            pw.TextSpan(
                              text: 'This is a Receipt, not a VAT Bill. ',
                              style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            const pw.TextSpan(
                              text:
                                  'If you require an original VAT invoice, please contact CodeIT Administration or visit the CodeIT main office.\n',
                            ),
                            pw.TextSpan(
                              text: 'Call: +977-25-575163',
                              style: pw.TextStyle(
                                color: linkBlue,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    pw.Divider(height: 1, thickness: 1, color: borderColor),

                    // Seller Info & Receipt Metadata
                    pw.Table(
                      border: const pw.TableBorder(
                        verticalInside: pw.BorderSide(
                          color: borderColor,
                          width: 1,
                        ),
                      ),
                      columnWidths: {
                        0: const pw.FlexColumnWidth(11),
                        1: const pw.FlexColumnWidth(9),
                      },
                      children: [
                        pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(10),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(
                                    'CodeIT Appsware',
                                    style: pw.TextStyle(
                                      fontSize: 12,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                  pw.SizedBox(height: 3),
                                  pw.Text(
                                    'Prithvi Path, Dharan\nPhone: 025-575163\nEmail: info@codeit.com.np',
                                    style: pw.TextStyle(
                                      fontSize: 9.5,
                                      lineSpacing: 2,
                                    ),
                                  ),
                                  pw.SizedBox(height: 8),
                                  pw.Row(
                                    children: [
                                      pw.Text(
                                        'VAT No: ',
                                        style: pw.TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: pw.FontWeight.bold,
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
                                        pw.Container(
                                          width: 14,
                                          height: 16,
                                          margin: const pw.EdgeInsets.only(
                                            right: 2,
                                          ),
                                          alignment: pw.Alignment.center,
                                          decoration: pw.BoxDecoration(
                                            border: pw.Border.all(
                                              color: borderColor,
                                              width: 0.8,
                                            ),
                                          ),
                                          child: pw.Text(
                                            digit,
                                            style: pw.TextStyle(
                                              fontSize: 8.5,
                                              fontWeight: pw.FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(10),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  _metaRow(
                                    'Receipt No:',
                                    '${receipt.receiptId ?? '-'}',
                                  ),
                                  pw.SizedBox(height: 5),
                                  _metaRow(
                                    'Date:',
                                    '${receipt.enrolledDate ?? 'N/A'}',
                                  ),
                                  pw.SizedBox(height: 5),
                                  _metaRow('Pay Mode:', 'Online Payment'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.Divider(height: 1, thickness: 1, color: borderColor),

                    // Buyer Information
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Buyer Information',
                            style: pw.TextStyle(
                              fontSize: 10.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.RichText(
                                text: pw.TextSpan(
                                  style: const pw.TextStyle(fontSize: 10),
                                  children: [
                                    pw.TextSpan(
                                      text: 'Name: ',
                                      style: pw.TextStyle(
                                        fontWeight: pw.FontWeight.bold,
                                      ),
                                    ),
                                    pw.TextSpan(text: studentName),
                                  ],
                                ),
                              ),
                              pw.RichText(
                                text: pw.TextSpan(
                                  style: const pw.TextStyle(fontSize: 10),
                                  children: [
                                    pw.TextSpan(
                                      text: 'VAT/PAN No: ',
                                      style: pw.TextStyle(
                                        fontWeight: pw.FontWeight.bold,
                                      ),
                                    ),
                                    const pw.TextSpan(text: 'N/A'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 4),
                          pw.RichText(
                            text: pw.TextSpan(
                              style: const pw.TextStyle(fontSize: 10),
                              children: [
                                pw.TextSpan(
                                  text: 'Address: ',
                                  style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                                const pw.TextSpan(text: '-   |   '),
                                pw.TextSpan(
                                  text: 'Phone: ',
                                  style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                                pw.TextSpan(text: studentPhone),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.Divider(height: 1, thickness: 1, color: borderColor),

                    // Items Table
                    pw.Table(
                      border: const pw.TableBorder(
                        horizontalInside: pw.BorderSide(
                          color: borderColor,
                          width: 1,
                        ),
                        verticalInside: pw.BorderSide(
                          color: borderColor,
                          width: 1,
                        ),
                      ),
                      columnWidths: {
                        0: const pw.FlexColumnWidth(2),
                        1: const pw.FlexColumnWidth(3),
                        2: const pw.FlexColumnWidth(10),
                        3: const pw.FlexColumnWidth(2),
                        4: const pw.FlexColumnWidth(3),
                        5: const pw.FlexColumnWidth(3),
                      },
                      children: [
                        pw.TableRow(
                          children: [
                            _tableHeaderCell(
                              'S.N.',
                              align: pw.TextAlign.center,
                            ),
                            _tableHeaderCell(
                              'HS CODE',
                              align: pw.TextAlign.center,
                            ),
                            _tableHeaderCell('PARTICULARS'),
                            _tableHeaderCell('QTY', align: pw.TextAlign.right),
                            _tableHeaderCell('RATE', align: pw.TextAlign.right),
                            _tableHeaderCell(
                              'AMOUNT',
                              align: pw.TextAlign.right,
                            ),
                          ],
                        ),
                        pw.TableRow(
                          children: [
                            _tableBodyCell('1', align: pw.TextAlign.center),
                            _tableBodyCell('-', align: pw.TextAlign.center),
                            _tableBodyCell(
                              '${receipt.courseName ?? 'Course'}\nMode: Online',
                            ),
                            _tableBodyCell('1', align: pw.TextAlign.right),
                            _tableBodyCell(
                              formattedSubtotal,
                              align: pw.TextAlign.right,
                            ),
                            _tableBodyCell(
                              formattedSubtotal,
                              align: pw.TextAlign.right,
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.Divider(height: 1, thickness: 1, color: borderColor),

                    // Amount in Words + Totals
                    pw.Table(
                      border: const pw.TableBorder(
                        verticalInside: pw.BorderSide(
                          color: borderColor,
                          width: 1,
                        ),
                      ),
                      columnWidths: {
                        0: const pw.FlexColumnWidth(11),
                        1: const pw.FlexColumnWidth(9),
                      },
                      children: [
                        pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(10),
                              child: pw.Text(
                                'Amount in words: NPR $amountInWords RUPEES ONLY',
                                style: pw.TextStyle(
                                  fontSize: 9.5,
                                  fontStyle: pw.FontStyle.italic,
                                ),
                              ),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(10),
                              child: pw.Column(
                                children: [
                                  _totalRow('Subtotal:', formattedSubtotal),
                                  pw.SizedBox(height: 4),
                                  _totalRow('VAT (13%):', formattedVat),
                                  pw.SizedBox(height: 6),
                                  pw.Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: borderColor,
                                  ),
                                  pw.SizedBox(height: 6),
                                  _totalRow(
                                    'Total:',
                                    formattedTotal,
                                    bold: true,
                                    fontSize: 11.5,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.Divider(height: 1, thickness: 1, color: borderColor),

                    // Bottom Legal Footer
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: pw.RichText(
                        textAlign: pw.TextAlign.center,
                        text: pw.TextSpan(
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            lineSpacing: 2,
                          ),
                          children: [
                            const pw.TextSpan(
                              text:
                                  'Thank you for choosing Code IT. This is a system-generated payment receipt and is ',
                            ),
                            pw.TextSpan(
                              text: 'not',
                              style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            const pw.TextSpan(
                              text:
                                  ' a VAT invoice under Nepal\'s Value Added Tax Act, 2052. For an official VAT bill, please contact CodeIT Administration or visit the CodeIT main office (',
                            ),
                            const pw.TextSpan(
                              text: '+977-25-575163',
                              style: pw.TextStyle(color: linkBlue),
                            ),
                            const pw.TextSpan(text: ').'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _metaRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 70,
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Expanded(
          child: pw.Text(value, style: const pw.TextStyle(fontSize: 9.5)),
        ),
      ],
    );
  }

  static pw.Widget _tableHeaderCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  static pw.Widget _tableBodyCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.fromLTRB(5, 8, 5, 16),
      child: pw.Text(
        text,
        textAlign: align,
        style: const pw.TextStyle(fontSize: 9.5, lineSpacing: 2),
      ),
    );
  }

  static pw.Widget _totalRow(
    String label,
    String value, {
    bool bold = false,
    double fontSize = 10,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
