abstract final class DailyReviewApiPaths {
  static const String summary = '/api/Review/summary';
  static const String queue = '/api/Review/daily-queue';
  static const String submit = '/api/Review/submit-result';
  static const String calendar = '/api/Review/calendar';
  static const String preferences = '/api/Review/preferences';
  static const String cards = '/api/Review/cards';
  static String card(int cardId) => '/api/Review/cards/$cardId';
  static String cardSuspend(int cardId) => '/api/Review/cards/$cardId/suspend';
  static String cardResume(int cardId) => '/api/Review/cards/$cardId/resume';
  static String cardRestore(int cardId) => '/api/Review/cards/$cardId/restore';
  static const String enroll = '/api/Review/enroll';
  static const String sessionsStart = '/api/Review/sessions/start';
  static const String sessionsActive = '/api/Review/sessions/active';
  static String sessionFinish(String sessionKey) =>
      '/api/Review/sessions/$sessionKey/finish';
  static String sessionAbandon(String sessionKey) =>
      '/api/Review/sessions/$sessionKey/abandon';
  static const String publishedTemplates = '/api/srs-templates/published';
}
