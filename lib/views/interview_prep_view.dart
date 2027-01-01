import 'dart:async';

import 'package:codeit/controller/interview_prep_controller.dart';
import 'package:codeit/model/interview_prep_model.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

String _stripHtml(String input) {
  return input
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

class InterviewPrepView extends StatelessWidget {
  const InterviewPrepView({super.key});

  Future<void> _startExam(
    BuildContext context,
    InterviewPrepController controller,
    InterviewPrepTest test,
  ) async {
    Loader.show(context);
    final session = await controller.startExam(test.id);
    Loader.hide();
    if (session == null) return;
    if (session.questions.isEmpty) {
      CustomDialogs.warning(
        title: 'No Questions',
        message: 'This interview preparation has no questions yet.',
      );
      return;
    }
    Get.to(() => InterviewExamView(session: session, controller: controller));
  }

  Future<void> _openResult(
    BuildContext context,
    InterviewPrepController controller,
    int examId,
    int attemptId,
  ) async {
    Loader.show(context);
    final result = await controller.fetchResult(
      examId: examId,
      attemptId: attemptId,
    );
    Loader.hide();
    if (result == null) {
      CustomDialogs.quickError(message: 'Could not load result.');
      return;
    }
    Get.to(() => InterviewResultView(result: result));
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<InterviewPrepController>()
        ? Get.find<InterviewPrepController>()
        : Get.put(InterviewPrepController());

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Interview Preparation',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColor.darkNavy,
        elevation: 0,
      ),
      body: RefreshIndicator(
        color: AppColor.primaryOrange,
        onRefresh: controller.fetchAll,
        child: Obx(() {
          if (controller.isLoading.value && controller.tests.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.primaryOrange),
            );
          }

          final summary = controller.summary.value;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Hero Header
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E293B),
                      AppColor.primaryOrange,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        'Technical Assessments',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Interview Preparation',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Practice timed MCQ assessments for your enrolled batches and review detailed solutions.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.84),
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // KPI Grid
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: 76,
                ),
                children: [
                  _kpiCard(
                    icon: Icons.quiz_rounded,
                    color: AppColor.primaryOrange,
                    label: 'Available Tests',
                    value: '${summary?.totalTests ?? controller.tests.length}',
                  ),
                  _kpiCard(
                    icon: Icons.layers_rounded,
                    color: const Color(0xFF0284C7),
                    label: 'Batches',
                    value:
                        '${summary?.totalClasses ?? controller.batches.length}',
                  ),
                  _kpiCard(
                    icon: Icons.timer_rounded,
                    color: const Color(0xFFD97706),
                    label: 'Avg Duration',
                    value: '${summary?.avgDuration ?? 0}m',
                  ),
                  _kpiCard(
                    icon: Icons.help_outline_rounded,
                    color: AppColor.successGreen,
                    label: 'Avg Questions',
                    value: '${summary?.questionsPerTest ?? 0}',
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Batch Filter Chips
              if (controller.batches.isNotEmpty) ...[
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _filterChip(
                        label: 'All Batches',
                        selected: controller.selectedBatchId.value == null,
                        onTap: () => controller.filterByBatch(null),
                      ),
                      ...controller.batches.map(
                        (b) => _filterChip(
                          label: b.name,
                          selected: controller.selectedBatchId.value == b.id,
                          onTap: () => controller.filterByBatch(b.id),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Available Tests
              const Text(
                'Available Interview Preparations',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColor.darkNavy,
                ),
              ),
              const SizedBox(height: 10),
              if (controller.tests.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: const Text(
                    'No interview preparations available for your batches yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                )
              else
                ...controller.tests.map(
                  (test) => _TestCard(
                    test: test,
                    onStart: () => _startExam(context, controller, test),
                  ),
                ),

              // History
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Attempts',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColor.darkNavy,
                    ),
                  ),
                  Text(
                    '${controller.history.length} completed',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (controller.history.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: const Text(
                    'No completed attempts yet.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColor.subtitleColor,
                    ),
                  ),
                )
              else
                ...controller.history.map(
                  (item) => _HistoryCard(
                    item: item,
                    onViewResult: () => _openResult(
                      context,
                      controller,
                      item.examId,
                      item.attemptId,
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColor.darkNavy,
          ),
        ),
        selected: selected,
        selectedColor: AppColor.primaryOrange,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected ? AppColor.primaryOrange : AppColor.borderColor,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }

  Widget _kpiCard({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColor.subtitleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColor.darkNavy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TestCard extends StatelessWidget {
  const _TestCard({required this.test, required this.onStart});

  final InterviewPrepTest test;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  test.title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColor.darkNavy,
                  ),
                ),
              ),
              if (test.batchName != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primaryOrangeLight,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    test.batchName!,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primaryOrange,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (test.description != null && test.description!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _stripHtml(test.description!),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColor.subtitleColor,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                '${test.questionsCount} Questions',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColor.darkNavy,
                ),
              ),
              Text(
                '${test.durationMinutes} mins',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColor.subtitleColor,
                ),
              ),
              Text(
                '${test.fullMarks} Marks',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColor.subtitleColor,
                ),
              ),
              Text(
                '${test.totalAttempts} Attempts',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColor.subtitleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton.icon(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text(
                'Start Preparation',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.item, required this.onViewResult});

  final InterviewPrepHistoryItem item;
  final VoidCallback onViewResult;

  @override
  Widget build(BuildContext context) {
    final pct = double.tryParse(item.percentage) ?? 0;
    final passed = pct >= 50;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.examTitle,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkNavy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.date} · Score: ${item.score.toStringAsFixed(0)}/${item.totalMarks.toStringAsFixed(0)} (${item.percentage}%)',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: passed ? AppColor.successGreen : AppColor.errorRed,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onViewResult,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColor.primaryOrange,
              side: BorderSide(
                color: AppColor.primaryOrange.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Result',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class InterviewExamView extends StatefulWidget {
  const InterviewExamView({
    super.key,
    required this.session,
    required this.controller,
  });

  final InterviewPrepAttemptSession session;
  final InterviewPrepController controller;

  @override
  State<InterviewExamView> createState() => _InterviewExamViewState();
}

class _InterviewExamViewState extends State<InterviewExamView> {
  int _currentIndex = 0;
  final Map<int, int> _selectedAnswers = {};
  late int _remainingSeconds;
  late int _elapsedSeconds;
  Timer? _timer;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.session.durationSeconds > 0
        ? widget.session.durationSeconds
        : widget.session.durationMinutes * 60;
    _elapsedSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds++;
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        }
      });
      if (_remainingSeconds <= 0 && !_submitted) {
        _submit(auto: true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTimer(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _submit({bool auto = false}) async {
    if (_submitted) return;
    if (!auto) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Submit Assessment?',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Text(
            'You answered ${_selectedAnswers.length} of ${widget.session.questions.length} questions.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Review'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryOrange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Submit'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    _submitted = true;
    _timer?.cancel();
    if (!mounted) return;
    Loader.show(context);
    final attemptId = await widget.controller.submitExam(
      examId: widget.session.examId,
      answers: _selectedAnswers,
      timeTakenSeconds: _elapsedSeconds,
    );
    if (attemptId == null) {
      Loader.hide();
      _submitted = false;
      return;
    }
    final result = await widget.controller.fetchResult(
      examId: widget.session.examId,
      attemptId: attemptId,
    );
    Loader.hide();
    if (result != null && mounted) {
      Get.off(() => InterviewResultView(result: result));
    } else if (mounted) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.session.questions;
    final q = questions[_currentIndex];
    final selectedAnsId = _selectedAnswers[q.id];

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: Text(
          widget.session.examTitle,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColor.darkNavy,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: _remainingSeconds < 60
                  ? const Color(0xFFFEF2F2)
                  : AppColor.primaryOrangeLight,
              borderRadius: BorderRadius.circular(99),
            ),
            alignment: Alignment.center,
            child: Text(
              _formatTimer(_remainingSeconds),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: _remainingSeconds < 60
                    ? AppColor.errorRed
                    : AppColor.primaryOrange,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentIndex + 1) / questions.length,
            minHeight: 4,
            backgroundColor: AppColor.borderColor,
            valueColor: const AlwaysStoppedAnimation(AppColor.primaryOrange),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${_currentIndex + 1} of ${questions.length}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColor.subtitleColor,
                      ),
                    ),
                    Text(
                      '${q.marks} ${q.marks == 1 ? 'mark' : 'marks'}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColor.primaryOrange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.borderColor),
                  ),
                  child: Text(
                    _stripHtml(q.title),
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppColor.darkNavy,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ...q.answers.map((ans) {
                  final isSelected = selectedAnsId == ans.id;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedAnswers[q.id] = ans.id;
                      });
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColor.primaryOrangeLight
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColor.primaryOrange
                              : AppColor.borderColor,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? AppColor.primaryOrange
                                : AppColor.subtitleColor,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _stripHtml(ans.ans),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: AppColor.darkNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColor.borderColor)),
              ),
              child: Row(
                children: [
                  if (_currentIndex > 0) ...[
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () => setState(() => _currentIndex--),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColor.darkNavy,
                            side: const BorderSide(color: AppColor.borderColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Previous'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _currentIndex < questions.length - 1
                            ? () => setState(() => _currentIndex++)
                            : () => _submit(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryOrange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _currentIndex < questions.length - 1
                              ? 'Next'
                              : 'Submit Test',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InterviewResultView extends StatelessWidget {
  const InterviewResultView({super.key, required this.result});

  final InterviewPrepResult result;

  @override
  Widget build(BuildContext context) {
    final passed = result.percentage >= 50;

    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Assessment Result',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColor.darkNavy,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColor.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.examTitle,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColor.darkNavy,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _stat(
                      'Score',
                      '${result.score.toStringAsFixed(0)}/${result.totalMarks.toStringAsFixed(0)}',
                      AppColor.darkNavy,
                    ),
                    _stat(
                      'Percentage',
                      '${result.percentage.toStringAsFixed(1)}%',
                      passed ? AppColor.successGreen : AppColor.errorRed,
                    ),
                    _stat(
                      'Time Taken',
                      '${result.timeTakenMinutes}m',
                      AppColor.primaryOrange,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Question Review',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColor.darkNavy,
            ),
          ),
          const SizedBox(height: 10),
          ...result.questions.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final q = entry.value;
            final isCorrect = q.status == 'correct';
            final isUnanswered = q.status == 'not_answered';
            final statusFg = isCorrect
                ? const Color(0xFF065F46)
                : isUnanswered
                    ? const Color(0xFF92400E)
                    : const Color(0xFF991B1B);
            final statusBg = isCorrect
                ? const Color(0xFFECFDF5)
                : isUnanswered
                    ? const Color(0xFFFFFBEB)
                    : const Color(0xFFFEF2F2);
            final statusText = isCorrect
                ? 'Correct'
                : isUnanswered
                    ? 'Not Answered'
                    : 'Incorrect';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColor.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Q$idx. ${_stripHtml(q.title)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColor.darkNavy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: statusFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...q.answers.map((a) {
                    Color border = AppColor.borderColor;
                    Color bg = Colors.white;
                    if (a.isCorrect) {
                      border = AppColor.successGreen;
                      bg = const Color(0xFFECFDF5);
                    } else if (a.isSelected && !a.isCorrect) {
                      border = AppColor.errorRed;
                      bg = const Color(0xFFFEF2F2);
                    }
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            a.isCorrect
                                ? Icons.check_circle_rounded
                                : a.isSelected
                                    ? Icons.cancel_rounded
                                    : Icons.circle_outlined,
                            size: 16,
                            color: a.isCorrect
                                ? AppColor.successGreen
                                : a.isSelected
                                    ? AppColor.errorRed
                                    : AppColor.subtitleColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _stripHtml(a.ans),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColor.darkNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _stat(String label, String val, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            val,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColor.subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}
