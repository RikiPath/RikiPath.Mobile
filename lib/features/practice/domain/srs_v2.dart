import 'package:flutter/foundation.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review.dart';

enum SrsStudyMode {
  flip('flip'),
  typing('typing'),
  mcq('mcq'),
  mixed('mixed');

  const SrsStudyMode(this.apiValue);
  final String apiValue;

  static SrsStudyMode fromApi(String? value) {
    return SrsStudyMode.values
            .where((m) => m.apiValue == (value ?? '').trim().toLowerCase())
            .firstOrNull ??
        SrsStudyMode.flip;
  }
}

enum SrsSessionKind {
  scheduled('Scheduled'),
  practice('Practice');

  const SrsSessionKind(this.apiValue);
  final String apiValue;
}

@immutable
class SrsForecastDay {
  const SrsForecastDay({
    required this.date,
    required this.label,
    this.dueCount = 0,
    this.dueNowCount = 0,
    this.dueLaterCount = 0,
    this.reviewedCount = 0,
    this.status = 'None',
  });

  final String date;
  final String label;
  final int dueCount;
  final int dueNowCount;
  final int dueLaterCount;
  final int reviewedCount;
  final String status;
}

@immutable
class SrsCalendarDay {
  const SrsCalendarDay({
    required this.date,
    this.reviewedCount = 0,
    this.rememberedCount = 0,
    this.dueScheduledCount = 0,
    this.dueNowCount = 0,
    this.dueLaterCount = 0,
    this.status = 'None',
  });

  final String date;
  final int reviewedCount;
  final int rememberedCount;
  final int dueScheduledCount;
  final int dueNowCount;
  final int dueLaterCount;
  final String status;
}

@immutable
class SrsSummary {
  const SrsSummary({
    this.totalCards = 0,
    this.activeCards = 0,
    this.suspendedCards = 0,
    this.archivedCards = 0,
    this.dueTodayCount = 0,
    this.totalDueCards = 0,
    this.rawDueNowCount = 0,
    this.dueLaterTodayCount = 0,
    this.newCount = 0,
    this.learningCount = 0,
    this.relearningCount = 0,
    this.reviewCount = 0,
    this.masteredCount = 0,
    this.reviewedTodayCount = 0,
    this.correctTodayCount = 0,
    this.todayAccuracyPercent = 0,
    this.currentStreakDays = 0,
    this.longestStreakDays = 0,
    this.preferredReviewMode = SrsStudyMode.flip,
    this.dailyNewLimit = 20,
    this.dailyReviewLimit = 100,
    this.hasActiveSession = false,
    this.activeSessionKey,
    this.activeSessionStudyMode,
    this.activeSessionPendingCount = 0,
    this.hasActivePracticeSession = false,
    this.activePracticeSessionKey,
    this.activePracticeSessionPendingCount = 0,
    this.forecastNext7Days = const <SrsForecastDay>[],
  });

  final int totalCards;
  final int activeCards;
  final int suspendedCards;
  final int archivedCards;
  final int dueTodayCount;
  final int totalDueCards;
  final int rawDueNowCount;
  final int dueLaterTodayCount;
  final int newCount;
  final int learningCount;
  final int relearningCount;
  final int reviewCount;
  final int masteredCount;
  final int reviewedTodayCount;
  final int correctTodayCount;
  final double todayAccuracyPercent;
  final int currentStreakDays;
  final int longestStreakDays;
  final SrsStudyMode preferredReviewMode;
  final int dailyNewLimit;
  final int dailyReviewLimit;
  final bool hasActiveSession;
  final String? activeSessionKey;
  final String? activeSessionStudyMode;
  final int activeSessionPendingCount;
  final bool hasActivePracticeSession;
  final String? activePracticeSessionKey;
  final int activePracticeSessionPendingCount;
  final List<SrsForecastDay> forecastNext7Days;
}

@immutable
class SrsUserPreferences {
  const SrsUserPreferences({
    this.autoEnrollAfterLesson = false,
    this.dailyNewLimit = 20,
    this.dailyReviewLimit = 100,
    this.preferredReviewMode = SrsStudyMode.flip,
    this.autoPlayAudio = true,
    this.showFuriganaHint = true,
    this.dailyReminderEnabled = true,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.reminderFrequency = 'Daily',
    this.timezoneId = 'Asia/Ho_Chi_Minh',
    this.preferredLocale = 'vi',
  });

  final bool autoEnrollAfterLesson;
  final int dailyNewLimit;
  final int dailyReviewLimit;
  final SrsStudyMode preferredReviewMode;
  final bool autoPlayAudio;
  final bool showFuriganaHint;
  final bool dailyReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final String reminderFrequency;
  final String timezoneId;
  final String preferredLocale;

  SrsUserPreferences copyWith({
    bool? autoEnrollAfterLesson,
    int? dailyNewLimit,
    int? dailyReviewLimit,
    SrsStudyMode? preferredReviewMode,
    bool? autoPlayAudio,
    bool? showFuriganaHint,
    bool? dailyReminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return SrsUserPreferences(
      autoEnrollAfterLesson:
          autoEnrollAfterLesson ?? this.autoEnrollAfterLesson,
      dailyNewLimit: dailyNewLimit ?? this.dailyNewLimit,
      dailyReviewLimit: dailyReviewLimit ?? this.dailyReviewLimit,
      preferredReviewMode: preferredReviewMode ?? this.preferredReviewMode,
      autoPlayAudio: autoPlayAudio ?? this.autoPlayAudio,
      showFuriganaHint: showFuriganaHint ?? this.showFuriganaHint,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderFrequency: reminderFrequency,
      timezoneId: timezoneId,
      preferredLocale: preferredLocale,
    );
  }
}

@immutable
class SrsMcqOption {
  const SrsMcqOption({
    required this.optionKey,
    required this.text,
    this.subText,
  });

  final String optionKey;
  final String text;
  final String? subText;
}

@immutable
class SrsIntervalPreview {
  const SrsIntervalPreview({
    this.againLabel = 'Hôm nay',
    this.hardLabel = '1 ngày',
    this.goodLabel = '1 ngày',
    this.easyLabel = '4 ngày',
  });

  final String againLabel;
  final String hardLabel;
  final String goodLabel;
  final String easyLabel;
}

@immutable
class SrsCardItem {
  const SrsCardItem({
    required this.reviewCardId,
    required this.contentType,
    required this.cardType,
    required this.term,
    required this.meaning,
    this.reading,
    this.backText = '',
    this.exampleSentence,
    this.exampleMeaning,
    this.note,
    this.jlptLevel,
    this.audioUrl,
    this.status = 'Active',
    this.learningState = 'New',
    this.sourceType = 'Manual',
    this.repetitions = 0,
    this.intervalDays = 0,
    this.easeFactor = 2.5,
    this.assignedStudyMode = SrsStudyMode.flip,
    this.mcqOptions = const <SrsMcqOption>[],
    this.intervalPreviews,
    this.acceptedReadings = const <String>[],
    this.synonyms = const <String>[],
  });

  final int reviewCardId;
  final DailyReviewContentType contentType;
  final String cardType;
  final String term;
  final String? reading;
  final String meaning;
  final String backText;
  final String? exampleSentence;
  final String? exampleMeaning;
  final String? note;
  final String? jlptLevel;
  final String? audioUrl;
  final String status;
  final String learningState;
  final String sourceType;
  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final SrsStudyMode assignedStudyMode;
  final List<SrsMcqOption> mcqOptions;
  final SrsIntervalPreview? intervalPreviews;
  final List<String> acceptedReadings;
  final List<String> synonyms;

  bool get isSuspended => status.toLowerCase() == 'suspended';
  bool get isArchived => status.toLowerCase() == 'archived';

  DailyReviewCard toLegacyCard() {
    return DailyReviewCard(
      reviewCardId: reviewCardId,
      contentType: contentType,
      term: term,
      reading: reading,
      meaning: meaning,
      note: note,
      repetitions: repetitions,
      nextReviewDate: DateTime.now().toUtc(),
    );
  }
}

@immutable
class SrsCardLibraryPage {
  const SrsCardLibraryPage({
    this.totalCount = 0,
    this.items = const <SrsCardItem>[],
  });

  final int totalCount;
  final List<SrsCardItem> items;
}

@immutable
class SrsReviewSession {
  const SrsReviewSession({
    required this.sessionKey,
    this.studyMode = SrsStudyMode.flip,
    this.sessionKind = SrsSessionKind.scheduled,
    this.status = 'Active',
    this.totalInitialCards = 0,
    this.reviewedCount = 0,
    this.rememberedCount = 0,
    this.forgotCount = 0,
    this.pendingItems = const <SrsCardItem>[],
  });

  final String sessionKey;
  final SrsStudyMode studyMode;
  final SrsSessionKind sessionKind;
  final String status;
  final int totalInitialCards;
  final int reviewedCount;
  final int rememberedCount;
  final int forgotCount;
  final List<SrsCardItem> pendingItems;
}

@immutable
class SrsSubmitOutcomeV2 {
  const SrsSubmitOutcomeV2({
    required this.reviewCardId,
    required this.qualitySubmitted,
    required this.shouldRepeatInSession,
    required this.isCorrect,
    required this.newEaseFactor,
    required this.newIntervalDays,
    required this.repetitions,
    this.expectedAnswer,
    this.expectedReading,
    this.currentStreakDays = 0,
  });

  final int reviewCardId;
  final int qualitySubmitted;
  final bool shouldRepeatInSession;
  final bool isCorrect;
  final double newEaseFactor;
  final int newIntervalDays;
  final int repetitions;
  final String? expectedAnswer;
  final String? expectedReading;
  final int currentStreakDays;
}

@immutable
class SrsTemplateItem {
  const SrsTemplateItem({
    required this.id,
    required this.title,
    required this.frontText,
    required this.backText,
    this.cardType = 'Vocabulary',
    this.jlptLevel,
    this.reading,
    this.meaning,
    this.existingReviewCardId,
    this.alreadyEnrolled = false,
  });

  final int id;
  final String title;
  final String frontText;
  final String backText;
  final String cardType;
  final String? jlptLevel;
  final String? reading;
  final String? meaning;
  final int? existingReviewCardId;
  final bool alreadyEnrolled;
}

/// Sibling SRS V2 capability interface implemented by [ApiDailyReviewRepository].
abstract interface class SrsV2Repository {
  Future<SrsSummary> loadSummary();

  Future<List<SrsCalendarDay>> loadCalendar({int? year, int? month});

  Future<SrsUserPreferences> loadPreferences();

  Future<SrsUserPreferences> updatePreferences(SrsUserPreferences preferences);

  Future<SrsCardLibraryPage> loadCards({
    String? status,
    String? search,
    String? cardType,
    int page = 1,
    int pageSize = 25,
  });

  Future<void> suspendCard(int cardId);

  Future<void> resumeCard(int cardId);

  Future<void> restoreCard(int cardId);

  Future<void> deleteCard(int cardId);

  Future<void> createCustomCard({
    required String frontText,
    required String backText,
    String? reading,
    String? meaning,
    String? personalNote,
    String? jlptLevel,
  });

  Future<SrsReviewSession?> loadActiveSession({SrsSessionKind? kind});

  Future<SrsReviewSession> startSession({
    required SrsStudyMode studyMode,
    SrsSessionKind sessionKind = SrsSessionKind.scheduled,
    int maxCards = 25,
    bool shuffle = false,
  });

  Future<SrsReviewSession> finishSession(String sessionKey);

  Future<void> abandonSession(String sessionKey);

  Future<SrsSubmitOutcomeV2> submitV2Result({
    required int reviewCardId,
    required int quality,
    SrsStudyMode studyMode = SrsStudyMode.flip,
    String? userAnswer,
    int? responseTimeMs,
    String? sessionKey,
  });

  Future<List<SrsTemplateItem>> loadPublishedTemplates({
    String? jlptLevel,
    String? search,
  });

  Future<void> enrollTemplate(SrsTemplateItem template);
}
