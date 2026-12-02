import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/practice/data/daily_review_api_paths.dart';
import 'package:rikipath_mobile/features/practice/data/daily_review_dtos.dart';
import 'package:rikipath_mobile/features/practice/data/daily_review_mapper.dart';
import 'package:rikipath_mobile/features/practice/data/srs_v2_mapper.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review_repository.dart';
import 'package:rikipath_mobile/features/practice/domain/srs_v2.dart';

class ApiDailyReviewRepository
    implements DailyReviewRepository, SrsV2Repository {
  const ApiDailyReviewRepository(this._client);

  final ApiClient _client;

  @override
  Future<DailyReviewQueue> loadDailyQueue() async {
    final response = await _client.get<Object?>(DailyReviewApiPaths.queue);
    try {
      return DailyReviewMapper.queue(readDailyReviewQueue(response.data));
    } on FormatException {
      throw const UnknownError(
        message: 'The daily review queue did not match the API contract.',
      );
    }
  }

  @override
  Future<DailyReviewSubmitResult> submitResult({
    required int reviewCardId,
    required int quality,
  }) async {
    if (reviewCardId <= 0) {
      throw ArgumentError.value(reviewCardId, 'reviewCardId');
    }
    if (quality < 1 || quality > 5) {
      throw RangeError.range(quality, 1, 5, 'quality');
    }
    final response = await _client.post<Object?>(
      DailyReviewApiPaths.submit,
      data: <String, Object?>{'reviewCardId': reviewCardId, 'quality': quality},
    );
    try {
      return DailyReviewMapper.submit(
        readDailyReviewSubmitResult(response.data),
      );
    } on FormatException {
      throw const UnknownError(
        message: 'The daily review result did not match the API contract.',
      );
    }
  }

  @override
  Future<SrsSummary> loadSummary() async {
    final response = await _client.get<Object?>(DailyReviewApiPaths.summary);
    return SrsV2Mapper.readSummaryEnvelope(response.data);
  }

  @override
  Future<List<SrsCalendarDay>> loadCalendar({int? year, int? month}) async {
    final response = await _client.get<Object?>(
      DailyReviewApiPaths.calendar,
      queryParameters: <String, Object?>{
        'year': ?year,
        'month': ?month,
      },
    );
    return SrsV2Mapper.readCalendarEnvelope(response.data);
  }

  @override
  Future<SrsUserPreferences> loadPreferences() async {
    final response = await _client.get<Object?>(
      DailyReviewApiPaths.preferences,
    );
    return SrsV2Mapper.readPreferencesEnvelope(response.data);
  }

  @override
  Future<SrsUserPreferences> updatePreferences(
    SrsUserPreferences preferences,
  ) async {
    final response = await _client.put<Object?>(
      DailyReviewApiPaths.preferences,
      data: <String, Object?>{
        'autoEnrollAfterLesson': preferences.autoEnrollAfterLesson,
        'dailyNewLimit': preferences.dailyNewLimit,
        'dailyReviewLimit': preferences.dailyReviewLimit,
        'preferredReviewMode': preferences.preferredReviewMode.apiValue,
        'autoPlayAudio': preferences.autoPlayAudio,
        'showFuriganaHint': preferences.showFuriganaHint,
        'dailyReminderEnabled': preferences.dailyReminderEnabled,
        'reminderHour': preferences.reminderHour,
        'reminderMinute': preferences.reminderMinute,
        'reminderFrequency': preferences.reminderFrequency,
        'timezoneId': preferences.timezoneId,
        'preferredLocale': preferences.preferredLocale,
      },
    );
    return SrsV2Mapper.readPreferencesEnvelope(response.data);
  }

  @override
  Future<SrsCardLibraryPage> loadCards({
    String? status,
    String? search,
    String? cardType,
    int page = 1,
    int pageSize = 25,
  }) async {
    final normalizedSearch = search?.trim();
    final response = await _client.get<Object?>(
      DailyReviewApiPaths.cards,
      queryParameters: <String, Object?>{
        'status': ?status,
        if (normalizedSearch != null && normalizedSearch.isNotEmpty)
          'search': normalizedSearch,
        'cardType': ?cardType,
        'page': page,
        'pageSize': pageSize,
      },
    );
    return SrsV2Mapper.readCardLibraryEnvelope(response.data);
  }

  @override
  Future<void> suspendCard(int cardId) async {
    await _client.post<Object?>(DailyReviewApiPaths.cardSuspend(cardId));
  }

  @override
  Future<void> resumeCard(int cardId) async {
    await _client.post<Object?>(DailyReviewApiPaths.cardResume(cardId));
  }

  @override
  Future<void> restoreCard(int cardId) async {
    await _client.post<Object?>(DailyReviewApiPaths.cardRestore(cardId));
  }

  @override
  Future<void> deleteCard(int cardId) async {
    await _client.delete<Object?>(DailyReviewApiPaths.card(cardId));
  }

  @override
  Future<void> createCustomCard({
    required String frontText,
    required String backText,
    String? reading,
    String? meaning,
    String? personalNote,
    String? jlptLevel,
  }) async {
    final normalizedReading = reading?.trim();
    final normalizedMeaning = meaning?.trim();
    final normalizedNote = personalNote?.trim();
    final normalizedLevel = jlptLevel?.trim();
    await _client.post<Object?>(
      DailyReviewApiPaths.enroll,
      data: <String, Object?>{
        'cardType': 'Custom',
        'sourceType': 'Manual',
        'frontText': frontText.trim(),
        'backText': backText.trim(),
        if (normalizedReading != null && normalizedReading.isNotEmpty)
          'reading': normalizedReading,
        if (normalizedMeaning != null && normalizedMeaning.isNotEmpty)
          'meaning': normalizedMeaning,
        if (normalizedNote != null && normalizedNote.isNotEmpty)
          'personalNote': normalizedNote,
        if (normalizedLevel != null && normalizedLevel.isNotEmpty)
          'jlptLevel': normalizedLevel,
      },
    );
  }

  @override
  Future<SrsReviewSession?> loadActiveSession({SrsSessionKind? kind}) async {
    final response = await _client.get<Object?>(
      DailyReviewApiPaths.sessionsActive,
      queryParameters: <String, Object?>{
        if (kind != null) 'sessionKind': kind.apiValue,
      },
    );
    return SrsV2Mapper.readNullableSessionEnvelope(response.data);
  }

  @override
  Future<SrsReviewSession> startSession({
    required SrsStudyMode studyMode,
    SrsSessionKind sessionKind = SrsSessionKind.scheduled,
    int maxCards = 25,
    bool shuffle = false,
  }) async {
    final response = await _client.post<Object?>(
      DailyReviewApiPaths.sessionsStart,
      data: <String, Object?>{
        'studyMode': studyMode.apiValue,
        'sessionKind': sessionKind.apiValue,
        'maxCards': maxCards,
        'shuffle': shuffle,
      },
    );
    return SrsV2Mapper.readSessionEnvelope(response.data);
  }

  @override
  Future<SrsReviewSession> finishSession(String sessionKey) async {
    final response = await _client.post<Object?>(
      DailyReviewApiPaths.sessionFinish(sessionKey),
    );
    return SrsV2Mapper.readSessionEnvelope(response.data);
  }

  @override
  Future<void> abandonSession(String sessionKey) async {
    await _client.post<Object?>(
      DailyReviewApiPaths.sessionAbandon(sessionKey),
    );
  }

  @override
  Future<SrsSubmitOutcomeV2> submitV2Result({
    required int reviewCardId,
    required int quality,
    SrsStudyMode studyMode = SrsStudyMode.flip,
    String? userAnswer,
    int? responseTimeMs,
    String? sessionKey,
  }) async {
    final normalizedAnswer = userAnswer?.trim();
    final normalizedKey = sessionKey?.trim();
    final response = await _client.post<Object?>(
      DailyReviewApiPaths.submit,
      data: <String, Object?>{
        'reviewCardId': reviewCardId,
        'quality': quality,
        'studyMode': studyMode.apiValue,
        if (normalizedAnswer != null && normalizedAnswer.isNotEmpty)
          'userAnswer': normalizedAnswer,
        'responseTimeMs': ?responseTimeMs,
        if (normalizedKey != null && normalizedKey.isNotEmpty)
          'sessionKey': normalizedKey,
      },
    );
    return SrsV2Mapper.readSubmitV2Envelope(response.data);
  }

  @override
  Future<List<SrsTemplateItem>> loadPublishedTemplates({
    String? jlptLevel,
    String? search,
  }) async {
    final normalizedSearch = search?.trim();
    final response = await _client.get<Object?>(
      DailyReviewApiPaths.publishedTemplates,
      queryParameters: <String, Object?>{
        'jlptLevel': ?jlptLevel,
        if (normalizedSearch != null && normalizedSearch.isNotEmpty)
          'search': normalizedSearch,
      },
    );
    return SrsV2Mapper.readTemplatesEnvelope(response.data);
  }

  @override
  Future<void> enrollTemplate(SrsTemplateItem template) async {
    await _client.post<Object?>(
      DailyReviewApiPaths.enroll,
      data: <String, Object?>{
        'srsCardTemplateId': template.id,
        'cardType': template.cardType,
        'frontText': template.frontText,
        'backText': template.backText,
        'reading': ?template.reading,
        'meaning': ?template.meaning,
        'jlptLevel': ?template.jlptLevel,
        'sourceType': 'Template',
        'sourceId': template.id,
        'sourceLabel': template.title,
      },
    );
  }
}
