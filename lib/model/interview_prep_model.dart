class InterviewPrepSummary {
  InterviewPrepSummary({
    required this.totalTests,
    required this.totalClasses,
    required this.avgDuration,
    required this.questionsPerTest,
  });

  final int totalTests;
  final int totalClasses;
  final int avgDuration;
  final int questionsPerTest;

  factory InterviewPrepSummary.fromJson(Map<String, dynamic> json) {
    return InterviewPrepSummary(
      totalTests: int.tryParse(json['total_tests']?.toString() ?? '') ?? 0,
      totalClasses: int.tryParse(json['total_classes']?.toString() ?? '') ?? 0,
      avgDuration:
          double.tryParse(json['avg_duration']?.toString() ?? '')?.round() ?? 0,
      questionsPerTest:
          int.tryParse(json['questions_per_test']?.toString() ?? '') ?? 0,
    );
  }
}

class InterviewPrepBatch {
  InterviewPrepBatch({required this.id, required this.name});

  final int id;
  final String name;

  factory InterviewPrepBatch.fromJson(Map<String, dynamic> json) {
    return InterviewPrepBatch(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? 'Batch',
    );
  }
}

class InterviewPrepTest {
  InterviewPrepTest({
    required this.id,
    required this.title,
    this.description,
    this.batchName,
    this.batchId,
    required this.questionsCount,
    required this.durationMinutes,
    required this.fullMarks,
    required this.totalAttempts,
    this.createdAt,
  });

  final int id;
  final String title;
  final String? description;
  final String? batchName;
  final int? batchId;
  final int questionsCount;
  final int durationMinutes;
  final int fullMarks;
  final int totalAttempts;
  final String? createdAt;

  factory InterviewPrepTest.fromJson(Map<String, dynamic> json) {
    final cg = json['class_group'] is Map
        ? Map<String, dynamic>.from(json['class_group'] as Map)
        : null;
    final stats = json['stats'] is Map
        ? Map<String, dynamic>.from(json['stats'] as Map)
        : <String, dynamic>{};

    return InterviewPrepTest(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? 'Untitled Interview Preparation',
      description: json['description']?.toString(),
      batchId: int.tryParse(cg?['id']?.toString() ?? ''),
      batchName: cg?['name']?.toString(),
      questionsCount:
          int.tryParse(stats['questions']?.toString() ?? '') ?? 0,
      durationMinutes:
          int.tryParse(stats['duration_minutes']?.toString() ?? '') ?? 0,
      fullMarks:
          double.tryParse(stats['full_marks']?.toString() ?? '')?.round() ?? 0,
      totalAttempts:
          int.tryParse(stats['total_attempts']?.toString() ?? '') ?? 0,
      createdAt: json['created_at']?.toString(),
    );
  }
}

class InterviewPrepAnswer {
  InterviewPrepAnswer({
    required this.id,
    required this.ans,
    this.isCorrect = false,
    this.isSelected = false,
  });

  final int id;
  final String ans;
  final bool isCorrect;
  final bool isSelected;

  factory InterviewPrepAnswer.fromJson(Map<String, dynamic> json) {
    return InterviewPrepAnswer(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      ans: json['ans']?.toString() ?? '',
      isCorrect: json['is_correct'] == true,
      isSelected: json['is_selected'] == true,
    );
  }
}

class InterviewPrepQuestion {
  InterviewPrepQuestion({
    required this.id,
    required this.title,
    required this.marks,
    this.status,
    required this.answers,
  });

  final int id;
  final String title;
  final int marks;
  final String? status;
  final List<InterviewPrepAnswer> answers;

  factory InterviewPrepQuestion.fromJson(Map<String, dynamic> json) {
    final ansRaw = json['answers'];
    return InterviewPrepQuestion(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      marks: double.tryParse(json['marks']?.toString() ?? '')?.round() ?? 1,
      status: json['status']?.toString(),
      answers: ansRaw is List
          ? ansRaw
                .whereType<Map>()
                .map(
                  (e) => InterviewPrepAnswer.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : [],
    );
  }
}

class InterviewPrepAttemptSession {
  InterviewPrepAttemptSession({
    required this.examId,
    required this.examTitle,
    required this.durationMinutes,
    required this.durationSeconds,
    required this.attemptId,
    required this.questions,
  });

  final int examId;
  final String examTitle;
  final int durationMinutes;
  final int durationSeconds;
  final int attemptId;
  final List<InterviewPrepQuestion> questions;

  factory InterviewPrepAttemptSession.fromJson(Map<String, dynamic> json) {
    final exam = json['exam'] is Map
        ? Map<String, dynamic>.from(json['exam'] as Map)
        : <String, dynamic>{};
    final qRaw = json['questions'];

    return InterviewPrepAttemptSession(
      examId: int.tryParse(exam['id']?.toString() ?? '') ?? 0,
      examTitle: exam['title']?.toString() ?? 'Interview Preparation',
      durationMinutes: int.tryParse(exam['duration']?.toString() ?? '') ?? 15,
      durationSeconds:
          int.tryParse(exam['duration_seconds']?.toString() ?? '') ?? 900,
      attemptId: int.tryParse(json['attempt_id']?.toString() ?? '') ?? 0,
      questions: qRaw is List
          ? qRaw
                .whereType<Map>()
                .map(
                  (e) => InterviewPrepQuestion.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : [],
    );
  }
}

class InterviewPrepResult {
  InterviewPrepResult({
    required this.examId,
    required this.examTitle,
    required this.score,
    required this.totalMarks,
    required this.percentage,
    required this.timeTakenMinutes,
    required this.questions,
  });

  final int examId;
  final String examTitle;
  final double score;
  final double totalMarks;
  final double percentage;
  final int timeTakenMinutes;
  final List<InterviewPrepQuestion> questions;

  factory InterviewPrepResult.fromJson(Map<String, dynamic> json) {
    final exam = json['exam'] is Map
        ? Map<String, dynamic>.from(json['exam'] as Map)
        : <String, dynamic>{};
    final summary = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'] as Map)
        : <String, dynamic>{};
    final qRaw = json['questions'];

    return InterviewPrepResult(
      examId: int.tryParse(exam['id']?.toString() ?? '') ?? 0,
      examTitle: exam['title']?.toString() ?? 'Interview Preparation Result',
      score: double.tryParse(summary['score']?.toString() ?? '') ?? 0,
      totalMarks:
          double.tryParse(summary['total_marks']?.toString() ?? '') ?? 0,
      percentage:
          double.tryParse(summary['percentage']?.toString() ?? '') ?? 0,
      timeTakenMinutes:
          int.tryParse(summary['time_taken']?.toString() ?? '') ?? 0,
      questions: qRaw is List
          ? qRaw
                .whereType<Map>()
                .map(
                  (e) => InterviewPrepQuestion.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : [],
    );
  }
}

class InterviewPrepHistoryItem {
  InterviewPrepHistoryItem({
    required this.attemptId,
    required this.examId,
    required this.examTitle,
    required this.score,
    required this.totalMarks,
    required this.percentage,
    required this.timeTakenMinutes,
    required this.date,
  });

  final int attemptId;
  final int examId;
  final String examTitle;
  final double score;
  final double totalMarks;
  final String percentage;
  final int timeTakenMinutes;
  final String date;

  factory InterviewPrepHistoryItem.fromJson(Map<String, dynamic> json) {
    final exam = json['exam'] is Map
        ? Map<String, dynamic>.from(json['exam'] as Map)
        : <String, dynamic>{};
    return InterviewPrepHistoryItem(
      attemptId: int.tryParse(json['attempt_id']?.toString() ?? '') ?? 0,
      examId: int.tryParse(exam['id']?.toString() ?? '') ?? 0,
      examTitle: exam['title']?.toString() ?? 'Interview Preparation',
      score: double.tryParse(json['score']?.toString() ?? '') ?? 0,
      totalMarks: double.tryParse(json['total_marks']?.toString() ?? '') ?? 0,
      percentage: json['percentage']?.toString() ?? '0.0',
      timeTakenMinutes:
          int.tryParse(json['time_taken']?.toString() ?? '') ?? 0,
      date: json['date']?.toString() ?? '',
    );
  }
}
