import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/media_url_resolver.dart';
import 'package:rikipath_mobile/core/widgets/riki_audio_player.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson.dart';

/// Chuyển nhãn kỹ năng từ hợp đồng Backend sang ngôn ngữ giao diện.
String localizedLessonCategory(BuildContext context, String category) {
  final isJapanese = Localizations.localeOf(context).languageCode == 'ja';
  return switch (category.trim().toLowerCase()) {
    'vocabulary' => isJapanese ? '語彙' : 'Từ vựng',
    'grammar' => isJapanese ? '文法' : 'Ngữ pháp',
    'kanji' => isJapanese ? '漢字' : 'Kanji',
    'reading' => isJapanese ? '読解' : 'Đọc hiểu',
    'listening' => isJapanese ? '聴解' : 'Nghe hiểu',
    _ => category,
  };
}

class LessonMetadataWrap extends StatelessWidget {
  const LessonMetadataWrap({required this.lesson, super.key});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.space2,
      runSpacing: AppSpacing.space2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        JlptBadge(lesson.level),
        _MetadataPill(label: localizedLessonCategory(context, lesson.category)),
        if (lesson.durationSeconds > 0)
          _MetadataPill(
            label: context.l10n.durationMinutes(lesson.durationMinutes),
            icon: Icons.schedule_outlined,
          ),
      ],
    );
  }
}

class LessonProgressMeter extends StatelessWidget {
  const LessonProgressMeter({
    required this.progress,
    this.completedColor = false,
    super.key,
  });

  final LessonProgress progress;
  final bool completedColor;

  @override
  Widget build(BuildContext context) {
    final color = completedColor ? AppColors.success : AppColors.brandPrimary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.space3,
          runSpacing: AppSpacing.space1,
          children: [
            Text(
              context.l10n.lessonProgressTitle,
              style: AppTypography.bodySmall.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              progress.isCompleted
                  ? context.l10n.completedUpper
                  : progress.progressPercent == 0 &&
                        progress.resumePositionSeconds == 0
                  ? '0% • ${context.l10n.notStarted}'
                  : context.l10n.learningProgressValue(
                      progress.progressPercent,
                    ),
              key: const ValueKey<String>('lesson_progress_value'),
              style: AppTypography.bodySmall.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space2),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: progress.fraction,
            minHeight: 9,
            color: color,
            backgroundColor: AppColors.learnerSurfaceLow,
            semanticsLabel: context.l10n.lessonProgressSemantics(
              progress.progressPercent,
            ),
          ),
        ),
      ],
    );
  }
}

class LessonVocabularyTile extends ConsumerStatefulWidget {
  const LessonVocabularyTile({
    required this.item,
    required this.onBookmark,
    super.key,
  });

  final LessonVocabularyItem item;
  final VoidCallback onBookmark;

  @override
  ConsumerState<LessonVocabularyTile> createState() =>
      _LessonVocabularyTileState();
}

class _LessonVocabularyTileState extends ConsumerState<LessonVocabularyTile> {
  bool _showAudio = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final hasAudio = item.audioUrl != null;
    final baseUrl = ref.watch(mediaBaseUrlProvider);

    return RikiCard(
      padding: const EdgeInsets.all(AppSpacing.space3),
      boxShadow: const <BoxShadow>[],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InkWell(
                key: ValueKey<String>('lesson_vocab_audio_${item.word}'),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: hasAudio
                    ? () => setState(() => _showAudio = !_showAudio)
                    : null,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: hasAudio
                      ? AppColors.brandTint
                      : AppColors.surfaceMuted,
                  foregroundColor: hasAudio
                      ? AppColors.brandPrimary
                      : AppColors.textMuted,
                  child: Icon(
                    _showAudio
                        ? Icons.volume_down_rounded
                        : Icons.volume_up_outlined,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.reading.isNotEmpty)
                      Text(
                        item.reading,
                        style: AppTypography.metadata.copyWith(
                          color: AppColors.brandPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(
                      item.word,
                      style: AppTypography.sectionTitle.copyWith(
                        color: AppColors.learnerTextPrimary,
                      ),
                    ),
                    Text(
                      item.meaning,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  key: ValueKey<String>('lesson_bookmark_${item.word}'),
                  onTap: widget.onBookmark,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.learnerSurfaceLow,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.isSaved
                              ? Icons.bookmark_added_outlined
                              : Icons.bookmark_add_outlined,
                          size: 16,
                          color: AppColors.brandPrimary,
                        ),
                        const SizedBox(width: AppSpacing.space1),
                        Text(
                          item.isSaved
                              ? context.l10n.saved
                              : context.l10n.notebookShort,
                          style: AppTypography.badgeText.copyWith(
                            color: AppColors.brandPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (item.exampleSentence != null &&
              item.exampleSentence!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space2),
            Container(
              padding: const EdgeInsets.all(AppSpacing.space2),
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.exampleSentence!,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (item.exampleSentenceMeaning != null &&
                      item.exampleSentenceMeaning!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.exampleSentenceMeaning!,
                      style: AppTypography.metadata.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (_showAudio && item.audioUrl != null) ...[
            const SizedBox(height: AppSpacing.space2),
            RikiNetworkAudioPlayer(
              audioUrl: item.audioUrl!.toString(),
              title: 'Phát âm: ${item.word}',
              apiBaseUrl: baseUrl,
            ),
          ],
        ],
      ),
    );
  }
}

String formatLessonTime(int seconds) {
  final duration = Duration(seconds: seconds.clamp(0, 359999).toInt());
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final remainingSeconds = duration.inSeconds
      .remainder(60)
      .toString()
      .padLeft(2, '0');
  return '$minutes:$remainingSeconds';
}

class _MetadataPill extends StatelessWidget {
  const _MetadataPill({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.learnerSurfaceLow,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.space1),
          ],
          Text(
            label,
            style: AppTypography.badgeText.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
