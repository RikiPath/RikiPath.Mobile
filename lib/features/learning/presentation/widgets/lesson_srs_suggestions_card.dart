import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/learning/application/lesson_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson_repository.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/application/srs_v2_controller.dart';

class LessonSrsSuggestionsCard extends ConsumerStatefulWidget {
  const LessonSrsSuggestionsCard({
    required this.lessonId,
    this.initialSuggestions = const <LessonSrsSuggestion>[],
    super.key,
  });

  final int lessonId;
  final List<LessonSrsSuggestion> initialSuggestions;

  @override
  ConsumerState<LessonSrsSuggestionsCard> createState() =>
      _LessonSrsSuggestionsCardState();
}

class _LessonSrsSuggestionsCardState
    extends ConsumerState<LessonSrsSuggestionsCard> {
  final Set<String> _enrolledKeys = <String>{};
  final Set<String> _enrollingKeys = <String>{};
  final Set<String> _selectedKeys = <String>{};
  bool _seededSelection = false;
  bool _batchEnrolling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _seedInitialWrongSelections();
  }

  @override
  void didUpdateWidget(covariant LessonSrsSuggestionsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lessonId != widget.lessonId) {
      _enrolledKeys.clear();
      _enrollingKeys.clear();
      _selectedKeys.clear();
      _seededSelection = false;
      _error = null;
    }
    _seedInitialWrongSelections();
  }

  void _seedInitialWrongSelections() {
    if (_seededSelection && widget.initialSuggestions.isEmpty) return;
    for (final item in widget.initialSuggestions) {
      final k = _dedupKey(item);
      if (!item.alreadyEnrolled && !_enrolledKeys.contains(k)) {
        _selectedKeys.add(k);
      }
    }
    _seededSelection = true;
  }

  String _dedupKey(LessonSrsSuggestion item) {
    final key = item.suggestedKey.trim();
    if (key.isNotEmpty) return key;
    return '${item.cardType.trim().toLowerCase()}:${item.frontText.trim().toLowerCase()}';
  }

  void _invalidateSrsProviders() {
    ref.invalidate(sidebarCountersProvider);
    ref.invalidate(srsV2ControllerProvider);
    ref.invalidate(dailyReviewControllerProvider);
    ref.invalidate(lessonSrsSuggestionsProvider(widget.lessonId));
  }

  Future<void> _enroll(LessonSrsSuggestion suggestion) async {
    final key = _dedupKey(suggestion);
    if (_enrollingKeys.contains(key) || _batchEnrolling) return;
    final repo = ref.read(lessonRepositoryProvider);
    if (repo is! LessonSrsSuggestionsRepository) return;
    setState(() {
      _enrollingKeys.add(key);
      _error = null;
    });
    try {
      await (repo as LessonSrsSuggestionsRepository).enrollSrsSuggestion(
        suggestion,
      );
      if (!mounted) return;
      setState(() {
        _enrolledKeys.add(key);
        _enrollingKeys.remove(key);
        _selectedKeys.remove(key);
      });
      _invalidateSrsProviders();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _enrollingKeys.remove(key);
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Không thể thêm thẻ vào SRS.',
        );
      });
    }
  }

  Future<void> _enrollSelected(List<LessonSrsSuggestion> items) async {
    if (_batchEnrolling) return;
    final selected = items
        .where(
          (item) =>
              !item.alreadyEnrolled &&
              !_enrolledKeys.contains(_dedupKey(item)) &&
              _selectedKeys.contains(_dedupKey(item)),
        )
        .toList(growable: false);
    if (selected.isEmpty) return;

    final repo = ref.read(lessonRepositoryProvider);
    if (repo is! LessonSrsSuggestionsRepository) return;

    setState(() {
      _batchEnrolling = true;
      _error = null;
    });
    try {
      if (repo is LessonUnifiedSyncRepository) {
        await (repo as LessonUnifiedSyncRepository).enrollSrsSuggestionsBatch(
          selected,
        );
      } else {
        for (final item in selected) {
          await (repo as LessonSrsSuggestionsRepository).enrollSrsSuggestion(
            item,
          );
        }
      }
      if (!mounted) return;
      setState(() {
        for (final item in selected) {
          final key = _dedupKey(item);
          _enrolledKeys.add(key);
          _selectedKeys.remove(key);
        }
        _batchEnrolling = false;
      });
      _invalidateSrsProviders();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _batchEnrolling = false;
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Không thể thêm các thẻ đã chọn vào SRS.',
        );
      });
    }
  }

  List<LessonSrsSuggestion> _mergeSuggestions(
    List<LessonSrsSuggestion> fetched,
  ) {
    final byKey = <String, LessonSrsSuggestion>{};
    final byTerm = <String, String>{};
    for (final item in widget.initialSuggestions) {
      final k = _dedupKey(item);
      byKey[k] = item;
      final termKey =
          '${item.cardType.trim().toLowerCase()}:${item.frontText.trim().toLowerCase()}';
      byTerm[termKey] = k;
    }
    for (final item in fetched) {
      final k = _dedupKey(item);
      final termKey =
          '${item.cardType.trim().toLowerCase()}:${item.frontText.trim().toLowerCase()}';
      final existingKey = byKey.containsKey(k) ? k : byTerm[termKey];
      if (existingKey != null) {
        final prev = byKey[existingKey]!;
        if (item.alreadyEnrolled && !prev.alreadyEnrolled) {
          byKey[existingKey] = LessonSrsSuggestion(
            suggestedKey: prev.suggestedKey,
            cardType: prev.cardType,
            sourceType: prev.sourceType,
            sourceId: prev.sourceId ?? item.sourceId,
            lessonId: prev.lessonId ?? item.lessonId,
            vocabularyId: prev.vocabularyId ?? item.vocabularyId,
            kanjiId: prev.kanjiId ?? item.kanjiId,
            grammarPatternId: prev.grammarPatternId ?? item.grammarPatternId,
            srsCardTemplateId:
                prev.srsCardTemplateId ?? item.srsCardTemplateId,
            jlptLevel: prev.jlptLevel ?? item.jlptLevel,
            frontText: prev.frontText,
            backText: prev.backText,
            reading: prev.reading ?? item.reading,
            meaning: prev.meaning ?? item.meaning,
            exampleSentence: prev.exampleSentence ?? item.exampleSentence,
            exampleMeaning: prev.exampleMeaning ?? item.exampleMeaning,
            audioUrl: prev.audioUrl ?? item.audioUrl,
            sourceLabel: prev.sourceLabel ?? item.sourceLabel,
            alreadyEnrolled: true,
            existingReviewCardId:
                item.existingReviewCardId ?? prev.existingReviewCardId,
          );
        }
        continue;
      }
      byKey[k] = item;
      byTerm[termKey] = k;
    }
    return byKey.values.toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final asyncSuggestions = ref.watch(
      lessonSrsSuggestionsProvider(widget.lessonId),
    );
    final fetched = asyncSuggestions.when(
      data: (items) => items,
      loading: () => const <LessonSrsSuggestion>[],
      error: (_, _) => const <LessonSrsSuggestion>[],
    );
    final suggestions = _mergeSuggestions(fetched);
    if (suggestions.isEmpty) return const SizedBox.shrink();

    final wrongKeys = widget.initialSuggestions
        .map((e) => _dedupKey(e))
        .toSet();
    final selectedCount = suggestions
        .where(
          (item) =>
              !item.alreadyEnrolled &&
              !_enrolledKeys.contains(_dedupKey(item)) &&
              _selectedKeys.contains(_dedupKey(item)),
        )
        .length;

    return RikiCard(
      key: ValueKey<String>('lesson_srs_suggestions_${widget.lessonId}'),
      borderColor: AppColors.brandBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.style_outlined,
                size: 20,
                color: AppColors.brandStrong,
              ),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(
                  'Thẻ SRS đề xuất từ bài học',
                  style: AppTypography.cardTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space1),
          Text(
            'Chọn những từ hoặc mẫu bạn muốn thêm vào bộ ôn tập SRS cá nhân.',
            style: AppTypography.metadata.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.space2),
            Text(
              _error!,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.space3),
          for (final item in suggestions) ...[
            Builder(
              builder: (context) {
                final key = _dedupKey(item);
                final isEnrolled =
                    item.alreadyEnrolled || _enrolledKeys.contains(key);
                final isFromWrongQuiz = wrongKeys.contains(key);
                return Row(
                  children: [
                    if (!isEnrolled)
                      Checkbox(
                        key: ValueKey<String>(
                          'lesson_srs_select_${item.suggestedKey}',
                        ),
                        value: _selectedKeys.contains(key),
                        onChanged: _batchEnrolling
                            ? null
                            : (checked) {
                                setState(() {
                                  if (checked == true) {
                                    _selectedKeys.add(key);
                                  } else {
                                    _selectedKeys.remove(key);
                                  }
                                });
                              },
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                item.frontText,
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (isFromWrongQuiz)
                                const RikiStatusBadge(
                                  label: 'Từ câu làm sai',
                                  tone: RikiStatusTone.warning,
                                ),
                            ],
                          ),
                          if (item.reading != null && item.reading!.isNotEmpty)
                            Text(
                              item.reading!,
                              style: AppTypography.metadata.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          Text(
                            item.meaning ?? item.backText,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    if (isEnrolled)
                      const RikiStatusBadge(
                        label: 'Đã thêm SRS',
                        tone: RikiStatusTone.success,
                      )
                    else
                      TextButton(
                        key: ValueKey<String>(
                          'lesson_srs_enroll_${item.suggestedKey}',
                        ),
                        onPressed:
                            _enrollingKeys.contains(key) || _batchEnrolling
                            ? null
                            : () => _enroll(item),
                        child: Text(
                          _enrollingKeys.contains(key)
                              ? 'Đang thêm...'
                              : 'Thêm SRS',
                        ),
                      ),
                  ],
                );
              },
            ),
            const Divider(height: 16),
          ],
          if (selectedCount > 0) ...[
            const SizedBox(height: AppSpacing.space2),
            RikiPrimaryButton(
              key: ValueKey<String>(
                'lesson_srs_enroll_batch_${widget.lessonId}',
              ),
              label: _batchEnrolling
                  ? 'Đang thêm thẻ vào SRS...'
                  : 'Thêm $selectedCount thẻ đã chọn vào ôn tập SRS',
              leadingIcon: Icons.playlist_add_check_rounded,
              onPressed: _batchEnrolling
                  ? null
                  : () => _enrollSelected(suggestions),
            ),
          ],
        ],
      ),
    );
  }
}
