import 'dart:typed_data';

import 'package:codeit/model/attendance_model.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class AttendanceReportPdf {
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static String _fmtDate(DateTime dt) {
    final m = _months[dt.month - 1];
    final d = dt.day.toString().padLeft(2, '0');
    return '$m $d, ${dt.year}';
  }

  static String _fmtDateWithDay(String rawDate) {
    final dt = DateTime.tryParse(rawDate);
    if (dt == null) return rawDate;
    final m = _months[dt.month - 1];
    final d = dt.day.toString().padLeft(2, '0');
    final w = _weekdays[dt.weekday - 1];
    return '$m $d, ${dt.year} ($w)';
  }

  static String _fmtTime(DateTime? dt) {
    if (dt == null) return '-';
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hStr = h12.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hStr:$min $period';
  }

  static String _fmtDuration(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  static Future<pw.Font?> _loadNepaliFont() async {
    try {
      final data = await rootBundle.load(
        'assets/fonts/NotoSansDevanagari-Regular.ttf',
      );
      return pw.Font.ttf(data);
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List> generate(AttendanceBatchSummary report) async {
    final nepaliFont = await _loadNepaliFont();
    final doc = pw.Document(
      theme: nepaliFont != null
          ? pw.ThemeData.withFont(fontFallback: [nepaliFont])
          : null,
    );

    const darkText = PdfColor.fromInt(0xFF111827);
    const bodyText = PdfColor.fromInt(0xFF374151);
    const headerSub = PdfColor.fromInt(0xFF4B5563);
    const mutedText = PdfColor.fromInt(0xFF6B7280);
    const faintText = PdfColor.fromInt(0xFF9CA3AF);
    const borderLight = PdfColor.fromInt(0xFFE5E7EB);
    const rowBorder = PdfColor.fromInt(0xFFF3F4F6);
    const softBg = PdfColor.fromInt(0xFFF9FAFB);
    const thBg = PdfColor.fromInt(0xFFF3F4F6);
    const brandOrange = PdfColor.fromInt(0xFFDC4A2A);
    const greenText = PdfColor.fromInt(0xFF065F46);
    const greenBg = PdfColor.fromInt(0xFFECFDF5);
    const greenBorder = PdfColor.fromInt(0xFFA7F3D0);
    const redText = PdfColor.fromInt(0xFF991B1B);
    const redBg = PdfColor.fromInt(0xFFFEF2F2);
    const redBorder = PdfColor.fromInt(0xFFFECACA);
    const amberText = PdfColor.fromInt(0xFFB45309);
    const amberDark = PdfColor.fromInt(0xFF92400E);
    const blueText = PdfColor.fromInt(0xFF1E40AF);

    final issuedStr = _fmtDate(DateTime.now());
    final totalHours = report.totalMinutes ~/ 60;
    final remMins = report.totalMinutes % 60;
    final durationStr = '${totalHours}h ${remMins}m';

    String badgeText;
    PdfColor badgeBg;
    PdfColor badgeFg;
    PdfColor badgeBorder;
    if (!report.internshipAvailable) {
      badgeText = 'NO INTERNSHIP OFFERED FOR THIS COURSE';
      badgeBg = thBg;
      badgeFg = headerSub;
      badgeBorder = const PdfColor.fromInt(0xFFD1D5DB);
    } else if (report.qualified == true) {
      badgeText = 'QUALIFIED FOR INTERNSHIP (>=80%)';
      badgeBg = greenBg;
      badgeFg = greenText;
      badgeBorder = greenBorder;
    } else {
      badgeText = 'NOT QUALIFIED (< 80%)';
      badgeBg = redBg;
      badgeFg = redText;
      badgeBorder = redBorder;
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 10),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: darkText, width: 1.5),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Code IT - Student Attendance Report',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: darkText,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'Official Session Attendance & Internship Qualification Statement',
                      style: pw.TextStyle(fontSize: 9.5, color: headerSub),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Issued: $issuedStr',
                      style: pw.TextStyle(fontSize: 9.5, color: headerSub),
                    ),
                    if (report.issuedNepaliDate != null &&
                        report.issuedNepaliDate!.isNotEmpty) ...[
                      pw.SizedBox(height: 2),
                      pw.Text(
                        report.issuedNepaliDate!,
                        style: pw.TextStyle(fontSize: 8.5, color: mutedText),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),

          // Student & Batch Info Card
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: pw.BoxDecoration(
              color: softBg,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: borderLight),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        report.studentName ?? 'Student',
                        style: pw.TextStyle(
                          fontSize: 13,
                          fontWeight: pw.FontWeight.bold,
                          color: darkText,
                        ),
                      ),
                      if (report.studentEmail != null &&
                          report.studentEmail!.isNotEmpty) ...[
                        pw.SizedBox(height: 2),
                        pw.Text(
                          report.studentEmail!,
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            color: headerSub,
                          ),
                        ),
                      ],
                      pw.SizedBox(height: 4),
                      pw.RichText(
                        text: pw.TextSpan(
                          style: pw.TextStyle(fontSize: 9.5, color: bodyText),
                          children: [
                            const pw.TextSpan(text: 'Course: '),
                            pw.TextSpan(
                              text: report.courseName ?? '-',
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                            ),
                            const pw.TextSpan(text: '  |  Batch: '),
                            pw.TextSpan(
                              text: report.batchName ?? '-',
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                            ),
                            const pw.TextSpan(text: '  |  Mentor: '),
                            pw.TextSpan(
                              text: report.mentorName ?? '-',
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 10),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: pw.BoxDecoration(
                        color: badgeBg,
                        borderRadius: pw.BorderRadius.circular(4),
                        border: pw.Border.all(color: badgeBorder, width: 0.8),
                      ),
                      child: pw.Text(
                        badgeText,
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: badgeFg,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Scope: Whole Session',
                      style: pw.TextStyle(fontSize: 8.5, color: mutedText),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),

          // 4 KPI Cards
          pw.Row(
            children: [
              _kpiBox(
                'Total Classes Held',
                pw.Text(
                  '${report.totalClasses}',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: darkText,
                  ),
                ),
                borderLight,
                mutedText,
              ),
              pw.SizedBox(width: 8),
              _kpiBox(
                'Present (>= 30m)',
                pw.Text(
                  '${report.presentDays} (${report.presentPercent.toStringAsFixed(1)}%)',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: greenText,
                  ),
                ),
                borderLight,
                mutedText,
              ),
              pw.SizedBox(width: 8),
              _kpiBox(
                'Absent / Short (<30m)',
                pw.RichText(
                  text: pw.TextSpan(
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: redText,
                    ),
                    children: [
                      pw.TextSpan(text: '${report.absentDays} absent'),
                      if (report.shortDays > 0) ...[
                        const pw.TextSpan(text: '  |  '),
                        pw.TextSpan(
                          text: '${report.shortDays} short',
                          style: pw.TextStyle(color: amberText),
                        ),
                      ],
                    ],
                  ),
                ),
                borderLight,
                mutedText,
              ),
              pw.SizedBox(width: 8),
              _kpiBox(
                'Total Duration',
                pw.Text(
                  durationStr,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: darkText,
                  ),
                ),
                borderLight,
                mutedText,
              ),
            ],
          ),
          pw.SizedBox(height: 14),

          // 5-column Table matching web student-individual-attendance-report
          pw.Table(
            border: const pw.TableBorder(
              horizontalInside: pw.BorderSide(color: rowBorder, width: 0.7),
              bottom: pw.BorderSide(color: borderLight, width: 0.8),
            ),
            columnWidths: {
              0: const pw.FixedColumnWidth(24),
              1: const pw.FlexColumnWidth(2.3),
              2: const pw.FlexColumnWidth(1.8),
              3: const pw.FlexColumnWidth(3.5),
              4: const pw.FlexColumnWidth(1.5),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: thBg,
                  border: pw.Border(
                    bottom: pw.BorderSide(color: borderLight, width: 1),
                  ),
                ),
                children: [
                  _th('#', headerSub),
                  _th('Class Date', headerSub),
                  _th('Status', headerSub),
                  _th('Session Activity (Exact Join & Leave Log)', headerSub),
                  _th('Total Duration', headerSub, right: true),
                ],
              ),
              if (report.timeline.isEmpty)
                pw.TableRow(
                  children: [
                    pw.SizedBox(),
                    pw.SizedBox(),
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 16),
                      child: pw.Text(
                        'No class sessions recorded for this batch yet.',
                        style: pw.TextStyle(fontSize: 9.5, color: mutedText),
                      ),
                    ),
                    pw.SizedBox(),
                    pw.SizedBox(),
                  ],
                )
              else
                ...report.timeline.asMap().entries.map((entry) {
                  final idx = entry.key + 1;
                  final day = entry.value;

                  pw.Widget statusWidget;
                  if (day.suspected) {
                    statusWidget = pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Suspected',
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: amberText,
                          ),
                        ),
                        if (day.suspectedReason != null &&
                            day.suspectedReason!.isNotEmpty)
                          pw.Text(
                            day.suspectedReason!,
                            style: pw.TextStyle(
                              fontSize: 8,
                              color: amberDark,
                            ),
                          ),
                      ],
                    );
                  } else {
                    String sText;
                    PdfColor sColor;
                    switch (day.status) {
                      case 'present':
                        sText = 'Present';
                        sColor = greenText;
                        break;
                      case 'live':
                        sText = 'In Class (Live)';
                        sColor = blueText;
                        break;
                      case 'short':
                        sText = 'Short Stay (< 30m)';
                        sColor = amberText;
                        break;
                      default:
                        sText = 'Absent';
                        sColor = redText;
                    }
                    statusWidget = pw.Text(
                      sText,
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: sColor,
                      ),
                    );
                  }

                  final sessionLines = day.sessions.isEmpty
                      ? [
                          pw.Text(
                            'No class join recorded',
                            style: pw.TextStyle(fontSize: 8.5, color: faintText),
                          ),
                        ]
                      : day.sessions.map((s) {
                          final start = _fmtTime(s.joinedAt);
                          final end =
                              s.endedAt != null ? _fmtTime(s.endedAt) : 'In Class';
                          final dur = _fmtDuration(s.durationMinutes);
                          final autoSuffix = s.autoEnded ? ', Auto-ended' : '';
                          return pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 2),
                            child: pw.RichText(
                              text: pw.TextSpan(
                                style: pw.TextStyle(
                                  fontSize: 8.5,
                                  color: bodyText,
                                ),
                                children: [
                                  pw.TextSpan(text: '- $start - $end '),
                                  if (s.endedAt != null)
                                    pw.TextSpan(
                                      text: '($dur$autoSuffix)',
                                      style: pw.TextStyle(
                                        fontWeight: pw.FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList();

                  return pw.TableRow(
                    children: [
                      _td('$idx', bodyText),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              _fmtDateWithDay(day.date),
                              style: pw.TextStyle(
                                fontSize: 9,
                                fontWeight: pw.FontWeight.bold,
                                color: darkText,
                              ),
                            ),
                            if (day.nepaliDate != null &&
                                day.nepaliDate!.isNotEmpty)
                              pw.Text(
                                day.nepaliDate!,
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  color: brandOrange,
                                ),
                              ),
                          ],
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        child: statusWidget,
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: sessionLines,
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        child: pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            day.sessions.isNotEmpty
                                ? _fmtDuration(day.durationMinutes)
                                : '-',
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                              color: darkText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
            ],
          ),
          pw.SizedBox(height: 18),

          // Footer
          pw.Container(
            padding: const pw.EdgeInsets.only(top: 8),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                top: pw.BorderSide(color: borderLight, width: 0.8),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Text(
                    'Minimum 30 minutes per class required to count as Present. Minimum 80% attendance required for internship (intern-available courses only).',
                    style: pw.TextStyle(fontSize: 8, color: mutedText),
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Text(
                  'Code IT | Prithvi Path, Dharan',
                  style: pw.TextStyle(fontSize: 8, color: mutedText),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _kpiBox(
    String label,
    pw.Widget valueWidget,
    PdfColor border,
    PdfColor labelColor,
  ) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          borderRadius: pw.BorderRadius.circular(6),
          border: pw.Border.all(color: border),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label.toUpperCase(),
              style: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
                color: labelColor,
              ),
            ),
            pw.SizedBox(height: 3),
            valueWidget,
          ],
        ),
      ),
    );
  }

  static pw.Widget _th(String text, PdfColor color, {bool right = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Align(
        alignment: right ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        child: pw.Text(
          text.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 7.5,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  static pw.Widget _td(String text, PdfColor color) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 9, color: color),
      ),
    );
  }
}
