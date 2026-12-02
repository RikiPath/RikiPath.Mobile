abstract final class MockTestApiPaths {
  static String start(int mockTestId) => '/api/MockTest/$mockTestId/start';

  static String active(int mockTestId) => '/api/MockTest/$mockTestId/active';

  static String submit(int attemptId) =>
      '/api/MockTest/attempts/$attemptId/submit';

  static String saveAnswer(int attemptId) =>
      '/api/MockTest/attempts/$attemptId/answer';

  static String saveAnswersBatch(int attemptId) =>
      '/api/MockTest/attempts/$attemptId/answers';

  static String finalizeExpired(int attemptId) =>
      '/api/MockTest/attempts/$attemptId/finalize';

  static String result(int attemptId) => '/api/MockTest/attempts/$attemptId';

  static String detailedResult(int attemptId) =>
      '/api/MockTest/attempts/$attemptId/detailed';

  static String testsByLevel(int jlptLevelId) =>
      '/api/MockTest/level/$jlptLevelId/tests';

  static const String practiceSets = '/api/MockTest/practice-sets';

  static String practiceSetPreview(int practiceTestId) =>
      '/api/MockTest/$practiceTestId/preview';

  static const String history = '/api/MockTest/history';

  static const String historyPaged = '/api/MockTest/history/paged';

  static String explainQuestion(int attemptId, int questionId) =>
      '/api/MockTest/attempts/$attemptId/questions/$questionId/ai-explanation';

  static String wrongQuestions({int? practiceTestId}) =>
      practiceTestId == null
          ? '/api/MockTest/wrong-questions'
          : '/api/MockTest/wrong-questions?practiceTestId=$practiceTestId';
}
