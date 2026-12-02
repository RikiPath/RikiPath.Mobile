import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/storage/json_preference_store.dart';
import 'package:rikipath_mobile/features/writing_practice/domain/writing_practice.dart';
import 'package:rikipath_mobile/features/writing_practice/engine/kanjivg_stroke_converter.dart';

final writingStrokeDataRepositoryProvider =
    Provider<WritingStrokeDataRepository>((ref) {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 20),
          headers: const <String, Object?>{
            'Accept': 'image/svg+xml, application/json, text/plain',
          },
        ),
      );
      ref.onDispose(() => dio.close());
      return CachedNetworkWritingStrokeDataRepository(
        dio,
        ref.watch(jsonPreferenceStoreProvider),
      );
    });

abstract interface class WritingStrokeDataRepository {
  Future<String> load({
    required String character,
    required WritingScript script,
  });
}

class CachedNetworkWritingStrokeDataRepository
    implements WritingStrokeDataRepository {
  CachedNetworkWritingStrokeDataRepository(
    this._dio,
    this._cache, [
    this._assetBundle,
  ]);

  static const String _kanaAssetPath = 'assets/data/kana_strokes.json';

  final Dio _dio;
  final JsonPreferenceStore _cache;
  final AssetBundle? _assetBundle;
  Map<String, List<String>>? _kanaStrokeMap;

  AssetBundle get _bundle => _assetBundle ?? rootBundle;

  @override
  Future<String> load({
    required String character,
    required WritingScript script,
  }) async {
    final normalized = character.trim();
    if (normalized.runes.length != 1) {
      throw const WritingStrokeDataException('Unsupported character.');
    }

    final cacheKey = _cacheKey(normalized, script);
    try {
      final cached = await _cache.read(cacheKey);
      if (cached != null && _isValidStrokeData(cached)) {
        return cached;
      }
    } catch (_) {
      // A cache failure must not prevent authoritative stroke loading.
    }

    if (script == WritingScript.hiragana || script == WritingScript.katakana) {
      try {
        final kanaPaths = await _loadBundledKanaPaths(normalized);
        if (kanaPaths != null && kanaPaths.isNotEmpty) {
          final converted = KanjiVgStrokeConverter.fromStrokePaths(kanaPaths);
          if (_isValidStrokeData(converted)) {
            await _safeWriteCache(cacheKey, converted);
            return converted;
          }
        }
      } catch (_) {
        // Fall through to KanjiVG SVG fetch if bundled asset conversion fails.
      }
    }

    try {
      final svgXml = await _fetchKanjiVgSvg(normalized);
      final raw = KanjiVgStrokeConverter.fromKanjiVgSvg(svgXml);
      if (!_isValidStrokeData(raw)) {
        throw const FormatException('Invalid stroke data response.');
      }
      await _safeWriteCache(cacheKey, raw);
      return raw;
    } catch (error) {
      throw WritingStrokeDataException('Stroke data unavailable.', error);
    }
  }

  Future<List<String>?> _loadBundledKanaPaths(String character) async {
    var map = _kanaStrokeMap;
    if (map == null) {
      final rawJson = await _bundle.loadString(_kanaAssetPath);
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<Object?, Object?>) {
        throw const FormatException('Invalid kana_strokes.json format.');
      }
      final parsed = <String, List<String>>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is List<Object?>) {
          final strokes = value.whereType<String>().toList(growable: false);
          if (strokes.isNotEmpty) {
            parsed[key] = strokes;
          }
        }
      }
      _kanaStrokeMap = parsed;
      map = parsed;
    }
    return map[character];
  }

  Future<String> _fetchKanjiVgSvg(String character) async {
    Object? lastError;
    for (final uri in _kanjiVgCandidateUris(character)) {
      try {
        final response = await _dio.get<String>(
          uri,
          options: Options(
            responseType: ResponseType.plain,
            headers: const <String, Object?>{
              'Accept': 'image/svg+xml, text/plain, */*',
            },
          ),
        );
        final data = response.data;
        if (data != null && data.trim().isNotEmpty) {
          return data;
        }
      } catch (error) {
        lastError = error;
      }
    }
    throw lastError ?? const FormatException('Empty KanjiVG SVG response.');
  }

  Future<void> _safeWriteCache(String cacheKey, String raw) async {
    try {
      await _cache.write(cacheKey, raw);
    } catch (_) {
      // Practice can continue even when the local cache is unavailable.
    }
  }
}

class WritingStrokeDataException implements Exception {
  const WritingStrokeDataException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

List<String> _kanjiVgCandidateUris(String character) {
  final hex5 = character.runes.first
      .toRadixString(16)
      .toLowerCase()
      .padLeft(5, '0');
  return <String>[
    'https://cdn.jsdelivr.net/gh/KanjiVG/kanjivg@master/kanji/$hex5.svg',
    'https://raw.githubusercontent.com/KanjiVG/kanjivg/master/kanji/$hex5.svg',
  ];
}

String _cacheKey(String character, WritingScript script) {
  final hex = character.runes.first.toRadixString(16);
  return 'writing.stroke.v2.${script.name}.$hex';
}

bool _isValidStrokeData(String raw) {
  try {
    final value = jsonDecode(raw);
    if (value is! Map<String, Object?>) return false;
    final strokes = value['strokes'];
    final medians = value['medians'];
    return strokes is List<Object?> &&
        medians is List<Object?> &&
        strokes.isNotEmpty &&
        strokes.length == medians.length;
  } catch (_) {
    return false;
  }
}
