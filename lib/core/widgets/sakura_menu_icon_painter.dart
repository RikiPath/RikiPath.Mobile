import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rikipath_mobile/core/widgets/sakura_colorful_icon.dart';

/// Một họ vector 2D đa sắc thống nhất cho menu Profile và Settings.
class SakuraMenuIconPainter extends CustomPainter {
  const SakuraMenuIconPainter(this.type);

  final SakuraColorfulIconType type;

  static const coral = Color(0xFFE05A7A);
  static const red = Color(0xFFD9555D);
  static const blue = Color(0xFF568ED9);
  static const teal = Color(0xFF45AFA5);
  static const violet = Color(0xFF9275C6);
  static const gold = Color(0xFFF2B447);
  static const ink = Color(0xFF3C4857);
  static const cream = Color(0xFFFFF7EA);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);

    Paint fill(Color color) => Paint()..color = color;
    Paint stroke(Color color, [double width = 3]) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void circle(double x, double y, double radius, Color color) =>
        canvas.drawCircle(Offset(x, y), radius, fill(color));
    void rounded(
      double x,
      double y,
      double w,
      double h,
      double r,
      Color color,
    ) => canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      fill(color),
    );
    void line(
      double x1,
      double y1,
      double x2,
      double y2,
      Color color, [
      double width = 3,
    ]) => canvas.drawLine(Offset(x1, y1), Offset(x2, y2), stroke(color, width));
    void path(
      List<Offset> points,
      Color color, {
      bool close = true,
      double? width,
    }) {
      final p = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        p.lineTo(point.dx, point.dy);
      }
      if (close) p.close();
      canvas.drawPath(p, width == null ? fill(color) : stroke(color, width));
    }

    switch (type) {
      case SakuraColorfulIconType.learningGoal:
        circle(23, 25, 19, coral);
        circle(23, 25, 13, Colors.white);
        circle(23, 25, 8, coral);
        circle(23, 25, 3, gold);
        line(24, 24, 40, 8, blue, 3.5);
        path([
          const Offset(36, 6),
          const Offset(43, 5),
          const Offset(42, 12),
        ], blue);
      case SakuraColorfulIconType.placementTest:
        rounded(9, 8, 30, 36, 4, blue);
        rounded(12, 11, 24, 30, 2, cream);
        rounded(17, 5, 14, 7, 3, coral);
        for (final y in [19.0, 27.0, 35.0]) {
          line(22, y, 32, y, blue, 2);
          path(
            [Offset(15, y), Offset(17, y + 2), Offset(20, y - 2)],
            teal,
            close: false,
            width: 2.3,
          );
        }
      case SakuraColorfulIconType.learningProgress:
        line(7, 41, 42, 41, ink, 2.2);
        rounded(10, 28, 7, 13, 1.5, gold);
        rounded(21, 21, 7, 20, 1.5, teal);
        rounded(32, 12, 7, 29, 1.5, blue);
        path(
          [const Offset(12, 24), const Offset(24, 16), const Offset(36, 8)],
          coral,
          close: false,
          width: 2.5,
        );
        circle(36, 8, 2.5, coral);
      case SakuraColorfulIconType.consultation:
        rounded(12, 7, 31, 22, 8, violet);
        path([
          const Offset(31, 27),
          const Offset(33, 34),
          const Offset(38, 27),
        ], violet);
        for (final x in [21.0, 28.0, 35.0]) {
          circle(x, 18, 2, Colors.white);
        }
        circle(13, 30, 6, coral);
        rounded(4, 37, 18, 7, 4, teal);
      case SakuraColorfulIconType.mentorApplication:
        path([
          const Offset(4, 18),
          const Offset(24, 9),
          const Offset(44, 18),
          const Offset(24, 27),
        ], violet);
        rounded(13, 25, 22, 9, 4, blue);
        line(39, 20, 39, 36, gold, 2.7);
        circle(39, 38, 3, gold);
        rounded(18, 36, 12, 5, 2, coral);
      case SakuraColorfulIconType.editProfile:
        circle(18, 17, 8, blue);
        rounded(7, 29, 22, 12, 6, teal);
        canvas.save();
        canvas.translate(32, 33);
        canvas.rotate(-math.pi / 4);
        rounded(-4, -12, 8, 20, 2, coral);
        rounded(-4, -12, 8, 4, 1, gold);
        path([
          const Offset(-4, 8),
          const Offset(4, 8),
          const Offset(0, 14),
        ], gold);
        canvas.restore();
      case SakuraColorfulIconType.settings:
        final gear = <Offset>[];
        for (var i = 0; i < 24; i++) {
          final angle = i * math.pi / 12 - math.pi / 2;
          final radius = i % 3 == 0 || i % 3 == 1 ? 20.0 : 15.0;
          gear.add(
            Offset(
              24 + radius * math.cos(angle),
              24 + radius * math.sin(angle),
            ),
          );
        }
        path(gear, violet);
        circle(24, 24, 9, Colors.white);
        circle(24, 24, 5, teal);
      case SakuraColorfulIconType.logout:
        final frame = Path()
          ..moveTo(22, 7)
          ..lineTo(11, 7)
          ..quadraticBezierTo(7, 7, 7, 11)
          ..lineTo(7, 37)
          ..quadraticBezierTo(7, 41, 11, 41)
          ..lineTo(22, 41);
        canvas.drawPath(frame, stroke(red, 4));
        line(18, 24, 39, 24, coral, 4);
        path(
          [const Offset(32, 17), const Offset(40, 24), const Offset(32, 31)],
          coral,
          close: false,
          width: 4,
        );
      case SakuraColorfulIconType.security:
        path([
          const Offset(24, 4),
          const Offset(41, 11),
          const Offset(38, 30),
          const Offset(24, 44),
          const Offset(10, 30),
          const Offset(7, 11),
        ], blue);
        path(
          [const Offset(16, 24), const Offset(22, 30), const Offset(33, 18)],
          Colors.white,
          close: false,
          width: 4,
        );
        circle(34, 11, 3, teal);
      case SakuraColorfulIconType.password:
        final shackle = Path()
          ..moveTo(14, 22)
          ..lineTo(14, 16)
          ..arcToPoint(const Offset(34, 16), radius: const Radius.circular(10))
          ..lineTo(34, 22);
        canvas.drawPath(shackle, stroke(blue, 4));
        rounded(9, 21, 30, 23, 5, gold);
        circle(24, 31, 3, ink);
        rounded(22.5, 32, 3, 6, 1, ink);
      case SakuraColorfulIconType.language:
        circle(24, 24, 20, blue);
        circle(24, 24, 17, const Color(0xFFD8F5F5));
        canvas.drawOval(Rect.fromLTWH(15, 7, 18, 34), stroke(teal, 2.3));
        line(7, 24, 41, 24, blue, 2.3);
        line(10, 16, 38, 16, teal, 1.8);
        line(10, 32, 38, 32, teal, 1.8);
      case SakuraColorfulIconType.email:
        rounded(5, 11, 38, 27, 5, blue);
        path(
          [const Offset(7, 14), const Offset(24, 27), const Offset(41, 14)],
          Colors.white,
          close: false,
          width: 3.2,
        );
        circle(37, 35, 6, coral);
      case SakuraColorfulIconType.examDate:
        rounded(6, 8, 36, 34, 4, blue);
        rounded(9, 18, 30, 21, 1, Colors.white);
        rounded(6, 8, 36, 12, 4, coral);
        line(15, 5, 15, 14, gold, 3.2);
        line(33, 5, 33, 14, gold, 3.2);
        for (final x in [17.0, 25.0, 33.0]) {
          for (final y in [26.0, 33.0]) {
            circle(x, y, 2, teal);
          }
        }
      case SakuraColorfulIconType.studyTime:
        circle(24, 24, 20, teal);
        circle(24, 24, 16, Colors.white);
        line(24, 24, 24, 13, blue, 3.4);
        line(24, 24, 33, 29, blue, 3.4);
        circle(24, 24, 2.5, gold);
      case SakuraColorfulIconType.studySprout:
        // Soft Green Sprout / Twin Fresh Leaves (15 min/day - Nhẹ nhàng)
        const leafGreen = Color(0xFF2EA968);
        const leafLight = Color(0xFF67D494);
        const stemGreen = Color(0xFF238651);
        // Soil mound / base arc
        rounded(14, 38, 20, 4.5, 2.2, const Color(0xFFD6EADF));
        // Central stem
        final stem = Path()
          ..moveTo(24, 39)
          ..quadraticBezierTo(24, 26, 24, 17);
        canvas.drawPath(stem, stroke(stemGreen, 3.4));
        // Left leaf
        final leftLeaf = Path()
          ..moveTo(24, 27)
          ..cubicTo(11, 26, 7, 15, 11, 10)
          ..cubicTo(18, 9, 24, 17, 24, 27)
          ..close();
        canvas.drawPath(leftLeaf, fill(leafGreen));
        line(22, 24, 13, 14, Colors.white.withValues(alpha: 0.7), 1.8);
        // Right leaf
        final rightLeaf = Path()
          ..moveTo(24, 23)
          ..cubicTo(36, 22, 41, 12, 37, 7)
          ..cubicTo(29, 6, 24, 14, 24, 23)
          ..close();
        canvas.drawPath(rightLeaf, fill(leafLight));
        line(26, 20, 34, 11, Colors.white.withValues(alpha: 0.75), 1.8);
      case SakuraColorfulIconType.studyBalance:
        // Soft Blue Balance Scale (30 min/day - Cân bằng)
        const scaleBlue = Color(0xFF4282D6);
        const scaleSky = Color(0xFF7CB2F4);
        // Base pedestal
        rounded(15, 39, 18, 4.5, 2.2, scaleBlue);
        line(24, 11, 24, 39, scaleBlue, 3.2);
        // Crossbeam
        line(9, 16, 39, 16, scaleBlue, 3.0);
        circle(24, 11, 3.8, gold);
        // Left strings & pan
        line(12, 16, 8, 27, scaleSky, 2.0);
        line(12, 16, 16, 27, scaleSky, 2.0);
        final leftPan = Path()
          ..moveTo(6, 27)
          ..quadraticBezierTo(12, 34, 18, 27)
          ..close();
        canvas.drawPath(leftPan, fill(scaleBlue));
        // Right strings & pan
        line(36, 16, 32, 27, scaleSky, 2.0);
        line(36, 16, 40, 27, scaleSky, 2.0);
        final rightPan = Path()
          ..moveTo(30, 27)
          ..quadraticBezierTo(36, 34, 42, 27)
          ..close();
        canvas.drawPath(rightPan, fill(scaleBlue));
      case SakuraColorfulIconType.studyFlame:
        // Warm Orange Flame (45 min/day - Tích cực)
        const flameOrange = Color(0xFFF06E28);
        const flameAmber = Color(0xFFFFB238);
        final outerFlame = Path()
          ..moveTo(24, 5)
          ..cubicTo(33, 14, 40, 22, 38, 32)
          ..cubicTo(36, 40, 30, 43, 24, 43)
          ..cubicTo(17, 43, 10, 38, 10, 30)
          ..cubicTo(10, 22, 16, 17, 18, 13)
          ..cubicTo(19, 17, 20, 19, 22, 19)
          ..cubicTo(20, 13, 21, 8, 24, 5)
          ..close();
        canvas.drawPath(outerFlame, fill(flameOrange));
        final innerFlame = Path()
          ..moveTo(25, 18)
          ..cubicTo(30, 23, 33, 28, 31, 35)
          ..cubicTo(30, 39, 27, 41, 24, 41)
          ..cubicTo(20, 41, 17, 38, 17, 33)
          ..cubicTo(17, 27, 21, 23, 25, 18)
          ..close();
        canvas.drawPath(innerFlame, fill(flameAmber));
        circle(24, 36, 3.5, cream);
      case SakuraColorfulIconType.studyBook:
        // Soft Purple Open Study Book (60 min/day - Chuyên sâu)
        const bookPurple = Color(0xFF7E57C2);
        const bookLavender = Color(0xFFEDE7F6);
        // Outer cover
        rounded(6, 12, 36, 28, 4, bookPurple);
        // Left page
        final leftPage = Path()
          ..moveTo(24, 14)
          ..quadraticBezierTo(16, 11, 9, 13)
          ..lineTo(9, 36)
          ..quadraticBezierTo(16, 34, 24, 37)
          ..close();
        canvas.drawPath(leftPage, fill(Colors.white));
        // Right page
        final rightPage = Path()
          ..moveTo(24, 14)
          ..quadraticBezierTo(32, 11, 39, 13)
          ..lineTo(39, 36)
          ..quadraticBezierTo(32, 34, 24, 37)
          ..close();
        canvas.drawPath(rightPage, fill(bookLavender));
        // Spine & text lines
        line(24, 14, 24, 38, bookPurple, 2.2);
        for (final y in [19.0, 24.0, 29.0]) {
          line(12, y, 20, y, const Color(0xFF9E82D8), 2.0);
          line(28, y, 36, y, const Color(0xFF9E82D8), 2.0);
        }
        // Sakura ribbon bookmark
        path([
          const Offset(31, 12),
          const Offset(35, 12),
          const Offset(35, 23),
          const Offset(33, 20),
          const Offset(31, 23),
        ], coral);
      case SakuraColorfulIconType.studyLightning:
        // Warm Yellow / Amber Lightning Energy (90 min/day - Chuyên tâm)
        const boltAmber = Color(0xFFF59E0B);
        const boltGold = Color(0xFFFBBF24);
        circle(24, 24, 19, const Color(0xFFFEF3C7));
        final bolt = Path()
          ..moveTo(27, 5)
          ..lineTo(11, 26)
          ..lineTo(23, 26)
          ..lineTo(19, 43)
          ..lineTo(37, 21)
          ..lineTo(25, 21)
          ..close();
        canvas.drawPath(bolt, fill(boltAmber));
        final highlightBolt = Path()
          ..moveTo(26, 9)
          ..lineTo(14, 24)
          ..lineTo(23, 24)
          ..lineTo(21, 35)
          ..lineTo(33, 22)
          ..lineTo(24, 22)
          ..close();
        canvas.drawPath(highlightBolt, fill(boltGold));
      case SakuraColorfulIconType.studyCustomClock:
        // Sakura Pink Clock / Time Adjustment (Thời gian tùy chỉnh)
        const sakuraPink = Color(0xFFE5577F);
        const sakuraSoft = Color(0xFFFCE7EE);
        circle(23, 25, 17, sakuraPink);
        circle(23, 25, 13.5, sakuraSoft);
        // Hour ticks
        line(23, 13.5, 23, 15.5, sakuraPink, 2.0);
        line(23, 34.5, 23, 36.5, sakuraPink, 2.0);
        line(11.5, 25, 13.5, 25, sakuraPink, 2.0);
        line(32.5, 25, 34.5, 25, sakuraPink, 2.0);
        // Clock hands
        line(23, 25, 23, 17, sakuraPink, 2.8);
        line(23, 25, 30, 28, ink, 2.6);
        circle(23, 25, 2.5, gold);
        // Top crown & adjustment badge
        rounded(19, 5, 8, 3.2, 1.5, gold);
        circle(36, 13, 6.5, gold);
        line(36, 10, 36, 16, Colors.white, 2.2);
        line(33, 13, 39, 13, Colors.white, 2.2);
      case SakuraColorfulIconType.certificateMedal:
        // Gold & Sakura Certificate Medal
        path([
          const Offset(16, 26),
          const Offset(12, 42),
          const Offset(18, 38),
          const Offset(22, 43),
          const Offset(23, 28),
        ], coral);
        path([
          const Offset(32, 26),
          const Offset(36, 42),
          const Offset(30, 38),
          const Offset(26, 43),
          const Offset(25, 28),
        ], coral);
        circle(24, 19, 13, gold);
        circle(24, 19, 9.5, const Color(0xFFFFE082));
        path(
          [const Offset(20, 19), const Offset(23, 22), const Offset(29, 16)],
          coral,
          close: false,
          width: 2.8,
        );
      case SakuraColorfulIconType.notifications:
        final bell = Path()
          ..moveTo(11, 34)
          ..lineTo(15, 28)
          ..lineTo(15, 19)
          ..arcToPoint(const Offset(33, 19), radius: const Radius.circular(9))
          ..lineTo(33, 28)
          ..lineTo(37, 34)
          ..close();
        canvas.drawPath(bell, fill(gold));
        rounded(8, 34, 32, 4, 2, blue);
        circle(24, 41, 3, coral);
      case SakuraColorfulIconType.streak:
        final outerFlame = Path()
          ..moveTo(25, 6)
          ..cubicTo(32, 13, 37, 20, 37, 28)
          ..cubicTo(37, 36, 31, 42, 24, 42)
          ..cubicTo(17, 42, 11, 36, 11, 28)
          ..cubicTo(11, 22, 15, 16, 19, 13)
          ..cubicTo(18, 17, 20, 20, 22, 21)
          ..cubicTo(21, 15, 22, 10, 25, 6)
          ..close();
        canvas.drawPath(outerFlame, fill(const Color(0xFFE05324)));
        final innerFlame = Path()
          ..moveTo(25, 20)
          ..cubicTo(29, 24, 31, 28, 31, 32)
          ..cubicTo(31, 36.5, 28, 39, 24, 39)
          ..cubicTo(20, 39, 17, 36.5, 17, 32)
          ..cubicTo(17, 28, 20, 24, 25, 20)
          ..close();
        canvas.drawPath(innerFlame, fill(gold));
      case SakuraColorfulIconType.trophy:
        rounded(15, 38, 18, 4, 2, ink);
        rounded(21, 31, 6, 8, 1.5, gold);
        path([
          const Offset(14, 10),
          const Offset(34, 10),
          const Offset(32, 25),
          const Offset(24, 32),
          const Offset(16, 25),
        ], gold);
        path(
          [const Offset(14, 14), const Offset(8, 14), const Offset(10, 22), const Offset(15, 23)],
          gold,
          close: false,
          width: 2.6,
        );
        path(
          [const Offset(34, 14), const Offset(40, 14), const Offset(38, 22), const Offset(33, 23)],
          gold,
          close: false,
          width: 2.6,
        );
        line(19, 17, 29, 17, cream, 2.2);
      case SakuraColorfulIconType.calendar:
        rounded(7, 11, 34, 31, 5, cream);
        rounded(7, 11, 34, 11, 5, coral);
        line(16, 7, 16, 15, ink, 3);
        line(32, 7, 32, 15, ink, 3);
        rounded(14, 27, 6, 6, 1.5, coral);
        rounded(23, 27, 6, 6, 1.5, blue);
        rounded(32, 27, 5, 6, 1.5, teal);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SakuraMenuIconPainter oldDelegate) =>
      oldDelegate.type != type;
}
