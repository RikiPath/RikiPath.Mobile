import 'package:rikipath_mobile/features/placement_test/domain/placement_test.dart';

abstract interface class PlacementTestRepository {
  Future<PlacementTestStatus> loadStatus();

  Future<PlacementTestAttempt?> loadActiveAttempt();

  Future<PlacementTestAttempt> start();

  Future<PlacementTestResult> submit(
    int attemptId,
    List<PlacementTestAnswerSubmission> answers,
  );

  Future<PlacementTestResult> loadResult(int attemptId);
}

abstract interface class PlacementSkipRepository {
  Future<PlacementTestStatus> skip();
}

abstract interface class PlacementAnswersSaveRepository {
  Future<PlacementAnswersSaved> saveAnswers(
    int attemptId,
    List<PlacementTestAnswerSubmission> answers,
  );
}

abstract interface class PlacementScopedRepository {
  Future<PlacementTestStatus> loadStatusScoped({
    int? assessmentLevelId,
    String? assessmentMode,
  });

  Future<PlacementTestAttempt> startScoped({
    bool retakeTargetAssessment = false,
    bool restartExisting = false,
    int? assessmentLevelId,
    String? assessmentMode,
  });
}
