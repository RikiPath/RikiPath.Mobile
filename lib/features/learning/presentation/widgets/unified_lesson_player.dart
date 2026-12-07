import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/media_url_resolver.dart';
import 'package:rikipath_mobile/core/widgets/riki_audio_player.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/home_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/lesson_controller.dart';
import 'package:rikipath_mobile/features/learning/application/lesson_practice_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson_practice.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson_repository.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/lesson_shared_widgets.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/lesson_srs_suggestions_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

enum _UnifiedLessonStep { intro, knowledge, quiz, result }

enum _StudyPageKind { mediaAndReading, vocabulary, kanji, grammar }

class _StudyPage {
  const _StudyPage({
    required this.kind,
    required this.title,
    this.vocabItems = const <int>[],
    this.kanjiItems = const <int>[],
    this.grammarItems = const <int>[],
  });

  final _StudyPageKind kind;
  final String title;
  final List<int> vocabItems;
  final List<int> kanjiItems;
  final List<int> grammarItems;
}

/// Unified linear Lesson Player synchronized with Web `LessonPlayer.jsx`:
/// Mở bài -> Học kiến thức -> Kiểm tra nhanh -> Xem kết quả & Hoàn thành -> Bài tiếp theo.
class UnifiedLessonPlayerView extends ConsumerStatefulWidget {
  const UnifiedLessonPlayerView({
    required this.lesson,
    required this.sourceMode,
    required this.stageId,
    required this.onToggleVocabularyBookmark,
    required this.onToggleKanjiBookmark,
    required this.onToggleGrammarBookmark,
    required this.videoController,
    required this.onInitializeVideo,
    required this.onToggleVideoPlayback,
    super.key,
  });

  final Lesson lesson;
  final String? sourceMode;
  final int? stageId;
  final ValueChanged<int> onToggleVocabularyBookmark;
  final ValueChanged<int> onToggleKanjiBookmark;
  final ValueChanged<int> onToggleGrammarBookmark;
  final VideoPlayerController? videoController;
  final Future<void> Function() onInitializeVideo;
  final Future<void> Function() onToggleVideoPlayback;

  @override
  ConsumerState<UnifiedLessonPlayerView> createState() =>
      _UnifiedLessonPlayerViewState();
}

class _UnifiedLessonPlayerViewState
    extends ConsumerState<UnifiedLessonPlayerView> {
  _UnifiedLessonStep _step = _UnifiedLessonStep.intro;
  int _knowledgePageIndex = 0;
  bool _transcriptExpanded = false;
  bool _interacted = false;
  bool _completingKnowledge = false;
  String? _knowledgeError;
  int? _savedResumePage;

  // Practice quiz state
  bool _loadingExercises = true;
  List<LessonPracticeExercise> _exercises = const <LessonPracticeExercise>[];
  LessonPracticeAttempt? _attempt;
  bool _startingQuiz = false;
  bool _submittingQuiz = false;
  int _questionIndex = 0;
  final Map<int, int> _selectedOptions = <int, int>{};
  final Map<int, String> _textAnswers = <int, String>{};
  String? _quizError;
  LessonPracticeResult? _quizResult;

  late final List<_StudyPage> _studyPages = _buildStudyPages(widget.lesson);

  String _resumePrefKey() {
    final userId = ref.read(authenticatedUserIdProvider) ?? 0;
    return 'lesson_resume_${userId}_${widget.lesson.lessonIdSafe}';
  }

  @override
  void initState() {
    super.initState();
    unawaited(_restoreSavedProgress());
    unawaited(_loadExercises());
  }

  Future<void> _restoreSavedProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPage = prefs.getInt(_resumePrefKey());
      if (!mounted) return;
      if (widget.lesson.progress.isCompleted) {
        setState(() {
          _step = _UnifiedLessonStep.result;
        });
        return;
      }
      if (savedPage != null &&
          savedPage >= 0 &&
          savedPage < _studyPages.length) {
        setState(() {
          _savedResumePage = savedPage;
          _knowledgePageIndex = savedPage;
          _step = _UnifiedLessonStep.knowledge;
        });
        _recordInteractionOnce();
      }
    } catch (_) {}
  }

  Future<void> _saveResumePage(int index) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_resumePrefKey(), index);
    } catch (_) {}
  }

  Future<void> _loadExercises() async {
    final remoteId = widget.lesson.remoteLessonId;
    if (remoteId == null) {
      if (mounted) setState(() => _loadingExercises = false);
      return;
    }
    try {
      final repo = ref.read(lessonPracticeRepositoryProvider);
      List<LessonPracticeExercise> items;
      if (widget.sourceMode == 'roadmap' &&
          repo is CheckpointPracticeRepository) {
        items = await (repo as CheckpointPracticeRepository)
            .loadForAssessmentRoadmapLesson(remoteId);
      } else if (repo is LessonPracticeV2Repository) {
        items = await (repo as LessonPracticeV2Repository).loadForLessonV2(
          remoteId,
        );
      } else {
        items = await repo.loadForLesson(remoteId);
      }
      if (!mounted) return;
      setState(() {
        _exercises = items;
        _loadingExercises = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingExercises = false;
      });
    }
  }

  void _recordInteractionOnce() {
    if (_interacted) return;
    _interacted = true;
    final remoteId = widget.lesson.remoteLessonId;
    if (remoteId == null) return;
    final repo = ref.read(lessonRepositoryProvider);
    if (repo is LessonUnifiedSyncRepository) {
      unawaited(
        (repo as LessonUnifiedSyncRepository)
            .recordInteraction(remoteId)
            .catchError((_) {}),
      );
    }
  }

  static List<_StudyPage> _buildStudyPages(Lesson lesson) {
    final pages = <_StudyPage>[];
    final hasMediaOrReading =
        lesson.audioUrl != null ||
        lesson.imageUrl != null ||
        lesson.mediaSource.type != LessonMediaSourceType.none ||
        lesson.attachmentUrl != null ||
        lesson.objective.trim().isNotEmpty;
    if (hasMediaOrReading ||
        (lesson.vocabulary.isEmpty &&
            lesson.kanji.isEmpty &&
            lesson.relatedGrammar.isEmpty)) {
      pages.add(
        const _StudyPage(
          kind: _StudyPageKind.mediaAndReading,
          title: 'Nội dung trọng tâm',
        ),
      );
    }

    for (var i = 0; i < lesson.vocabulary.length; i += 5) {
      final end = (i + 5).clamp(0, lesson.vocabulary.length);
      pages.add(
        _StudyPage(
          kind: _StudyPageKind.vocabulary,
          title: 'Từ vựng (${i + 1}–$end/${lesson.vocabulary.length})',
          vocabItems: [for (var j = i; j < end; j++) j],
        ),
      );
    }

    for (var i = 0; i < lesson.kanji.length; i += 5) {
      final end = (i + 5).clamp(0, lesson.kanji.length);
      pages.add(
        _StudyPage(
          kind: _StudyPageKind.kanji,
          title: 'Hán tự (${i + 1}–$end/${lesson.kanji.length})',
          kanjiItems: [for (var j = i; j < end; j++) j],
        ),
      );
    }

    for (var i = 0; i < lesson.relatedGrammar.length; i += 3) {
      final end = (i + 3).clamp(0, lesson.relatedGrammar.length);
      pages.add(
        _StudyPage(
          kind: _StudyPageKind.grammar,
          title: 'Ngữ pháp (${i + 1}–$end/${lesson.relatedGrammar.length})',
          grammarItems: [for (var j = i; j < end; j++) j],
        ),
      );
    }

    return pages;
  }

  void _enterKnowledge({int startPage = 0}) {
    final clamped = _studyPages.isEmpty
        ? 0
        : startPage.clamp(0, _studyPages.length - 1);
    setState(() {
      _step = _UnifiedLessonStep.knowledge;
      _knowledgePageIndex = clamped;
      _knowledgeError = null;
    });
    _recordInteractionOnce();
    unawaited(_saveResumePage(clamped));
  }

  Future<void> _goPrevious() async {
    switch (_step) {
      case _UnifiedLessonStep.intro:
        return;
      case _UnifiedLessonStep.knowledge:
        if (_knowledgePageIndex > 0) {
          final prev = _knowledgePageIndex - 1;
          setState(() => _knowledgePageIndex = prev);
          unawaited(_saveResumePage(prev));
        } else {
          setState(() => _step = _UnifiedLessonStep.intro);
        }
      case _UnifiedLessonStep.quiz:
        if (_questionIndex > 0) {
          setState(() => _questionIndex--);
        } else {
          setState(() {
            _step = _UnifiedLessonStep.knowledge;
            _knowledgePageIndex =
                (_studyPages.length - 1).clamp(0, _studyPages.length);
          });
        }
      case _UnifiedLessonStep.result:
        if (_studyPages.isNotEmpty) {
          _enterKnowledge(startPage: 0);
        } else {
          setState(() => _step = _UnifiedLessonStep.intro);
        }
    }
  }

  Future<void> _goNext() async {
    switch (_step) {
      case _UnifiedLessonStep.intro:
        _enterKnowledge(startPage: _savedResumePage ?? 0);
      case _UnifiedLessonStep.knowledge:
        if (_knowledgePageIndex + 1 < _studyPages.length) {
          final next = _knowledgePageIndex + 1;
          setState(() => _knowledgePageIndex = next);
          unawaited(_saveResumePage(next));
        } else {
          await _finishKnowledgeStep();
        }
      case _UnifiedLessonStep.quiz:
        final attempt = _attempt;
        if (attempt == null) {
          await _startQuickCheck();
          return;
        }
        if (_questionIndex + 1 < attempt.questions.length) {
          setState(() => _questionIndex++);
        } else {
          await _submitQuickCheck();
        }
      case _UnifiedLessonStep.result:
        return;
    }
  }

  Future<void> _finishKnowledgeStep() async {
    if (_completingKnowledge) return;
    setState(() {
      _completingKnowledge = true;
      _knowledgeError = null;
    });
    try {
      final repo = ref.read(lessonRepositoryProvider);
      if (repo is LessonUnifiedSyncRepository) {
        await (repo as LessonUnifiedSyncRepository).completeLessonForSource(
          widget.lesson.routeId,
          sourceMode: widget.sourceMode,
        );
      } else {
        await repo.completeLesson(routeId: widget.lesson.routeId);
      }
      _invalidateAfterProgressChange();
      if (!mounted) return;
      if (_exercises.isNotEmpty) {
        setState(() {
          _completingKnowledge = false;
          _step = _UnifiedLessonStep.quiz;
        });
        await _startQuickCheck();
      } else {
        setState(() {
          _completingKnowledge = false;
          _step = _UnifiedLessonStep.result;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _completingKnowledge = false;
        _knowledgeError = appErrorMessage(
          e,
          context.l10n,
          fallback: 'Chưa lưu được tiến độ học tập. Vui lòng thử lại.',
        );
      });
    }
  }

  Future<void> _startQuickCheck() async {
    if (_startingQuiz || _exercises.isEmpty) return;
    final exercise = _exercises.first;
    setState(() {
      _startingQuiz = true;
      _quizError = null;
    });
    try {
      final repo = ref.read(lessonPracticeRepositoryProvider);
      final LessonPracticeAttempt attempt;
      if (widget.sourceMode == 'roadmap' &&
          repo is CheckpointPracticeRepository) {
        attempt = await (repo as CheckpointPracticeRepository)
            .startAssessmentRoadmapAttempt(exercise.id);
      } else if (repo is LessonPracticeV2Repository) {
        attempt = await (repo as LessonPracticeV2Repository).startV2(
          exercise.id,
          fromCatalog: widget.sourceMode == 'catalog',
          skill: widget.lesson.category,
        );
      } else {
        attempt = await repo.start(exercise.id);
      }
      if (!mounted) return;
      setState(() {
        _startingQuiz = false;
        _attempt = attempt;
        _questionIndex = 0;
        _selectedOptions
          ..clear()
          ..addAll(attempt.savedOptionIds);
        _textAnswers
          ..clear()
          ..addAll(attempt.savedTextAnswers);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _startingQuiz = false;
        _quizError = appErrorMessage(
          e,
          context.l10n,
          fallback: 'Không thể mở bài kiểm tra nhanh. Vui lòng thử lại.',
        );
      });
    }
  }

  Future<void> _submitQuickCheck() async {
    final attempt = _attempt;
    if (attempt == null || _submittingQuiz) return;
    setState(() {
      _submittingQuiz = true;
      _quizError = null;
    });
    try {
      final repo = ref.read(lessonPracticeRepositoryProvider);
      final LessonPracticeResult result;
      if (widget.sourceMode == 'roadmap' &&
          repo is CheckpointPracticeRepository) {
        result = await (repo as CheckpointPracticeRepository)
            .submitAssessmentRoadmapAttempt(
              attemptId: attempt.attemptId,
              selectedOptionIds: Map<int, int>.unmodifiable(_selectedOptions),
              textAnswers: Map<int, String>.unmodifiable(_textAnswers),
            );
      } else if (repo is LessonPracticeV2Repository) {
        result = await (repo as LessonPracticeV2Repository).submitV2(
          attemptId: attempt.attemptId,
          selectedOptionIds: Map<int, int>.unmodifiable(_selectedOptions),
          textAnswers: Map<int, String>.unmodifiable(_textAnswers),
        );
      } else {
        result = await repo.submit(
          attemptId: attempt.attemptId,
          selectedOptionIds: Map<int, int>.unmodifiable(_selectedOptions),
          textAnswers: Map<int, String>.unmodifiable(_textAnswers),
        );
      }
      _invalidateAfterProgressChange();
      if (!mounted) return;
      setState(() {
        _submittingQuiz = false;
        _quizResult = result;
        _step = _UnifiedLessonStep.result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submittingQuiz = false;
        _quizError = appErrorMessage(
          e,
          context.l10n,
          fallback: 'Chưa nộp được bài kiểm tra. Vui lòng thử lại.',
        );
      });
    }
  }

  void _invalidateAfterProgressChange() {
    ref.invalidate(standardRoadmapProvider);
    ref.invalidate(activeLearningPathProvider);
    ref.invalidate(learningControllerProvider);
    ref.invalidate(homeControllerProvider);
    ref.invalidate(sidebarCountersProvider);
    ref.invalidate(learnerAnalyticsControllerProvider);
  }

  int? _resolveNextLessonId() {
    final fromResult = _quizResult?.progression?.nextLessonId;
    if (fromResult != null &&
        fromResult > 0 &&
        fromResult != widget.lesson.remoteLessonId) {
      return fromResult;
    }
    final nextFromLesson = int.tryParse(widget.lesson.nextLesson?.routeId ?? '');
    if (nextFromLesson != null && nextFromLesson > 0) {
      return nextFromLesson;
    }
    final roadmap = ref.read(standardRoadmapProvider).value;
    final nextFromRoadmap = roadmap?.nextLessonId;
    if (nextFromRoadmap != null &&
        nextFromRoadmap > 0 &&
        nextFromRoadmap != widget.lesson.remoteLessonId) {
      return nextFromRoadmap;
    }
    return null;
  }

  String _stepLabel(_UnifiedLessonStep step) => switch (step) {
    _UnifiedLessonStep.intro => 'Bước 1/4 · Mở bài',
    _UnifiedLessonStep.knowledge => 'Bước 2/4 · Học kiến thức',
    _UnifiedLessonStep.quiz => 'Bước 3/4 · Kiểm tra nhanh',
    _UnifiedLessonStep.result => 'Bước 4/4 · Kết quả & Hoàn thành',
  };

  double _progressFraction() {
    switch (_step) {
      case _UnifiedLessonStep.intro:
        return 0.1;
      case _UnifiedLessonStep.knowledge:
        if (_studyPages.isEmpty) return 0.5;
        return 0.2 + 0.45 * ((_knowledgePageIndex + 1) / _studyPages.length);
      case _UnifiedLessonStep.quiz:
        final totalQ = _attempt?.questions.length ?? 1;
        return 0.65 + 0.25 * ((_questionIndex + 1) / totalQ);
      case _UnifiedLessonStep.result:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('unified_lesson_player_view'),
      children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space2,
            AppSpacing.space4,
            AppSpacing.space2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _stepLabel(_step),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metadata.copyWith(
                        color: AppColors.brandStrong,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Text(
                    '${(_progressFraction() * 100).round()}%',
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: _progressFraction(),
                  minHeight: 6,
                  backgroundColor: AppColors.surfaceMutedStrong,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.brandPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space3,
              AppSpacing.space4,
              AppSpacing.space6,
            ),
            child: switch (_step) {
              _UnifiedLessonStep.intro => _buildIntroStep(context),
              _UnifiedLessonStep.knowledge => _buildKnowledgeStep(context),
              _UnifiedLessonStep.quiz => _buildQuizStep(context),
              _UnifiedLessonStep.result => _buildResultStep(context),
            },
          ),
        ),
        if (_step != _UnifiedLessonStep.result) _buildStickyControls(context),
      ],
    );
  }

  Widget _buildIntroStep(BuildContext context) {
    final lesson = widget.lesson;
    return Column(
      key: const ValueKey<String>('unified_step_intro'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RikiCard(
          backgroundColor: AppColors.cardWarmWhite,
          borderColor: AppColors.brandBorder,
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LessonMetadataWrap(lesson: lesson),
              const SizedBox(height: AppSpacing.space3),
              Text(lesson.title, style: AppTypography.pageTitle),
              if (lesson.objective.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(
                  lesson.objective,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (lesson.vocabulary.isNotEmpty)
                    RikiStatusBadge(
                      label: '${lesson.vocabulary.length} từ vựng',
                      tone: RikiStatusTone.brand,
                    ),
                  if (lesson.kanji.isNotEmpty)
                    RikiStatusBadge(
                      label: '${lesson.kanji.length} Hán tự',
                      tone: RikiStatusTone.info,
                    ),
                  if (lesson.relatedGrammar.isNotEmpty)
                    RikiStatusBadge(
                      label: '${lesson.relatedGrammar.length} ngữ pháp',
                      tone: RikiStatusTone.success,
                    ),
                  if (lesson.audioUrl != null)
                    const RikiStatusBadge(
                      label: 'Có âm thanh nghe',
                      tone: RikiStatusTone.brand,
                    ),
                  if (!_loadingExercises && _exercises.isNotEmpty)
                    RikiStatusBadge(
                      label: '${_exercises.first.questionCount} câu kiểm tra',
                      tone: RikiStatusTone.warning,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        RikiCard(
          borderColor: AppColors.border,
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quy trình học', style: AppTypography.cardTitle),
              SizedBox(height: 6),
              Text(
                'Học lần lượt từng phần kiến thức, làm bài kiểm tra nhanh để ghi nhớ và mở bài tiếp theo.',
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKnowledgeStep(BuildContext context) {
    if (_studyPages.isEmpty) {
      return const Center(child: Text('Bài học chưa có nội dung.'));
    }
    final page = _studyPages[_knowledgePageIndex];
    final lesson = widget.lesson;
    final baseUrl = ref.watch(mediaBaseUrlProvider);

    return Column(
      key: const ValueKey<String>('unified_step_knowledge'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_knowledgeError != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space2),
            child: RikiErrorBanner(message: _knowledgeError!),
          ),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(page.title, style: AppTypography.sectionTitle),
            ),
            Text(
              'Trang ${_knowledgePageIndex + 1}/${_studyPages.length}',
              style: AppTypography.metadata.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space3),
        if (page.kind == _StudyPageKind.mediaAndReading) ...[
          if (lesson.imageUrl != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                MediaUrlResolver.resolveString(
                      lesson.imageUrl!.toString(),
                      apiBaseUrl: baseUrl,
                    ) ??
                    lesson.imageUrl!.toString(),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
          ],
          if (lesson.audioUrl != null) ...[
            RikiNetworkAudioPlayer(
              key: const ValueKey<String>('lesson_listening_audio_player'),
              audioUrl: lesson.audioUrl!.toString(),
              title: 'Nghe nội dung bài học',
              apiBaseUrl: baseUrl,
            ),
            const SizedBox(height: AppSpacing.space3),
          ],
          if (lesson.mediaSource.type == LessonMediaSourceType.network) ...[
            RikiCard(
              borderColor: AppColors.brandBorder,
              padding: const EdgeInsets.all(AppSpacing.space3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.videoController != null &&
                      widget.videoController!.value.isInitialized)
                    AspectRatio(
                      aspectRatio:
                          widget.videoController!.value.aspectRatio > 0
                              ? widget.videoController!.value.aspectRatio
                              : 16 / 9,
                      child: VideoPlayer(widget.videoController!),
                    ),
                  const SizedBox(height: AppSpacing.space2),
                  RikiSecondaryButton(
                    label: widget.videoController?.value.isPlaying == true
                        ? 'Tạm dừng video'
                        : 'Phát video bài học',
                    onPressed: widget.videoController == null
                        ? widget.onInitializeVideo
                        : widget.onToggleVideoPlayback,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
          ],
          if (lesson.objective.trim().isNotEmpty) ...[
            if (lesson.category.trim().toLowerCase() == 'listening')
              RikiCard(
                borderColor: AppColors.border,
                padding: const EdgeInsets.all(AppSpacing.space3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Hướng dẫn & Nội dung nghe',
                            style: AppTypography.cardTitle,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(
                            () => _transcriptExpanded = !_transcriptExpanded,
                          ),
                          child: Text(
                            _transcriptExpanded ? 'Thu gọn' : 'Xem nội dung',
                          ),
                        ),
                      ],
                    ),
                    if (_transcriptExpanded) ...[
                      const SizedBox(height: AppSpacing.space2),
                      Text(lesson.objective, style: AppTypography.bodySmall),
                    ],
                  ],
                ),
              )
            else
              RikiCard(
                borderColor: AppColors.border,
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: SelectableText(
                  lesson.objective,
                  style: AppTypography.bodyMedium,
                ),
              ),
          ],
        ] else if (page.kind == _StudyPageKind.vocabulary) ...[
          for (final index in page.vocabItems) ...[
            LessonVocabularyTile(
              item: lesson.vocabulary[index],
              onBookmark: () => widget.onToggleVocabularyBookmark(index),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
        ] else if (page.kind == _StudyPageKind.kanji) ...[
          for (final index in page.kanjiItems) ...[
            _FullKanjiStudyCard(
              item: lesson.kanji[index],
              baseUrl: baseUrl,
              onBookmark: () => widget.onToggleKanjiBookmark(index),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
        ] else if (page.kind == _StudyPageKind.grammar) ...[
          for (final index in page.grammarItems) ...[
            _FullGrammarStudyCard(
              item: lesson.relatedGrammar[index],
              baseUrl: baseUrl,
              onBookmark: () => widget.onToggleGrammarBookmark(index),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
        ],
      ],
    );
  }

  Widget _buildQuizStep(BuildContext context) {
    final attempt = _attempt;
    if (_startingQuiz || attempt == null) {
      if (_quizError != null) {
        return Column(
          key: const ValueKey<String>('unified_step_quiz'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RikiErrorBanner(message: _quizError!),
            const SizedBox(height: AppSpacing.space3),
            RikiPrimaryButton(
              label: 'Thử lại',
              onPressed: _startQuickCheck,
            ),
          ],
        );
      }
      return const Center(
        key: ValueKey<String>('unified_step_quiz'),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.space6),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (attempt.questions.isEmpty) {
      return Column(
        key: const ValueKey<String>('unified_step_quiz'),
        children: [
          const Text('Bài kiểm tra chưa có câu hỏi.'),
          const SizedBox(height: AppSpacing.space3),
          RikiPrimaryButton(
            label: 'Xem kết quả',
            onPressed: () =>
                setState(() => _step = _UnifiedLessonStep.result),
          ),
        ],
      );
    }

    final question = attempt.questions[_questionIndex];
    return Column(
      key: const ValueKey<String>('unified_step_quiz'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_quizError != null) ...[
          RikiErrorBanner(message: _quizError!),
          const SizedBox(height: AppSpacing.space2),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                attempt.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardTitle,
              ),
            ),
            const SizedBox(width: AppSpacing.space2),
            RikiStatusBadge(
              label: 'Câu ${_questionIndex + 1}/${attempt.questions.length}',
              tone: RikiStatusTone.brand,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space3),
        RikiCard(
          borderColor: AppColors.brandBorder,
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                question.text,
                style: AppTypography.sectionTitle.copyWith(fontSize: 17),
              ),
              const SizedBox(height: AppSpacing.space3),
              if (question.options.isEmpty)
                TextFormField(
                  key: ValueKey<String>('quiz_text_${question.id}'),
                  initialValue: _textAnswers[question.id],
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Nhập câu trả lời của bạn',
                  ),
                  onChanged: (v) {
                    setState(() {
                      if (v.trim().isEmpty) {
                        _textAnswers.remove(question.id);
                      } else {
                        _textAnswers[question.id] = v.trim();
                      }
                    });
                  },
                )
              else
                for (final opt in question.options) ...[
                  RikiCard(
                    key: ValueKey<String>(
                      'quiz_option_${question.id}_${opt.id}',
                    ),
                    backgroundColor: _selectedOptions[question.id] == opt.id
                        ? AppColors.brandTint
                        : Colors.white,
                    borderColor: _selectedOptions[question.id] == opt.id
                        ? AppColors.brandSelectedBorder
                        : AppColors.border,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space3,
                      vertical: AppSpacing.space3,
                    ),
                    onTap: _submittingQuiz
                        ? null
                        : () => setState(
                            () => _selectedOptions[question.id] = opt.id,
                          ),
                    child: Row(
                      children: [
                        Icon(
                          _selectedOptions[question.id] == opt.id
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: _selectedOptions[question.id] == opt.id
                              ? AppColors.brandPrimary
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: AppSpacing.space3),
                        Expanded(
                          child: Text(opt.text, style: AppTypography.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultStep(BuildContext context) {
    final result = _quizResult;
    final nextLessonId = _resolveNextLessonId();
    final remoteId = widget.lesson.remoteLessonId;

    return Column(
      key: const ValueKey<String>('unified_step_result'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RikiCard(
          backgroundColor: AppColors.cardWarmWhite,
          borderColor: AppColors.successBorder,
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  const RikiStatusBadge(
                    label: 'Hoàn thành bài học',
                    tone: RikiStatusTone.success,
                  ),
                  if (result?.needsReview == true)
                    const RikiStatusBadge(
                      label: 'Nên ôn lại',
                      tone: RikiStatusTone.warning,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(widget.lesson.title, style: AppTypography.sectionTitle),
              if (result != null) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(
                  'Điểm kiểm tra nhanh: ${result.scorePercent.round()}% (${result.correctCount}/${result.totalQuestions} câu đúng)',
                  style: AppTypography.cardTitle.copyWith(
                    color: AppColors.brandStrong,
                  ),
                ),
                if (result.nextRecommendation != null &&
                    result.nextRecommendation!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.space1),
                  Text(
                    result.nextRecommendation!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ] else ...[
                const SizedBox(height: AppSpacing.space1),
                const Text(
                  'Bạn đã hoàn thành nội dung bài học và cập nhật tiến độ trên hệ thống.',
                  style: AppTypography.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (result != null && result.questionResults.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space3),
          RikiCard(
            borderColor: AppColors.border,
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Chi tiết câu trả lời', style: AppTypography.cardTitle),
                const SizedBox(height: AppSpacing.space2),
                for (final q in result.questionResults) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              q.isCorrect
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              size: 18,
                              color: q.isCorrect
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                q.questionText,
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (!q.isCorrect && q.correctOptionText != null)
                          Text(
                            'Đáp án đúng: ${q.correctOptionText!}',
                            style: AppTypography.metadata.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        if (q.explanation != null &&
                            q.explanation!.trim().isNotEmpty)
                          Text(
                            q.explanation!,
                            style: AppTypography.metadata.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (remoteId != null) ...[
          const SizedBox(height: AppSpacing.space3),
          LessonSrsSuggestionsCard(
            lessonId: remoteId,
            initialSuggestions:
                result?.reviewVocabularySuggestions ??
                const <LessonSrsSuggestion>[],
          ),
        ],
        const SizedBox(height: AppSpacing.space4),
        if (nextLessonId != null)
          RikiPrimaryButton(
            key: const ValueKey<String>('unified_next_lesson_button'),
            label: 'Bài tiếp theo',
            leadingIcon: Icons.arrow_forward_rounded,
            onPressed: () => context.pushReplacement(
              AppRoutes.lesson(
                '$nextLessonId',
                from: widget.sourceMode,
                stageId: widget.stageId,
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.space2),
        RikiSecondaryButton(
          key: const ValueKey<String>('unified_review_lesson_button'),
          label: 'Ôn lại bài học',
          onPressed: () => _enterKnowledge(startPage: 0),
        ),
        const SizedBox(height: AppSpacing.space2),
        TextButton(
          onPressed: () => widget.stageId != null
              ? context.go(AppRoutes.learnRoadmapStage(widget.stageId!))
              : context.go(AppRoutes.learnRoadmap),
          child: const Text('Quay lại lộ trình'),
        ),
      ],
    );
  }

  Widget _buildStickyControls(BuildContext context) {
    final bool canGoPrevious = _step != _UnifiedLessonStep.intro;
    final bool busy = _completingKnowledge || _submittingQuiz || _startingQuiz;
    final bool isLastQuizQuestion =
        _step == _UnifiedLessonStep.quiz &&
        _attempt != null &&
        _questionIndex + 1 >= _attempt!.questions.length;
    final bool isLastKnowledgePage =
        _step == _UnifiedLessonStep.knowledge &&
        (_studyPages.isEmpty || _knowledgePageIndex + 1 >= _studyPages.length);

    final String nextLabel;
    if (_step == _UnifiedLessonStep.intro) {
      nextLabel = _savedResumePage != null ? 'Tiếp tục học' : 'Bắt đầu học';
    } else if (isLastKnowledgePage) {
      nextLabel = _completingKnowledge
          ? 'Đang lưu...'
          : _exercises.isNotEmpty
              ? 'Sang kiểm tra nhanh'
              : 'Hoàn thành bài';
    } else if (isLastQuizQuestion) {
      nextLabel = _submittingQuiz ? 'Đang nộp bài...' : 'Nộp bài';
    } else {
      nextLabel = 'Tiếp tục';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space3,
        AppSpacing.space4,
        AppSpacing.space4,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (canGoPrevious) ...[
            Expanded(
              child: OutlinedButton(
                key: const ValueKey<String>('unified_prev_button'),
                onPressed: busy ? null : _goPrevious,
                child: const Text('Trước'),
              ),
            ),
            const SizedBox(width: AppSpacing.space3),
          ],
          Expanded(
            flex: 2,
            child: RikiPrimaryButton(
              key: const ValueKey<String>('unified_next_button'),
              label: nextLabel,
              isLoading: busy,
              onPressed: busy ? null : _goNext,
            ),
          ),
        ],
      ),
    );
  }
}

extension on Lesson {
  String get lessonIdSafe =>
      remoteLessonId != null ? '${remoteLessonId!}' : routeId;
}

class _FullKanjiStudyCard extends StatefulWidget {
  const _FullKanjiStudyCard({
    required this.item,
    required this.baseUrl,
    required this.onBookmark,
  });

  final LessonKanjiItem item;
  final Uri? baseUrl;
  final VoidCallback onBookmark;

  @override
  State<_FullKanjiStudyCard> createState() => _FullKanjiStudyCardState();
}

class _FullKanjiStudyCardState extends State<_FullKanjiStudyCard> {
  bool _showAudio = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final strokeUrl = item.strokeOrderImageUrl == null
        ? null
        : (MediaUrlResolver.resolveString(
                item.strokeOrderImageUrl!.toString(),
                apiBaseUrl: widget.baseUrl,
              ) ??
              item.strokeOrderImageUrl!.toString());

    return RikiCard(
      borderColor: AppColors.border,
      padding: const EdgeInsets.all(AppSpacing.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.brandTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.character,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandStrong,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.meaning, style: AppTypography.cardTitle),
                    if (item.sinoVietnamese != null &&
                        item.sinoVietnamese!.trim().isNotEmpty)
                      Text(
                        'Âm Hán Việt: ${item.sinoVietnamese!}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.brandStrong,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (item.onYomi != null && item.onYomi!.trim().isNotEmpty)
                      Text(
                        'Âm On: ${item.onYomi!}',
                        style: AppTypography.metadata.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    if (item.kunYomi != null && item.kunYomi!.trim().isNotEmpty)
                      Text(
                        'Âm Kun: ${item.kunYomi!}',
                        style: AppTypography.metadata.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    if (item.strokeCount > 0)
                      Text(
                        'Số nét: ${item.strokeCount}',
                        style: AppTypography.metadata.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (item.audioUrl != null)
                IconButton(
                  onPressed: () => setState(() => _showAudio = !_showAudio),
                  icon: const Icon(
                    Icons.volume_up_outlined,
                    color: AppColors.brandPrimary,
                  ),
                ),
              IconButton(
                onPressed: widget.onBookmark,
                icon: Icon(
                  item.isSaved
                      ? Icons.bookmark_added_outlined
                      : Icons.bookmark_add_outlined,
                  color: AppColors.brandPrimary,
                ),
              ),
            ],
          ),
          if (strokeUrl != null) ...[
            const SizedBox(height: AppSpacing.space2),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 110,
                child: Image.network(
                  strokeUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ],
          if (_showAudio && item.audioUrl != null) ...[
            const SizedBox(height: AppSpacing.space2),
            RikiNetworkAudioPlayer(
              audioUrl: item.audioUrl!.toString(),
              title: 'Phát âm: ${item.character}',
              apiBaseUrl: widget.baseUrl,
            ),
          ],
        ],
      ),
    );
  }
}

class _FullGrammarStudyCard extends StatelessWidget {
  const _FullGrammarStudyCard({
    required this.item,
    required this.baseUrl,
    required this.onBookmark,
  });

  final LessonRelatedGrammar item;
  final Uri? baseUrl;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    return RikiCard(
      borderColor: AppColors.border,
      padding: const EdgeInsets.all(AppSpacing.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.title, style: AppTypography.cardTitle)),
              IconButton(
                onPressed: onBookmark,
                icon: Icon(
                  item.isSaved
                      ? Icons.bookmark_added_outlined
                      : Icons.bookmark_add_outlined,
                  color: AppColors.brandPrimary,
                ),
              ),
            ],
          ),
          if (item.structure != null && item.structure!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.brandTint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Cấu trúc: ${item.structure!}',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.brandStrong,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          if (item.description.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(item.description, style: AppTypography.bodySmall),
          ],
          if (item.exampleSentence != null &&
              item.exampleSentence!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Ví dụ: ${item.exampleSentence!}',
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (item.exampleSentenceMeaning != null &&
                item.exampleSentenceMeaning!.trim().isNotEmpty)
              Text(
                item.exampleSentenceMeaning!,
                style: AppTypography.metadata.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
