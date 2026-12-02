import 'package:flutter/material.dart';
import 'package:rikipath_mobile/core/widgets/sakura_menu_icon_painter.dart';

/// Biểu tượng màu dành cho tiện ích và mục điều hướng; không dùng cho nút điều khiển.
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
}

/// Vector icon widget for utility header and profile menu rows.
/// Labels are supplied by the parent control for accessibility.
class SakuraColorfulIcon extends StatelessWidget {
  const SakuraColorfulIcon({
    required this.type,
    this.size = 28,
    this.fontSize,
    this.useEmoji = false,
    super.key,
  });

  final SakuraColorfulIconType type;
  final double size;
  final double? fontSize;
  final bool useEmoji;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: useEmoji
            ? Center(
                child: Text(
                  type.glyph,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: fontSize ?? (size * 0.94),
                    height: 1,
                    fontFamilyFallback: const <String>[
                      'Segoe UI Emoji',
                      'Segoe UI Symbol',
                      'Noto Color Emoji',
                      'Apple Color Emoji',
                    ],
                  ),
                ),
              )
            : CustomPaint(painter: SakuraMenuIconPainter(type)),
      ),
    );
  }
}
