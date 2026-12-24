import 'package:codeit/model/attendance_model.dart';
import 'package:codeit/utils/attendance_report_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AttendanceReportPdf.generate produces valid PDF bytes', () async {
    final report = AttendanceBatchSummary(
      classGroupId: 10,
      batchName: 'Batch 1',
      courseName: 'Flutter Development',
      mentorName: 'Sajal Shrestha',
      studentName: 'Test Student',
      studentEmail: 'student@example.com',
      internshipAvailable: true,
      qualified: true,
      totalClasses: 10,
      presentDays: 9,
      shortDays: 0,
      absentDays: 1,
      presentPercent: 90.0,
      absentPercent: 10.0,
      totalMinutes: 540,
      timeline: [
        AttendanceTimelineDay(
          date: '2026-12-20',
          status: 'present',
          present: true,
          durationMinutes: 60,
          autoEnded: false,
          suspected: false,
          sessions: [
            AttendanceReportSession(
              joinedAt: DateTime(2026, 12, 20, 8, 0),
              endedAt: DateTime(2026, 12, 20, 9, 0),
              durationMinutes: 60,
              autoEnded: false,
              suspected: false,
            ),
          ],
        ),
      ],
    );

    final bytes = await AttendanceReportPdf.generate(report);
    expect(bytes.length, greaterThan(500));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('AttendanceReportPdf.generate handles empty timeline and absent days', () async {
    final emptyReport = AttendanceBatchSummary(
      classGroupId: 11,
      batchName: 'Batch 2',
      courseName: 'Linux for Networking & Cyber Security',
      mentorName: 'Niraj Adhikari',
      studentName: 'Sajal Shrestha',
      studentEmail: 'sajal.np@gmail.com',
      internshipAvailable: false,
      qualified: null,
      totalClasses: 0,
      presentDays: 0,
      shortDays: 0,
      absentDays: 0,
      presentPercent: 0.0,
      absentPercent: 100.0,
      totalMinutes: 0,
      timeline: [],
    );

    final bytesEmpty = await AttendanceReportPdf.generate(emptyReport);
    expect(bytesEmpty.length, greaterThan(500));

    final multiDayReport = AttendanceBatchSummary(
      classGroupId: 12,
      batchName: 'Batch 3',
      courseName: 'MERN Stack',
      mentorName: 'Mentor',
      studentName: 'Student',
      studentEmail: 's@example.com',
      internshipAvailable: true,
      qualified: false,
      totalClasses: 30,
      presentDays: 10,
      shortDays: 5,
      absentDays: 15,
      presentPercent: 33.3,
      absentPercent: 66.7,
      totalMinutes: 600,
      timeline: List.generate(30, (i) {
        return AttendanceTimelineDay(
          date: '2026-12-${(i % 28 + 1).toString().padLeft(2, '0')}',
          nepaliDate: 'Poush ${(i % 28 + 1).toString().padLeft(2, '0')}, 2083 BS',
          status: i.isEven ? 'absent' : 'present',
          present: i.isOdd,
          durationMinutes: i.isOdd ? 60 : 0,
          autoEnded: false,
          suspected: false,
          sessions: i.isOdd
              ? [
                  AttendanceReportSession(
                    joinedAt: DateTime(2026, 12, 1, 8, 0),
                    endedAt: DateTime(2026, 12, 1, 9, 0),
                    durationMinutes: 60,
                    autoEnded: false,
                    suspected: false,
                  ),
                ]
              : [],
        );
      }),
    );

    final bytesMulti = await AttendanceReportPdf.generate(multiDayReport);
    expect(bytesMulti.length, greaterThan(500));
  });
}
