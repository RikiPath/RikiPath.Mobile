import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/features/writing_practice/domain/writing_practice.dart';
import 'package:rikipath_mobile/features/writing_practice/engine/kanjivg_stroke_converter.dart';
import 'package:rikipath_mobile/features/writing_practice/engine/writing_stroke_data_repository.dart';
import 'package:stroke_order_animator/stroke_order_animator.dart';

import '../../support/test_json_preference_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('KanjiVgStrokeConverter', () {
    test('converts bundled kana_strokes.json entries into valid StrokeOrder JSON', () async {
      final rawKanaJson = await rootBundle.loadString(
        'assets/data/kana_strokes.json',
      );
      final map = jsonDecode(rawKanaJson) as Map<String, Object?>;

      for (final ch in const <String>['あ', 'き', 'が', 'ア', 'ン', 'パ']) {
        final paths = (map[ch]! as List<Object?>).cast<String>();
        final converted = KanjiVgStrokeConverter.fromStrokePaths(paths);
        final parsed = StrokeOrder(converted);
        expect(parsed.nStrokes, paths.length, reason: 'Stroke count for $ch');
        expect(parsed.strokeOutlines.length, paths.length);
        expect(parsed.medians.length, paths.length);
        for (final median in parsed.medians) {
          expect(median.length, greaterThanOrEqualTo(2));
        }
      }
    });

    test('extracts Japanese KanjiVG strokes while ignoring StrokeNumbers', () {
      const sampleKanjiVgSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 109 109">
  <g id="kvg:StrokePaths_06728">
    <path id="kvg:06728-s1" d="M19.5,39.11c2.25,0.64,4.78,0.62,7.38,0.38c14.87-1.36,37.49-3.74,54.24-4.63c2.59-0.14,4.88,0.02,6.63,0.4"/>
    <path id="kvg:06728-s2" d="M52,10.5c1.25,1.25,2.25,3.25,2.25,5c0,6.5,0,54.75,0,75.25c0,4.5,0,7.75-0.25,9"/>
    <path id="kvg:06728-s3" d="M51.75,38.25c0,1.25-0.75,2.62-1.62,4.13C43.1,54.48,29.55,69.8,14.5,77.75"/>
    <path id="kvg:06728-s4" d="M55,38.75c4.75,5.38,22.25,23,32.71,31.34c2.49,1.99,5.54,3.88,8.54,4.91"/>
  </g>
  <g id="kvg:StrokeNumbers_06728">
    <path d="M0,0 L1,1"/>
  </g>
</svg>
''';

      final converted = KanjiVgStrokeConverter.fromKanjiVgSvg(sampleKanjiVgSvg);
      final strokeOrder = StrokeOrder(converted);

      expect(strokeOrder.nStrokes, 4);
      expect(strokeOrder.medians.length, 4);
    });
  });

  group('CachedNetworkWritingStrokeDataRepository', () {
    test('loads Kana strokes offline from bundled kana_strokes.json without Dio calls', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            fail('Unexpected HTTP request for bundled Kana: ${options.uri}');
          },
        ),
      );
      final store = TestJsonPreferenceStore();
      final repo = CachedNetworkWritingStrokeDataRepository(dio, store);

      final raw = await repo.load(
        character: 'あ',
        script: WritingScript.hiragana,
      );
      final strokeOrder = StrokeOrder(raw);
      expect(strokeOrder.nStrokes, 3);
      expect(store.writeCount, 1);
    });

    test('fetches Japanese KanjiVG SVG for Kanji and converts + caches it', () async {
      const kanjiSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 109 109">
  <g id="kvg:StrokePaths_04e00">
    <path id="kvg:04e00-s1" d="M11,54.25c3.19,0.62,6.25,0.75,9.73,0.5c20.65-1.5,50.39-5.12,68.89-5.24c3.6-0.02,5.77,0.24,7.57,0.49"/>
  </g>
</svg>
''';
      final requestedUris = <String>[];
      final dio = Dio()
        ..httpClientAdapter = _FakeSvgAdapter((options) {
          requestedUris.add(options.uri.toString());
          return ResponseBody.fromString(kanjiSvg, 200);
        });
      final store = TestJsonPreferenceStore();
      final repo = CachedNetworkWritingStrokeDataRepository(dio, store);

      final raw = await repo.load(character: '一', script: WritingScript.kanji);
      final strokeOrder = StrokeOrder(raw);

      expect(strokeOrder.nStrokes, 1);
      expect(
        requestedUris.single,
        'https://cdn.jsdelivr.net/gh/KanjiVG/kanjivg@master/kanji/04e00.svg',
      );
      expect(store.writeCount, 1);
    });
  });
}

class _FakeSvgAdapter implements HttpClientAdapter {
  _FakeSvgAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _handler(options);

  @override
  void close({bool force = false}) {}
}
