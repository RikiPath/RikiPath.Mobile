import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/learning/data/api_lesson_practice_repository.dart';
import 'package:rikipath_mobile/features/learning/data/api_lesson_repository.dart';
import 'package:rikipath_mobile/features/learning/data/api_standard_roadmap_repository.dart';
import 'package:rikipath_mobile/features/learning/data/learning_api_paths.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/adaptive_roadmap_sections.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/lesson_srs_suggestions_card.dart';
import 'package:rikipath_mobile/features/learning/application/lesson_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson_repository.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

void main() {
  test('ApiStandardRoadmapRepository loadAdaptive parses stages, checkpoints & NOT_YET_ASSESSED', () async {
    final client = _AdaptiveRecordingClient();
    final repo = ApiStandardRoadmapRepository(client);

    final adaptive = await repo.loadAdaptive();
    expect(client.calls, contains('GET ${LearningApiPaths.standardRoadmapAdaptive}'));
    expect(adaptive.learningMode, LearningMode.standard);
    expect(adaptive.srsDueTodayCount, 4);
    expect(adaptive.skillProfile.length, 2);
    expect(adaptive.skillProfile.first.isNotYetAssessed, isTrue);
    expect(adaptive.skillProfile.last.proficiencyStatus, 'STRONG');
    expect(adaptive.stages.length, 1);
    expect(adaptive.stages.first.groupQuiz?.exerciseId, 901);

    await repo.activate();
    expect(client.calls, contains('POST ${LearningApiPaths.standardRoadmapActivate}'));
  });

  test('ApiLessonPracticeRepository supports checkpoints and assessment-roadmap routes', () async {
    final client = _AdaptiveRecordingClient();
    final repo = ApiLessonPracticeRepository(client);

    final checkpoints = await repo.loadCheckpoints(topicId: 3);
    expect(checkpoints.length, 1);
    expect(checkpoints.first.id, 901);

    final attempt = await repo.startCheckpoint(901);
    expect(attempt.attemptId, 5001);

    final result = await repo.submitCheckpoint(
      attemptId: 5001,
      selectedOptionIds: const <int, int>{11: 101},
    );
    expect(result.scorePercent, 100);

    final assessmentEx = await repo.loadForAssessmentRoadmapLesson(8101);
    expect(assessmentEx.first.id, 901);
    expect(client.calls, contains('GET /api/practice-exercises/checkpoints'));
    expect(client.calls, contains('POST /api/practice-exercises/checkpoints/901/attempts'));
    expect(client.calls, contains('POST /api/practice-exercises/checkpoints/attempts/5001/submit'));
    expect(client.calls, contains('GET /api/practice-exercises/assessment-roadmap/lessons/8101'));
  });

  test('ApiLessonRepository loads srs-suggestions and enrolls card via Review API', () async {
    final client = _AdaptiveRecordingClient();
    final repo = ApiLessonRepository(client);

    final suggestions = await repo.loadSrsSuggestions(8101);
    expect(suggestions.length, 1);
    expect(suggestions.first.frontText, '食べる');
    expect(client.calls, contains('GET /api/LessonProgress/lessons/8101/srs-suggestions'));

    await repo.enrollSrsSuggestion(suggestions.first);
    expect(client.calls, contains('POST /api/Review/enroll'));
    expect((client.lastPostData as Map<String, Object?>)['vocabularyId'], 7001);
  });

  testWidgets('AdaptiveInsightsSection displays NOT_YET_ASSESSED as Chưa đủ dữ liệu (never 0%)', (tester) async {
    const roadmap = StandardRoadmap(
      currentStudyLevelId: 1,
      currentStudyLevelName: 'N5',
      targetJlptLevelId: 2,
      targetJlptLevelName: 'N4',
      learningMode: LearningMode.standard,
      totalLessons: 1,
      completedLessons: 0,
      nextLessonId: 8101,
      lessons: <StandardRoadmapLesson>[],
      srsDueTodayCount: 3,
      adaptiveNotice: 'Ưu tiên củng cố Nghe hiểu trước.',
      skillProfile: <AdaptiveSkillProfileItem>[
        AdaptiveSkillProfileItem(
          skillCode: 'LISTENING',
          skillLabel: 'Nghe hiểu',
          proficiencyStatus: 'NOT_YET_ASSESSED',
          proficiencyPercent: null,
        ),
        AdaptiveSkillProfileItem(
          skillCode: 'VOCABULARY',
          skillLabel: 'Từ vựng',
          proficiencyStatus: 'STRONG',
          proficiencyPercent: 85,
        ),
      ],
    );

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('vi'),
        home: Scaffold(body: AdaptiveInsightsSection(roadmap: roadmap)),
      ),
    );

    expect(find.textContaining('Chưa đủ dữ liệu'), findsOneWidget);
    expect(find.textContaining('0%'), findsNothing);
    expect(find.textContaining('85%'), findsOneWidget);
    expect(find.textContaining('3 thẻ SRS hôm nay'), findsOneWidget);
  });

  testWidgets('LessonSrsSuggestionsCard renders suggestions and enrolls on tap', (tester) async {
    final repo = _FakeSrsSuggestionLessonRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [lessonRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('vi'),
          home: Scaffold(body: LessonSrsSuggestionsCard(lessonId: 8101)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('食べる'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('lesson_srs_enroll_vocab_1')));
    await tester.pumpAndSettle();

    expect(repo.enrolledCount, 1);
    expect(find.text('Đã thêm SRS'), findsOneWidget);
  });
}

class _FakeSrsSuggestionLessonRepo
    implements LessonRepository, LessonSrsSuggestionsRepository {
  int enrolledCount = 0;

  @override
  Future<List<LessonSrsSuggestion>> loadSrsSuggestions(int lessonId) async {
    return const <LessonSrsSuggestion>[
      LessonSrsSuggestion(
        suggestedKey: 'vocab_1',
        cardType: 'Vocabulary',
        sourceType: 'Lesson',
        lessonId: 8101,
        vocabularyId: 7001,
        frontText: '食べる',
        backText: 'Ăn',
        reading: 'たべる',
        meaning: 'Ăn',
      ),
    ];
  }

  @override
  Future<void> enrollSrsSuggestion(LessonSrsSuggestion suggestion) async {
    enrolledCount++;
  }

  @override
  Future<LessonProgress> completeLesson({required String routeId}) =>
      throw UnimplementedError();

  @override
  Future<Lesson> loadLesson(String routeId) => throw UnimplementedError();

  @override
  Future<LessonProgress> updatePlaybackPosition({
    required String routeId,
    required int positionSeconds,
    required int durationSeconds,
  }) => throw UnimplementedError();
}

class _AdaptiveRecordingClient extends ApiClient {
  _AdaptiveRecordingClient() : super(Dio(), const ApiErrorMapper());

  final List<String> calls = <String>[];
  Object? lastPostData;

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add('GET $path');
    Object data;
    if (path == LearningApiPaths.standardRoadmapAdaptive) {
      data = <String, Object?>{
        'statusCode': 200,
        'isSuccess': true,
        'result': <String, Object?>{
          'currentStudyLevelId': 1,
          'currentStudyLevelName': 'N5',
          'targetJlptLevelId': 2,
          'targetJlptLevelName': 'N4',
          'learningMode': 'STANDARD',
          'totalLessons': 1,
          'completedLessons': 0,
          'nextLessonId': 8101,
          'srsDueTodayCount': 4,
          'lessons': const <Object?>[],
          'skillProfile': <Object?>[
            <String, Object?>{
              'skillCode': 'LISTENING',
              'skillLabel': 'Nghe hiểu',
              'proficiencyStatus': 'NOT_YET_ASSESSED',
              'proficiencyPercent': null,
            },
            <String, Object?>{
              'skillCode': 'VOCABULARY',
              'skillLabel': 'Từ vựng',
              'proficiencyStatus': 'STRONG',
              'proficiencyPercent': 90,
            },
          ],
          'stages': <Object?>[
            <String, Object?>{
              'stageId': 10,
              'title': 'Chặng 1: Nền tảng N5',
              'levelCode': 'N5',
              'sortOrder': 1,
              'status': 'InProgress',
              'totalLessons': 1,
              'completedLessons': 0,
              'lessons': <Object?>[
                <String, Object?>{
                  'lessonId': 8101,
                  'title': 'Bài 1',
                  'sortOrder': 1,
                  'progressPercent': 0,
                  'isCompleted': false,
                },
              ],
              'groupQuiz': <String, Object?>{
                'exerciseId': 901,
                'title': 'Kiểm tra cuối chặng 1',
                'scope': 'GroupQuiz',
                'skillCode': 'VOCABULARY',
                'questionCount': 5,
                'passingScorePercent': 70,
                'isUnlocked': true,
                'isPassed': false,
                'status': 'Unlocked',
              },
            },
          ],
        },
      };
    } else if (path == LearningApiPaths.lessonSrsSuggestions(8101)) {
      data = <String, Object?>{
        'statusCode': 200,
        'isSuccess': true,
        'result': <Object?>[
          <String, Object?>{
            'suggestedKey': 'vocab_7001',
            'cardType': 'Vocabulary',
            'sourceType': 'Lesson',
            'lessonId': 8101,
            'vocabularyId': 7001,
            'frontText': '食べる',
            'backText': 'Ăn',
            'reading': 'たべる',
            'meaning': 'Ăn',
            'alreadyEnrolled': false,
          },
        ],
      };
    } else {
      data = <String, Object?>{
        'statusCode': 200,
        'isSuccess': true,
        'result': <Object?>[
          <String, Object?>{
            'id': 901,
            'lessonId': 8101,
            'title': 'Kiểm tra chặng',
            'questionCount': 1,
          },
        ],
      };
    }
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: data as T,
    );
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add('POST $path');
    lastPostData = data;
    Object body;
    if (path == LearningApiPaths.standardRoadmapActivate) {
      body = <String, Object?>{
        'statusCode': 200,
        'isSuccess': true,
        'result': <String, Object?>{
          'currentStudyLevelId': 1,
          'currentStudyLevelName': 'N5',
          'learningMode': 'STANDARD',
          'totalLessons': 0,
          'completedLessons': 0,
          'lessons': const <Object?>[],
        },
      };
    } else if (path.endsWith('/attempts')) {
      body = <String, Object?>{
        'statusCode': 200,
        'isSuccess': true,
        'result': <String, Object?>{
          'attemptId': 5001,
          'practiceExerciseId': 901,
          'title': 'Checkpoint',
          'questions': <Object?>[
            <String, Object?>{
              'id': 11,
              'questionText': '食べる?',
              'options': <Object?>[
                <String, Object?>{'id': 101, 'optionText': 'たべる'},
              ],
            },
          ],
          'savedAnswers': const <Object?>[],
        },
      };
    } else {
      body = <String, Object?>{
        'statusCode': 200,
        'isSuccess': true,
        'result': <String, Object?>{
          'attemptId': 5001,
          'scorePercent': 100,
          'correctCount': 1,
          'gradedQuestions': 1,
          'totalQuestions': 1,
        },
      };
    }
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: body as T,
    );
  }
}
