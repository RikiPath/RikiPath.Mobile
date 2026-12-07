import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';

/// Tập hợp 21 loại biểu tượng tính năng chính thức của RikiPath.
///
/// Mỗi mục ánh xạ sang một icon vector nét bo đồng bộ thay cho ảnh 3D rời rạc,
/// vẫn giữ [assetPath] để tương thích kiểm tra tài nguyên.
enum Sakura3DIconType {
  streak(
    assetPath: 'assets/images/icons_3d/streak_flame.webp',
    fallbackIcon: Icons.local_fire_department_rounded,
    defaultLabel: 'Streak',
  ),
  kana(
    assetPath: 'assets/images/icons_3d/kana.webp',
    fallbackIcon: Icons.font_download_outlined,
    defaultLabel: 'Kana',
  ),
  grammar(
    assetPath: 'assets/images/icons_3d/grammar_book.webp',
    fallbackIcon: Icons.menu_book_outlined,
    defaultLabel: 'Grammar',
  ),
  vocabulary(
    assetPath: 'assets/images/icons_3d/vocabulary_book.webp',
    fallbackIcon: Icons.auto_stories_outlined,
    defaultLabel: 'Vocabulary',
  ),
  kanji(
    assetPath: 'assets/images/icons_3d/kanji_tile.webp',
    fallbackIcon: Icons.translate_rounded,
    defaultLabel: 'Kanji',
  ),
  brush(
    assetPath: 'assets/images/icons_3d/kanji_brush.webp',
    fallbackIcon: Icons.draw_outlined,
    defaultLabel: 'Calligraphy Brush',
  ),
  essay(
    assetPath: 'assets/images/icons_3d/essay_writing.webp',
    fallbackIcon: Icons.edit_note_rounded,
    defaultLabel: 'Essay Writing',
  ),
  flashcards(
    assetPath: 'assets/images/icons_3d/flashcards.webp',
    fallbackIcon: Icons.style_outlined,
    defaultLabel: 'Flashcards',
  ),
  srs(
    assetPath: 'assets/images/icons_3d/srs.webp',
    fallbackIcon: Icons.layers_outlined,
    defaultLabel: 'SRS Review',
  ),
  mockExam(
    assetPath: 'assets/images/icons_3d/mock_exam.webp',
    fallbackIcon: Icons.quiz_outlined,
    defaultLabel: 'Mock Exam',
  ),
  notebook(
    assetPath: 'assets/images/icons_3d/notebook.webp',
    fallbackIcon: Icons.book_outlined,
    defaultLabel: 'Notebook',
  ),
  roadmap(
    assetPath: 'assets/images/icons_3d/roadmap.webp',
    fallbackIcon: Icons.map_outlined,
    defaultLabel: 'Roadmap',
  ),
  calendar(
    assetPath: 'assets/images/icons_3d/calendar.webp',
    fallbackIcon: Icons.calendar_month_outlined,
    defaultLabel: 'Calendar',
  ),
  mentor(
    assetPath: 'assets/images/icons_3d/mentor.webp',
    fallbackIcon: Icons.school_outlined,
    defaultLabel: 'Mentor',
  ),
  classroom(
    assetPath: 'assets/images/icons_3d/classroom.webp',
    fallbackIcon: Icons.groups_outlined,
    defaultLabel: 'Classroom',
  ),
  speech(
    assetPath: 'assets/images/icons_3d/speech.webp',
    fallbackIcon: Icons.mic_none_rounded,
    defaultLabel: 'Speech',
  ),
  ocr(
    assetPath: 'assets/images/icons_3d/ocr.webp',
    fallbackIcon: Icons.document_scanner_outlined,
    defaultLabel: 'OCR Scanner',
  ),
  achievement(
    assetPath: 'assets/images/icons_3d/achievement.webp',
    fallbackIcon: Icons.emoji_events_outlined,
    defaultLabel: 'Achievement',
  ),
  lesson(
    assetPath: 'assets/images/icons_3d/lesson_book.webp',
    fallbackIcon: Icons.import_contacts_outlined,
    defaultLabel: 'Lesson',
  ),
  conversation(
    assetPath: 'assets/images/icons_3d/conversation.webp',
    fallbackIcon: Icons.forum_outlined,
    defaultLabel: 'Conversation',
  ),
  notification(
    assetPath: 'assets/images/icons_3d/notification_bell.webp',
    fallbackIcon: Icons.notifications_none_rounded,
    defaultLabel: 'Notification',
  );

  const Sakura3DIconType({
    required this.assetPath,
    required this.fallbackIcon,
    required this.defaultLabel,
  });

  final String assetPath;
  final IconData fallbackIcon;
  final String defaultLabel;
}

/// Reusable widget that renders a unified rounded/outlined RikiPath vector
/// icon (with optional soft rounded surface badge), keeping consistent stroke
/// weights and colors across every screen.
class Sakura3DIcon extends StatelessWidget {
  const Sakura3DIcon({
    required this.type,
    this.size = 32,
    this.semanticLabel,
    this.excludeFromSemantics = true,
    this.fallbackColor,
    this.boxed,
    this.backgroundColor,
    super.key,
  });

  final Sakura3DIconType type;
  final double size;
  final String? semanticLabel;
  final bool excludeFromSemantics;
  final Color? fallbackColor;
  final bool? boxed;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final showBox = boxed ?? (size >= 32);
    final fg =
        fallbackColor ??
        (type == Sakura3DIconType.streak
            ? AppColors.streakFire
            : AppColors.textSecondary);
    final bg =
        backgroundColor ??
        (fallbackColor != null
            ? fallbackColor!.withValues(alpha: 0.12)
            : AppColors.surfaceMuted);

    final Widget content = showBox
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(
                size <= 40 ? AppRadius.compact : AppRadius.input,
              ),
            ),
            child: Center(
              child: Icon(
                type.fallbackIcon,
                size: (size * 0.48).roundToDouble(),
                color: fg,
              ),
            ),
          )
        : Center(
            child: Icon(
              type.fallbackIcon,
              size: (size <= 26 ? size * 0.88 : size * 0.56).roundToDouble(),
              color: fg,
            ),
          );

    if (excludeFromSemantics) {
      return ExcludeSemantics(
        child: SizedBox.square(dimension: size, child: content),
      );
    }

    return Semantics(
      image: true,
      label: semanticLabel ?? type.defaultLabel,
      child: SizedBox.square(dimension: size, child: content),
    );
  }
}
