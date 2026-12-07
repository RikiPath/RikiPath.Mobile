import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';

/// Biểu tượng màu dành cho tiện ích và mục điều hướng; hiển thị thống nhất theo
/// hệ thống icon vector bo tròn của RikiPath.
enum SakuraColorfulIconType {
  streak('🔥'),
  trophy('🏆'),
  notifications('🔔'),
  calendar('🗓️'),
  learningGoal('🎯'),
  placementTest('📋'),
  learningProgress('📊'),
  consultation('🧑‍🏫'),
  mentorApplication('🎓'),
  editProfile('🪪'),
  settings('⚙️'),
  logout('↪️'),
  security('🛡️'),
  password('🔐'),
  language('🌐'),
  email('📨'),
  examDate('📆'),
  studyTime('⏱️'),
  studySprout('🌱'),
  studyBalance('⚖️'),
  studyFlame('🔥'),
  studyBook('📖'),
  studyLightning('⚡'),
  studyCustomClock('🕒'),
  certificateMedal('🏅');

  const SakuraColorfulIconType(this.glyph);

  final String glyph;

  bool get emojiOnly => this == streak || this == trophy || this == calendar;

  /// Biểu tượng vector bo tròn/nét mảnh thống nhất trên toàn bộ ứng dụng.
  IconData get vectorIcon => switch (this) {
    streak || studyFlame => Icons.local_fire_department_rounded,
    trophy || certificateMedal => Icons.emoji_events_outlined,
    notifications => Icons.notifications_none_rounded,
    calendar || examDate => Icons.calendar_month_outlined,
    learningGoal => Icons.track_changes_outlined,
    placementTest => Icons.assignment_turned_in_outlined,
    learningProgress => Icons.insights_outlined,
    consultation => Icons.school_outlined,
    mentorApplication => Icons.workspace_premium_outlined,
    editProfile => Icons.person_outline_rounded,
    settings => Icons.settings_outlined,
    logout => Icons.logout_rounded,
    security => Icons.shield_outlined,
    password => Icons.lock_outline_rounded,
    language => Icons.language_rounded,
    email => Icons.alternate_email_rounded,
    studyTime || studyCustomClock => Icons.schedule_rounded,
    studySprout => Icons.spa_outlined,
    studyBalance => Icons.balance_rounded,
    studyBook => Icons.menu_book_outlined,
    studyLightning => Icons.bolt_rounded,
  };

  /// Màu ngữ nghĩa tương ứng cho [vectorIcon].
  Color get vectorColor => switch (this) {
    streak || studyFlame => AppColors.streakFire,
    trophy || certificateMedal => AppColors.warningAccent,
    logout => AppColors.errorText,
    learningGoal || consultation || security => AppColors.brandPrimary,
    _ => AppColors.textSecondary,
  };
}

/// Hiển thị biểu tượng vector thống nhất cho header, menu cài đặt và thẻ tiện ích.
/// Label truy cập được cung cấp bởi nút hoặc tile bao ngoài, tránh đọc lặp icon.
class SakuraColorfulIcon extends StatelessWidget {
  const SakuraColorfulIcon({
    required this.type,
    this.size = 28,
    this.fontSize,
    this.useEmoji = false,
    this.vector = true,
    this.color,
    this.boxed = false,
    this.backgroundColor,
    super.key,
  });

  final SakuraColorfulIconType type;
  final double size;
  final double? fontSize;

  /// Giữ lại để tương thích ngược; toàn bộ giao diện hiện render vector đồng nhất.
  final bool useEmoji;

  /// Giữ lại để tương thích ngược; mặc định bật đồng nhất hệ thống icon vector.
  final bool vector;

  /// Tùy chỉnh màu của biểu tượng vector.
  final Color? color;

  /// Bọc biểu tượng trong nền bo góc đồng bộ với các mục danh sách/tiện ích.
  final bool boxed;

  /// Tùy chỉnh màu nền khi [boxed] là `true`.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? type.vectorColor;
    if (boxed) {
      return ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: backgroundColor ?? AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(
                size <= 38 ? AppRadius.compact : AppRadius.input,
              ),
            ),
            child: Center(
              child: Icon(
                type.vectorIcon,
                size: fontSize ?? (size * 0.5),
                color: fg,
              ),
            ),
          ),
        ),
      );
    }

    final glyphSize = fontSize ?? (size <= 26 ? size : (size * 0.72));
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Icon(
            type.vectorIcon,
            size: glyphSize,
            color: fg,
          ),
        ),
      ),
    );
  }
}
