import 'package:rikipath_mobile/core/network/json_read_helpers.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review.dart';
import 'package:rikipath_mobile/features/practice/domain/srs_v2.dart';

abstract final class SrsV2Mapper {
  static SrsSummary readSummaryEnvelope(Object? body) {
    final map = readEnvelopeObject(body);
    return SrsSummary(
      totalCards: readIntOrZero(map, 'totalCards'),
      activeCards: readIntOrZero(map, 'activeCards'),
      suspendedCards: readIntOrZero(map, 'suspendedCards'),
      archivedCards: readIntOrZero(map, 'archivedCards'),
      dueTodayCount: readIntOrZero(map, 'dueTodayCount'),
      totalDueCards: readIntOrZero(map, 'totalDueCards'),
      rawDueNowCount: readIntOrZero(map, 'rawDueNowCount'),
      dueLaterTodayCount: readIntOrZero(map, 'dueLaterTodayCount'),
      newCount: readIntOrZero(map, 'newCount'),
      learningCount: readIntOrZero(map, 'learningCount'),
      relearningCount: readIntOrZero(map, 'relearningCount'),
      reviewCount: readIntOrZero(map, 'reviewCount'),
      masteredCount: readIntOrZero(map, 'masteredCount'),
      reviewedTodayCount: readIntOrZero(map, 'reviewedTodayCount'),
      correctTodayCount: readIntOrZero(map, 'correctTodayCount'),
      todayAccuracyPercent: readDoubleOrZero(map, 'todayAccuracyPercent'),
      currentStreakDays: readIntOrZero(map, 'currentStreakDays'),
      longestStreakDays: readIntOrZero(map, 'longestStreakDays'),
      preferredReviewMode: SrsStudyMode.fromApi(
        readOptionalString(map, 'preferredReviewMode'),
      ),
      dailyNewLimit: readIntOrZero(map, 'dailyNewLimit'),
      dailyReviewLimit: readIntOrZero(map, 'dailyReviewLimit'),
      hasActiveSession: readBoolOrFalse(map, 'hasActiveSession'),
      activeSessionKey: _nullableGuidOrString(map['activeSessionKey']),
      activeSessionStudyMode: readOptionalString(map, 'activeSessionStudyMode'),
      activeSessionPendingCount: readIntOrZero(
        map,
        'activeSessionPendingCount',
      ),
      hasActivePracticeSession: readBoolOrFalse(
        map,
        'hasActivePracticeSession',
      ),
      activePracticeSessionKey: _nullableGuidOrString(
        map['activePracticeSessionKey'],
      ),
      activePracticeSessionPendingCount: readIntOrZero(
        map,
        'activePracticeSessionPendingCount',
      ),
      forecastNext7Days: _objectList(map['forecastNext7Days'])
          .map(
            (d) => SrsForecastDay(
              date: readStringOrEmpty(d, 'date'),
              label: readStringOrEmpty(d, 'label'),
              dueCount: readIntOrZero(d, 'dueCount'),
              dueNowCount: readIntOrZero(d, 'dueNowCount'),
              dueLaterCount: readIntOrZero(d, 'dueLaterCount'),
              reviewedCount: readIntOrZero(d, 'reviewedCount'),
              status: readOptionalString(d, 'status') ?? 'None',
            ),
          )
          .toList(growable: false),
    );
  }

  static List<SrsCalendarDay> readCalendarEnvelope(Object? body) {
    return readEnvelopeList(body)
        .map(
          (d) => SrsCalendarDay(
            date: readStringOrEmpty(d, 'date'),
            reviewedCount: readIntOrZero(d, 'reviewedCount'),
            rememberedCount: readIntOrZero(d, 'rememberedCount'),
            dueScheduledCount: readIntOrZero(d, 'dueScheduledCount'),
            dueNowCount: readIntOrZero(d, 'dueNowCount'),
            dueLaterCount: readIntOrZero(d, 'dueLaterCount'),
            status: readOptionalString(d, 'status') ?? 'None',
          ),
        )
        .toList(growable: false);
  }

  static SrsUserPreferences readPreferencesEnvelope(Object? body) {
    final map = readEnvelopeObject(body);
    return SrsUserPreferences(
      autoEnrollAfterLesson: readBoolOrFalse(map, 'autoEnrollAfterLesson'),
      dailyNewLimit: readIntOrZero(map, 'dailyNewLimit'),
      dailyReviewLimit: readIntOrZero(map, 'dailyReviewLimit'),
      preferredReviewMode: SrsStudyMode.fromApi(
        readOptionalString(map, 'preferredReviewMode'),
      ),
      autoPlayAudio: readOptionalBool(map, 'autoPlayAudio') ?? true,
      showFuriganaHint: readOptionalBool(map, 'showFuriganaHint') ?? true,
      dailyReminderEnabled:
          readOptionalBool(map, 'dailyReminderEnabled') ?? true,
      reminderHour: readIntOrZero(map, 'reminderHour'),
      reminderMinute: readIntOrZero(map, 'reminderMinute'),
      reminderFrequency:
          readOptionalString(map, 'reminderFrequency') ?? 'Daily',
      timezoneId: readOptionalString(map, 'timezoneId') ?? 'Asia/Ho_Chi_Minh',
      preferredLocale: readOptionalString(map, 'preferredLocale') ?? 'vi',
    );
  }

  static SrsCardLibraryPage readCardLibraryEnvelope(Object? body) {
    final map = readEnvelopeObject(body);
    return SrsCardLibraryPage(
      totalCount: readIntOrZero(map, 'totalCount'),
      items: _objectList(map['items']).map(cardFromJson).toList(growable: false),
    );
  }

  static SrsReviewSession readSessionEnvelope(Object? body) {
    final map = readEnvelopeObject(body);
    return sessionFromJson(map);
  }

  static SrsReviewSession? readNullableSessionEnvelope(Object? body) {
    if (body is Map<Object?, Object?> && body['result'] == null) {
      return null;
    }
    return readSessionEnvelope(body);
  }

  static SrsReviewSession sessionFromJson(Map<String, Object?> map) {
    final kindRaw = (readOptionalString(map, 'sessionKind') ?? 'scheduled')
        .toLowerCase();
    return SrsReviewSession(
      sessionKey: _nullableGuidOrString(map['sessionKey']) ?? '',
      studyMode: SrsStudyMode.fromApi(readOptionalString(map, 'studyMode')),
      sessionKind: kindRaw == 'practice'
          ? SrsSessionKind.practice
          : SrsSessionKind.scheduled,
      status: readOptionalString(map, 'status') ?? 'Active',
      totalInitialCards: readIntOrZero(map, 'totalInitialCards'),
      reviewedCount: readIntOrZero(map, 'reviewedCount'),
      rememberedCount: readIntOrZero(map, 'rememberedCount'),
      forgotCount: readIntOrZero(map, 'forgotCount'),
      pendingItems: _objectList(
        map['pendingItems'],
      ).map(cardFromJson).toList(growable: false),
    );
  }

  static SrsCardItem cardFromJson(Map<String, Object?> map) {
    final contentTypeRaw = _readEnumOrString(map['contentType']);
    final contentType = switch (contentTypeRaw.toLowerCase()) {
      'vocabulary' || '0' => DailyReviewContentType.vocabulary,
      'kanji' || '1' => DailyReviewContentType.kanji,
      'grammar' || '2' => DailyReviewContentType.grammar,
      _ => DailyReviewContentType.custom,
    };
    final previewsMap = _nullableMap(map['intervalPreviews']);
    return SrsCardItem(
      reviewCardId: readRequiredPositiveInt(map, 'reviewCardId'),
      contentType: contentType,
      cardType: readOptionalString(map, 'cardType') ?? contentTypeRaw,
      term: readStringOrEmpty(map, 'term'),
      reading: readOptionalString(map, 'reading'),
      meaning: readOptionalString(map, 'meaning') ??
          readStringOrEmpty(map, 'backText'),
      backText: readStringOrEmpty(map, 'backText'),
      exampleSentence: readOptionalString(map, 'exampleSentence'),
      exampleMeaning: readOptionalString(map, 'exampleMeaning'),
      note: readOptionalString(map, 'note'),
      jlptLevel: readOptionalString(map, 'jlptLevel'),
      audioUrl: readOptionalString(map, 'audioUrl'),
      status: _readEnumOrString(map['status'], fallback: 'Active'),
      learningState: _readEnumOrString(map['learningState'], fallback: 'New'),
      sourceType: readOptionalString(map, 'sourceType') ?? 'Manual',
      repetitions: readIntOrZero(map, 'repetitions'),
      intervalDays: readIntOrZero(map, 'intervalDays'),
      easeFactor: readDoubleOrZero(map, 'easeFactor') == 0
          ? 2.5
          : readDoubleOrZero(map, 'easeFactor'),
      assignedStudyMode: SrsStudyMode.fromApi(
        readOptionalString(map, 'assignedStudyMode'),
      ),
      mcqOptions: _objectList(map['mcqOptions'])
          .map(
            (o) => SrsMcqOption(
              optionKey: readStringOrEmpty(o, 'optionKey'),
              text: readStringOrEmpty(o, 'text'),
              subText: readOptionalString(o, 'subText'),
            ),
          )
          .toList(growable: false),
      intervalPreviews: previewsMap == null
          ? null
          : SrsIntervalPreview(
              againLabel:
                  readOptionalString(previewsMap, 'againLabel') ?? 'Hôm nay',
              hardLabel:
                  readOptionalString(previewsMap, 'hardLabel') ?? '1 ngày',
              goodLabel:
                  readOptionalString(previewsMap, 'goodLabel') ?? '1 ngày',
              easyLabel:
                  readOptionalString(previewsMap, 'easyLabel') ?? '4 ngày',
            ),
      acceptedReadings: _stringList(map['acceptedReadings']),
      synonyms: _stringList(map['synonyms']),
    );
  }

  static SrsSubmitOutcomeV2 readSubmitV2Envelope(Object? body) {
    final map = readEnvelopeObject(body);
    return SrsSubmitOutcomeV2(
      reviewCardId: readRequiredPositiveInt(map, 'reviewCardId'),
      qualitySubmitted: readIntOrZero(map, 'qualitySubmitted'),
      shouldRepeatInSession: readBoolOrFalse(map, 'shouldRepeatInSession'),
      isCorrect: readOptionalBool(map, 'isCorrect') ?? true,
      newEaseFactor: readDoubleOrZero(map, 'newEaseFactor'),
      newIntervalDays: readIntOrZero(map, 'newIntervalDays'),
      repetitions: readIntOrZero(map, 'repetitions'),
      expectedAnswer: readOptionalString(map, 'expectedAnswer'),
      expectedReading: readOptionalString(map, 'expectedReading'),
      currentStreakDays: readIntOrZero(map, 'currentStreakDays'),
    );
  }

  static List<SrsTemplateItem> readTemplatesEnvelope(Object? body) {
    return readEnvelopeList(body)
        .map(
          (m) {
            final existingCardId = readOptionalInt(m, 'existingReviewCardId');
            return SrsTemplateItem(
              id: readRequiredPositiveInt(m, 'id'),
              title: readOptionalString(m, 'title') ??
                  readStringOrEmpty(m, 'frontText'),
              frontText: readStringOrEmpty(m, 'frontText'),
              backText: readStringOrEmpty(m, 'backText'),
              cardType: readOptionalString(m, 'cardType') ?? 'Vocabulary',
              jlptLevel: readOptionalString(m, 'jlptLevel'),
              reading: readOptionalString(m, 'reading'),
              meaning: readOptionalString(m, 'meaning'),
              existingReviewCardId: existingCardId,
              alreadyEnrolled:
                  readBoolOrFalse(m, 'alreadyEnrolled') ||
                  existingCardId != null,
            );
          },
        )
        .toList(growable: false);
  }

  static String? _nullableGuidOrString(Object? value) {
    final raw = value?.toString().trim();
    return raw == null || raw.isEmpty ? null : raw;
  }

  static String _readEnumOrString(Object? raw, {String fallback = 'Custom'}) {
    if (raw == null) return fallback;
    final text = raw.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static Map<String, Object?>? _nullableMap(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    return raw.map((key, value) => MapEntry(key.toString(), value));
  }

  static List<Map<String, Object?>> _objectList(Object? raw) {
    if (raw is! List<Object?>) return const <Map<String, Object?>>[];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map((m) => m.map((key, value) => MapEntry(key.toString(), value)))
        .toList(growable: false);
  }

  static List<String> _stringList(Object? raw) {
    if (raw is! List<Object?>) return const <String>[];
    return raw.whereType<String>().toList(growable: false);
  }
}
