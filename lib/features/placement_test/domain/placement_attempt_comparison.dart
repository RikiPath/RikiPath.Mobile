import 'package:flutter/foundation.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test.dart';

@immutable
class PlacementSkillComparisonRow {
  const PlacementSkillComparisonRow({
    required this.levelCode,
    required this.skillCode,
    required this.skillName,
    required this.firstPercent,
    required this.secondPercent,
    required this.firstCorrect,
    required this.firstTotal,
    required this.secondCorrect,
    required this.secondTotal,
  });

  final String levelCode;
  final String skillCode;
  final String skillName;
  final double firstPercent;
  final double secondPercent;
  final int firstCorrect;
  final int firstTotal;
  final int secondCorrect;
  final int secondTotal;

  double get deltaPercent => secondPercent - firstPercent;
}

@immutable
class PlacementAttemptComparison {
  const PlacementAttemptComparison({
    required this.firstAttemptId,
    required this.secondAttemptId,
    required this.firstPercent,
    required this.secondPercent,
    required this.firstCorrect,
    required this.firstTotal,
    required this.secondCorrect,
    required this.secondTotal,
    required this.rows,
  });

  final int firstAttemptId;
  final int secondAttemptId;
  final double firstPercent;
  final double secondPercent;
  final int firstCorrect;
  final int firstTotal;
  final int secondCorrect;
  final int secondTotal;
  final List<PlacementSkillComparisonRow> rows;

  double get deltaPercent => secondPercent - firstPercent;
  bool get comparable => rows.isNotEmpty || (firstTotal > 0 && secondTotal > 0);

  static PlacementAttemptComparison fromResults(
    PlacementTestResult first,
    PlacementTestResult second,
  ) {
    final firstEvalTotal = first.evaluatedQuestionCount ?? first.totalQuestions;
    final firstEvalCorrect = first.evaluatedCorrectCount ?? first.correctCount;
    final secondEvalTotal =
        second.evaluatedQuestionCount ?? second.totalQuestions;
    final secondEvalCorrect =
        second.evaluatedCorrectCount ?? second.correctCount;
    final firstPct = firstEvalTotal > 0
        ? (firstEvalCorrect * 100) / firstEvalTotal
        : first.totalScore;
    final secondPct = secondEvalTotal > 0
        ? (secondEvalCorrect * 100) / secondEvalTotal
        : second.totalScore;

    final firstMap = <(String, String), PlacementSkillAssessment>{};
    for (final skill in first.skillAssessments) {
      if (!skill.hasData || skill.totalCount <= 0) continue;
      firstMap[(skill.targetLevelCode ?? first.assessedJlptLevelName, skill.skillCode)] =
          skill;
    }

    final rows = <PlacementSkillComparisonRow>[];
    for (final skill in second.skillAssessments) {
      if (!skill.hasData || skill.totalCount <= 0) continue;
      final levelKey = skill.targetLevelCode ?? second.assessedJlptLevelName;
      final prev = firstMap[(levelKey, skill.skillCode)] ??
          first.skillAssessments
              .where(
                (item) =>
                    item.hasData &&
                    item.totalCount > 0 &&
                    item.skillCode == skill.skillCode,
              )
              .firstOrNull;
      if (prev == null) continue;
      final p1 =
          prev.scorePercent ??
          (prev.totalCount > 0 ? (prev.correctCount * 100) / prev.totalCount : 0);
      final p2 =
          skill.scorePercent ??
          (skill.totalCount > 0
              ? (skill.correctCount * 100) / skill.totalCount
              : 0);
      rows.add(
        PlacementSkillComparisonRow(
          levelCode: levelKey,
          skillCode: skill.skillCode,
          skillName: skill.skillName.isNotEmpty ? skill.skillName : skill.skillCode,
          firstPercent: p1.toDouble(),
          secondPercent: p2.toDouble(),
          firstCorrect: prev.correctCount,
          firstTotal: prev.totalCount,
          secondCorrect: skill.correctCount,
          secondTotal: skill.totalCount,
        ),
      );
    }

    if (rows.isEmpty && first.sections.isNotEmpty && second.sections.isNotEmpty) {
      for (final sec2 in second.sections) {
        if (sec2.totalCount <= 0) continue;
        final sec1 = first.sections
            .where(
              (s) =>
                  s.totalCount > 0 &&
                  s.languageSkillName.toLowerCase() ==
                      sec2.languageSkillName.toLowerCase(),
            )
            .firstOrNull;
        if (sec1 == null) continue;
        rows.add(
          PlacementSkillComparisonRow(
            levelCode: sec2.sectionTitle,
            skillCode: sec2.languageSkillName,
            skillName: sec2.languageSkillName,
            firstPercent: (sec1.correctCount * 100) / sec1.totalCount,
            secondPercent: (sec2.correctCount * 100) / sec2.totalCount,
            firstCorrect: sec1.correctCount,
            firstTotal: sec1.totalCount,
            secondCorrect: sec2.correctCount,
            secondTotal: sec2.totalCount,
          ),
        );
      }
    }

    return PlacementAttemptComparison(
      firstAttemptId: first.attemptId,
      secondAttemptId: second.attemptId,
      firstPercent: firstPct,
      secondPercent: secondPct,
      firstCorrect: firstEvalCorrect,
      firstTotal: firstEvalTotal,
      secondCorrect: secondEvalCorrect,
      secondTotal: secondEvalTotal,
      rows: rows,
    );
  }
}
