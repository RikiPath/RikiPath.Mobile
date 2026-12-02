import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:svg_path_parser/svg_path_parser.dart';

/// Converts KanjiVG center-line SVG paths (109x109 viewBox, y-down) into the
/// MakeMeAHanzi JSON schema (`{"strokes": [...], "medians": [...]}` in
/// 1024-unit coordinates with y-up baseline at y = 900) consumed by
/// `stroke_order_animator`'s `StrokeOrder`.
abstract final class KanjiVgStrokeConverter {
  static const double _scale = 1024.0 / 109.0;
  static const double _halfWidth = 30.0;
  static const double _sampleStep = 1.1;
  static const int _capSegments = 8;
  static const int _medianPoints = 14;

  static final RegExp _strokeNumbersGroupRegex = RegExp(
    r'<g\b[^>]*\bid\s*=\s*["\x27][^"\x27]*StrokeNumbers[^"\x27]*["\x27][\s\S]*?</g>',
    caseSensitive: false,
  );
  static final RegExp _pathTagRegex = RegExp(r'<path\b([^>]*)/?>');
  static final RegExp _dAttrRegex = RegExp(
    r'''(?:^|\s)d\s*=\s*["']([^"']+)["']''',
  );

  /// Extracts ordered stroke center-line `d` strings from a KanjiVG SVG document.
  static List<String> extractKanjiVgStrokePaths(String svgXml) {
    final cleaned = svgXml.replaceAll(_strokeNumbersGroupRegex, '');
    final paths = <String>[];
    for (final match in _pathTagRegex.allMatches(cleaned)) {
      final attrs = match.group(1) ?? '';
      final dMatch = _dAttrRegex.firstMatch(attrs);
      final d = dMatch?.group(1)?.trim();
      if (d != null && d.isNotEmpty) {
        paths.add(d);
      }
    }
    if (paths.isEmpty) {
      throw const FormatException('No stroke paths found in KanjiVG SVG.');
    }
    return paths;
  }

  /// Converts a KanjiVG SVG XML document into MakeMeAHanzi-compatible JSON.
  static String fromKanjiVgSvg(String svgXml) {
    final paths = extractKanjiVgStrokePaths(svgXml);
    return fromStrokePaths(paths);
  }

  /// Converts KanjiVG center-line SVG `d` strings into MakeMeAHanzi-compatible JSON.
  static String fromStrokePaths(List<String> centerLinePaths) {
    if (centerLinePaths.isEmpty) {
      throw const FormatException('Stroke path list is empty.');
    }
    final strokes = <String>[];
    final medians = <List<List<int>>>[];
    for (final rawPath in centerLinePaths) {
      final sampled = _sampleCenterLinePath(rawPath);
      strokes.add(_outlinePath(sampled));
      medians.add(_medianOf(sampled));
    }
    return jsonEncode(<String, Object?>{
      'strokes': strokes,
      'medians': medians,
    });
  }

  static List<Offset> _sampleCenterLinePath(String d) {
    final path = parseSvgPath(d);
    final points = <Offset>[];

    for (final metric in path.computeMetrics()) {
      final length = metric.length;
      if (length <= 0) {
        final tangent = metric.getTangentForOffset(0);
        if (tangent != null) {
          points.add(_toMakeMeAHanziPoint(tangent.position));
        }
        continue;
      }
      final count = math.max(2, (length / _sampleStep).ceil());
      for (var i = 0; i <= count; i++) {
        final offset = (length * i) / count;
        final tangent = metric.getTangentForOffset(offset);
        if (tangent != null) {
          points.add(_toMakeMeAHanziPoint(tangent.position));
        }
      }
    }

    if (points.isEmpty) {
      final bounds = path.getBounds();
      final fallback = _toMakeMeAHanziPoint(bounds.center);
      return <Offset>[fallback, fallback + const Offset(1.0, 0.0)];
    }
    if (points.length == 1) {
      return <Offset>[points.first, points.first + const Offset(1.0, 0.0)];
    }
    return points;
  }

  static Offset _toMakeMeAHanziPoint(Offset kanjiVgPoint) {
    return Offset(
      kanjiVgPoint.dx * _scale,
      900.0 - kanjiVgPoint.dy * _scale,
    );
  }

  static Offset _unitNormal(List<Offset> points, int index) {
    final a = points[math.max(0, index - 1)];
    final b = points[math.min(points.length - 1, index + 1)];
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final rawLength = math.sqrt(dx * dx + dy * dy);
    final len = rawLength == 0.0 ? 1.0 : rawLength;
    return Offset(-dy / len, dx / len);
  }

  static double _fmt(double value) => (value * 10).round() / 10;

  static String _outlinePath(List<Offset> points) {
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final normal = _unitNormal(points, i);
      left.add(points[i] + normal * _halfWidth);
      right.add(points[i] - normal * _halfWidth);
    }

    List<Offset> cap(Offset center, Offset normal, double from) {
      final base = math.atan2(normal.dy, normal.dx) + from;
      final arc = <Offset>[];
      for (var k = 1; k < _capSegments; k++) {
        final angle = base - (math.pi * k) / _capSegments;
        arc.add(
          Offset(
            center.dx + math.cos(angle) * _halfWidth,
            center.dy + math.sin(angle) * _halfWidth,
          ),
        );
      }
      return arc;
    }

    final ring = <Offset>[
      ...left,
      ...cap(points.last, _unitNormal(points, points.length - 1), 0.0),
      ...right.reversed,
      ...cap(points.first, _unitNormal(points, 0), math.pi),
    ];

    final commands = ring
        .map((p) => '${_fmt(p.dx)} ${_fmt(p.dy)}')
        .join(' L ');
    return 'M $commands Z';
  }

  static List<List<int>> _medianOf(List<Offset> points) {
    final n = math.min(_medianPoints, points.length);
    final median = <List<int>>[];
    for (var i = 0; i < n; i++) {
      final index = ((i * (points.length - 1)) / math.max(1, n - 1)).round();
      final p = points[index];
      median.add(<int>[p.dx.round(), p.dy.round()]);
    }
    return median;
  }
}
