import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/mock_test/application/mock_test_controller.dart';
import 'package:rikipath_mobile/features/mock_test/application/mock_test_library_controller.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_v2.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_display_title.dart';
import 'package:rikipath_mobile/features/mock_test/presentation/widgets/mock_test_review_sheets.dart';

class MockTestResultScreen extends ConsumerWidget {
  const MockTestResultScreen({required this.testId, super.key});

  final String testId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(mockTestControllerProvider);
    final expectedTestId = int.tryParse(testId);
    final canPopRoute =
        GoRouter.maybeOf(context)?.canPop() ?? Navigator.of(context).canPop();
    return PopScope(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          popOrGo(context, AppRoutes.practice);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.learnerBackground,
        appBar: AppBar(
          title: Text(context.l10n.mockResultTitle),
          leading: IconButton(
            onPressed: () => popOrGo(context, AppRoutes.practice),
            icon: const Icon(Icons.close),
          ),
        ),
      body: flow.when(
        loading: () =>
            RikiFullScreenLoader(title: context.l10n.mockLoadingTitle),
        error: (_, _) => RikiErrorState(
          title: context.l10n.mockLoadFailed,
          message: context.l10n.checkConnectionRetry,
          actionLabel: context.l10n.retry,
          onAction: ref.read(mockTestControllerProvider.notifier).retryCatalog,
        ),
        data: (state) {
          final result = state.result;
          if (result == null || result.mockTestId != expectedTestId) {
            return RikiEmptyState(
              icon: Icons.assignment_outlined,
              title: context.l10n.mockResultTitle,
              message: context.l10n.mockResultUnavailable,
              actionLabel: context.l10n.backToPractice,
              onAction: () => popOrGo(context, AppRoutes.practice),
            );
          }
          final test = state.selectedTest;
          return ListView(
            key: const ValueKey<String>('mock_test_result_view'),
            padding: const EdgeInsets.all(AppSpacing.space4),
            children: [
              RikiCard(
                backgroundColor: AppColors.cardWarmWhite,
                borderColor: AppColors.borderSubtlePink,
                boxShadow: AppShadows.sakuraSubtle,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.successBackground,
                          foregroundColor: AppColors.success,
                          child: Icon(Icons.emoji_events_outlined, size: 32),
                        ),
                        const SizedBox(width: AppSpacing.space3),
                        const SakuraMascot(
                          pose: SakuraMascotPose.celebrating,
                          size: 76,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    Text(
                      '${result.totalScore.round()}%',
                      key: const ValueKey<String>('mock_backend_total_score'),
                      style: AppTypography.heroTitle.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                    Text(
                      context.l10n.mockCorrectCount(
                        result.correctCount,
                        result.totalCount,
                      ),
                      style: AppTypography.cardTitle,
                    ),
                    if (test != null) ...[
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        '${mockTestDisplayTitle(test.title, japanese: Localizations.localeOf(context).languageCode == 'ja')} • ${test.jlptLevelName}',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.learnerTextSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      context.l10n.mockBackendResultNotice,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              RikiCard(
                backgroundColor: AppColors.cardWarmWhite,
                borderColor: AppColors.borderSubtlePink,
                boxShadow: AppShadows.sakuraSubtle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.sectionBreakdown,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    for (final section in result.sections)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.space2,
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Text(section.sectionTitle)),
                            Text(
                              context.l10n.mockSectionResult(
                                section.correctCount,
                                section.totalCount,
                                section.score.round(),
                              ),
                              style: AppTypography.cardTitle,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (state.actionIssue != null) ...[
                const SizedBox(height: AppSpacing.space3),
                _ResultActionError(
                  issue: state.actionIssue!,
                  onRetry: ref
                      .read(mockTestControllerProvider.notifier)
                      .loadResult,
                ),
              ],
              const SizedBox(height: AppSpacing.space4),
              RikiPrimaryButton(
                key: const ValueKey<String>('mock_detailed_review_button'),
                label: context.l10n.detailedReview,
                trailingIcon: Icons.arrow_forward,
                onPressed: () =>
                    context.push(AppRoutes.mockTestDetailedReview(testId)),
              ),
              if (result.wrongQuestionIds.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space2),
                RikiSecondaryButton(
                  key: const ValueKey<String>(
                    'mock_result_wrong_questions_button',
                  ),
                  label: 'Ôn lại ${result.wrongQuestionIds.length} câu làm sai',
                  leadingIcon: Icons.quiz_outlined,
                  onPressed: () => showMockTestWrongQuestionsSheet(
                    context,
                    ref,
                    practiceTestId: result.mockTestId,
                    title: test?.title,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.space2),
              RikiSecondaryButton(
                key: const ValueKey<String>('mock_test_retake_button'),
                label: context.l10n.retakeMockTest,
                leadingIcon: Icons.replay,
                onPressed: () {
                  ref.read(mockTestControllerProvider.notifier).prepareRetake();
                  context.pushReplacement(AppRoutes.mockTest(testId));
                },
              ),
              const SizedBox(height: AppSpacing.space2),
              RikiSecondaryButton(
                label: context.l10n.backToPractice,
                onPressed: () => popOrGo(context, AppRoutes.practice),
              ),
            ],
          );
        },
      ),
    ),
    );
  }
}

class MockTestDetailedReviewScreen extends ConsumerStatefulWidget {
  const MockTestDetailedReviewScreen({required this.testId, super.key});

  final String testId;

  @override
  ConsumerState<MockTestDetailedReviewScreen> createState() =>
      _MockTestDetailedReviewScreenState();
}

class _MockTestDetailedReviewScreenState
    extends ConsumerState<MockTestDetailedReviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(mockTestControllerProvider.notifier).loadDetailedResult();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(mockTestControllerProvider);
    final expectedTestId = int.tryParse(widget.testId);
    final fallbackRoute = AppRoutes.mockTestResult(widget.testId);
    final canPopRoute =
        GoRouter.maybeOf(context)?.canPop() ?? Navigator.of(context).canPop();
    return PopScope(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          popOrGo(context, fallbackRoute);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.learnerBackground,
        appBar: AppBar(
          title: Text(context.l10n.detailedReview),
          leading: IconButton(
            onPressed: () => popOrGo(context, fallbackRoute),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
      body: flow.when(
        loading: () =>
            RikiFullScreenLoader(title: context.l10n.mockLoadingTitle),
        error: (_, _) => RikiErrorState(
          title: context.l10n.mockLoadFailed,
          message: context.l10n.checkConnectionRetry,
          actionLabel: context.l10n.retry,
          onAction: ref.read(mockTestControllerProvider.notifier).retryCatalog,
        ),
        data: (state) {
          if (state.isDetailedLoading) {
            return RikiFullScreenLoader(title: context.l10n.mockLoadingTitle);
          }
          final detailed = state.detailedResult;
          if (detailed == null || detailed.mockTestId != expectedTestId) {
            if (state.actionIssue != null) {
              return _ResultActionError(
                issue: state.actionIssue!,
                onRetry: ref
                    .read(mockTestControllerProvider.notifier)
                    .loadDetailedResult,
              );
            }
            return RikiEmptyState(
              icon: Icons.fact_check_outlined,
              title: context.l10n.detailedReview,
              message: context.l10n.mockResultUnavailable,
            );
          }
          return ListView.separated(
            key: const ValueKey<String>('mock_detailed_review_view'),
            padding: const EdgeInsets.all(AppSpacing.space4),
            itemCount: detailed.questions.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.space3),
            itemBuilder: (context, index) => _ReviewQuestionCard(
              index: index,
              question: detailed.questions[index],
            ),
          );
        },
      ),
    ),
    );
  }
}

class _ReviewQuestionCard extends ConsumerStatefulWidget {
  const _ReviewQuestionCard({required this.index, required this.question});

  final int index;
  final LiveMockTestQuestionReview question;

  @override
  ConsumerState<_ReviewQuestionCard> createState() =>
      _ReviewQuestionCardState();
}

class _ReviewQuestionCardState extends ConsumerState<_ReviewQuestionCard> {
  MockQuestionAiExplanation? _aiExplanation;
  bool _loadingAi = false;
  String? _aiError;

  Future<void> _requestAiExplanation() async {
    if (_loadingAi || _aiExplanation != null) return;
    setState(() {
      _loadingAi = true;
      _aiError = null;
    });
    try {
      final result = await ref
          .read(mockTestControllerProvider.notifier)
          .explainQuestion(widget.question.questionId);
      if (!mounted) return;
      setState(() {
        _loadingAi = false;
        _aiExplanation = result;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingAi = false;
        _aiError = 'Không tải được giải thích chi tiết lúc này.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    final supportsV2Ai = ref.watch(mockTestV2RepositoryProvider) != null;
    final isMultiple =
        question.questionType.toLowerCase() == 'multiplechoice';
    final isStructured = question.questionType.toLowerCase() == 'ordering' ||
        question.questionType.toLowerCase() == 'sentenceordering' ||
        question.questionType.toLowerCase() == 'fillblank' ||
        question.questionType.toLowerCase() == 'shortanswer';

    String selectedText;
    String correctText;

    if (isMultiple) {
      final selectedIds = (question.response is List)
          ? List<dynamic>.from(question.response as List)
          : (question.selectedOptionId != null ? [question.selectedOptionId] : []);
      final selectedOps = question.options.where((o) => selectedIds.contains(o.id));
      selectedText = selectedOps.isEmpty
          ? context.l10n.notAnswered
          : selectedOps.map((o) => o.text).join(', ');

      final correctOps = question.options.where((o) => o.isCorrect);
      correctText = correctOps.isEmpty
          ? context.l10n.mockAnswerUnavailable
          : correctOps.map((o) => o.text).join(', ');
    } else if (isStructured) {
      if (question.response is List) {
        selectedText = (question.response as List).join(' -> ');
      } else {
        selectedText = question.response?.toString() ?? context.l10n.notAnswered;
      }
      if (question.answerKey is List) {
        correctText = (question.answerKey as List).join(' -> ');
      } else {
        correctText = question.answerKey?.toString() ?? context.l10n.mockAnswerUnavailable;
      }
    } else {
      final selected = question.options
          .where((option) => option.id == question.selectedOptionId)
          .firstOrNull;
      final correct = question.options
          .where((option) => option.isCorrect)
          .firstOrNull;
      selectedText = selected?.text ?? context.l10n.notAnswered;
      correctText = correct?.text ?? context.l10n.mockAnswerUnavailable;
    }

    return RikiCard(
      borderColor: question.isCorrect
          ? AppColors.successBorder
          : AppColors.errorBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.questionNumber(widget.index + 1),
            style: AppTypography.badgeText.copyWith(
              color: question.isCorrect
                  ? AppColors.success
                  : AppColors.errorText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(question.questionText, style: AppTypography.cardTitle),
          const SizedBox(height: AppSpacing.space3),
          Text(context.l10n.selectedAnswer(selectedText)),
          Text(context.l10n.correctAnswer(correctText)),
          if (question.explanation?.trim().isNotEmpty == true) ...[
            const SizedBox(height: AppSpacing.space2),
            Text(
              question.explanation!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.learnerTextSecondary,
              ),
            ),
          ],
          if (supportsV2Ai) ...[
            const SizedBox(height: AppSpacing.space2),
            if (_aiExplanation == null)
              OutlinedButton.icon(
                key: ValueKey<String>('mock_ai_explain_${question.questionId}'),
                onPressed: _loadingAi ? null : _requestAiExplanation,
                icon: _loadingAi
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome_outlined, size: 16),
                label: Text(_loadingAi ? 'Đang phân tích...' : 'Giải thích chi tiết'),
              )
            else ...[
              Container(
                key: ValueKey<String>(
                  'mock_ai_explanation_box_${question.questionId}',
                ),
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.space3),
                decoration: BoxDecoration(
                  color: AppColors.brandTint,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  border: Border.all(color: AppColors.brandBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _aiExplanation!.explanation,
                      style: AppTypography.bodySmall,
                    ),
                    for (final opt in _aiExplanation!.options) ...[
                      const SizedBox(height: 4),
                      Text(
                        '• ${opt.isCorrect ? "✓" : "✕"} ${opt.reason}',
                        style: AppTypography.caption,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (_aiError != null) ...[
              const SizedBox(height: 4),
              Text(
                _aiError!,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ResultActionError extends StatelessWidget {
  const _ResultActionError({required this.issue, required this.onRetry});

  final MockTestActionIssue issue;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = switch (issue) {
      MockTestActionIssue.expired => context.l10n.mockExpired,
      MockTestActionIssue.alreadyCompleted => context.l10n.mockAlreadyCompleted,
      MockTestActionIssue.networkUncertain => context.l10n.mockNetworkUncertain,
      MockTestActionIssue.conflict => context.l10n.mockAttemptConflict,
      MockTestActionIssue.notFound => context.l10n.mockTestUnavailable,
      MockTestActionIssue.validation => context.l10n.mockValidationFailed,
      MockTestActionIssue.unknown => context.l10n.mockSubmitFailed,
    };
    return RikiErrorState(
      key: ValueKey<String>('mock_result_error_${issue.name}'),
      title: context.l10n.mockActionFailed,
      message: message,
      actionLabel: context.l10n.retry,
      onAction: onRetry,
    );
  }
}
