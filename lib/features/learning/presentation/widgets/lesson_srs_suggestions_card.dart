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

class LessonSrsSuggestionsCard extends ConsumerStatefulWidget {
  const LessonSrsSuggestionsCard({required this.lessonId, super.key});

  final int lessonId;

  @override
  ConsumerState<LessonSrsSuggestionsCard> createState() =>
      _LessonSrsSuggestionsCardState();
}

class _LessonSrsSuggestionsCardState
    extends ConsumerState<LessonSrsSuggestionsCard> {
  final Set<String> _enrolledKeys = <String>{};
  final Set<String> _enrollingKeys = <String>{};
  String? _error;

  Future<void> _enroll(LessonSrsSuggestion suggestion) async {
    if (_enrollingKeys.contains(suggestion.suggestedKey)) return;
    final repo = ref.read(lessonRepositoryProvider);
    if (repo is! LessonSrsSuggestionsRepository) return;
    setState(() {
      _enrollingKeys.add(suggestion.suggestedKey);
      _error = null;
    });
    try {
      await (repo as LessonSrsSuggestionsRepository).enrollSrsSuggestion(
        suggestion,
      );
      if (!mounted) return;
      setState(() {
        _enrolledKeys.add(suggestion.suggestedKey);
        _enrollingKeys.remove(suggestion.suggestedKey);
      });
      ref.invalidate(sidebarCountersProvider);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _enrollingKeys.remove(suggestion.suggestedKey);
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Không thể thêm thẻ vào SRS.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncSuggestions = ref.watch(
      lessonSrsSuggestionsProvider(widget.lessonId),
    );
    return asyncSuggestions.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (suggestions) {
        if (suggestions.isEmpty) return const SizedBox.shrink();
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
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(
                  _error!,
                  style: AppTypography.bodySmall.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppSpacing.space3),
              for (final item in suggestions) ...[
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.frontText,
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (item.reading != null &&
                              item.reading!.isNotEmpty)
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
                    if (item.alreadyEnrolled ||
                        _enrolledKeys.contains(item.suggestedKey))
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
                            _enrollingKeys.contains(item.suggestedKey)
                            ? null
                            : () => _enroll(item),
                        child: Text(
                          _enrollingKeys.contains(item.suggestedKey)
                              ? 'Đang thêm...'
                              : 'Thêm SRS',
                        ),
                      ),
                  ],
                ),
                const Divider(height: 16),
              ],
            ],
          ),
        );
      },
    );
  }
}
