import 'package:rikipath_mobile/features/learning/domain/lesson.dart';

class LessonPracticeExercise {
  const LessonPracticeExercise({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.questionCount,
    this.description,
    this.bestScorePercent,
    this.passingScorePercent = 70,
    this.scope,
  });

  final int id;
  final int lessonId;
  final String title;
  final String? description;
  final int questionCount;
  final double? bestScorePercent;
  final double passingScorePercent;
  final String? scope;
}

class LessonPracticeOption {
  const LessonPracticeOption({required this.id, required this.text});

  final int id;
  final String text;
}

class LessonPracticeQuestion {
  const LessonPracticeQuestion({
    required this.id,
    required this.text,
    required this.options,
  });

  final int id;
  final String text;
  final List<LessonPracticeOption> options;
}

class LessonPracticeAttempt {
  const LessonPracticeAttempt({
    required this.attemptId,
    required this.exerciseId,
    required this.title,
    required this.questions,
    required this.savedOptionIds,
    required this.savedTextAnswers,
    this.resumed = false,
  });

  final int attemptId;
  final int exerciseId;
  final String title;
  final List<LessonPracticeQuestion> questions;
  final Map<int, int> savedOptionIds;
  final Map<int, String> savedTextAnswers;
  final bool resumed;
}

class LessonPracticeQuestionResult {
  const LessonPracticeQuestionResult({
    required this.questionId,
    required this.questionText,
    required this.isCorrect,
    this.selectedOptionText,
    this.correctOptionText,
    this.explanation,
  });

  final int questionId;
  final String questionText;
  final bool isCorrect;
  final String? selectedOptionText;
  final String? correctOptionText;
  final String? explanation;
}

class LessonPracticeProgression {
  const LessonPracticeProgression({
    required this.milestone,
    this.nextLessonId,
    this.nextLessonTitle,
    this.nextStageId,
    this.checkpointExerciseId,
  });

  final String milestone;
  final int? nextLessonId;
  final String? nextLessonTitle;
  final int? nextStageId;
  final int? checkpointExerciseId;
}

class LessonPracticeResult {
  const LessonPracticeResult({
    required this.attemptId,
    required this.scorePercent,
    required this.correctCount,
    required this.gradedQuestions,
    required this.totalQuestions,
    this.passed,
    this.needsReview = false,
    this.unlocksNextLearningPathDay = false,
    this.weakAreas = const <String>[],
    this.nextRecommendation,
    this.questionResults = const <LessonPracticeQuestionResult>[],
    this.reviewVocabularySuggestions = const <LessonSrsSuggestion>[],
    this.progression,
  });

  final int attemptId;
  final double scorePercent;
  final int correctCount;
  final int gradedQuestions;
  final int totalQuestions;
  final bool? passed;
  final bool needsReview;
  final bool unlocksNextLearningPathDay;
  final List<String> weakAreas;
  final String? nextRecommendation;
  final List<LessonPracticeQuestionResult> questionResults;
  final List<LessonSrsSuggestion> reviewVocabularySuggestions;
  final LessonPracticeProgression? progression;
}

abstract interface class LessonPracticeRepository {
  Future<List<LessonPracticeExercise>> loadForLesson(int lessonId);

  Future<LessonPracticeAttempt> start(int exerciseId);

  Future<LessonPracticeResult> submit({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
    required Map<int, String> textAnswers,
  });
}

abstract interface class LessonPracticeV2Repository {
  Future<List<LessonPracticeExercise>> loadForLessonV2(int lessonId);

  Future<LessonPracticeAttempt> startV2(
    int exerciseId, {
    bool fromCatalog = false,
    String? skill,
  });

  Future<LessonPracticeResult> submitV2({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
    required Map<int, String> textAnswers,
  });
}

abstract interface class CheckpointPracticeRepository {
  Future<List<LessonPracticeExercise>> loadCheckpoints({int? topicId});

  Future<LessonPracticeAttempt> startCheckpoint(int exerciseId);

  Future<LessonPracticeResult> submitCheckpoint({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
  });

  Future<List<LessonPracticeExercise>> loadForAssessmentRoadmapLesson(
    int lessonId,
  );

  Future<LessonPracticeAttempt> startAssessmentRoadmapAttempt(int exerciseId);

  Future<LessonPracticeResult> submitAssessmentRoadmapAttempt({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
    required Map<int, String> textAnswers,
  });
}
