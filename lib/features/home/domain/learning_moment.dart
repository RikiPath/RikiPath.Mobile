import 'package:flutter/foundation.dart';

@immutable
class LearningMomentBenefit {
  const LearningMomentBenefit({
    required this.code,
    required this.name,
    this.description,
    this.category = 'general',
    this.isNew = true,
  });

  final String code;
  final String name;
  final String? description;
  final String category;
  final bool isNew;
}

@immutable
class LearningMoment {
  const LearningMoment({
    required this.occurrenceKey,
    required this.type,
    this.level = 'milestone',
    this.priority = 50,
    this.achievedAtUtc,
    this.ctaHref,
    this.data = const <String, String>{},
    this.benefits = const <LearningMomentBenefit>[],
  });

  final String occurrenceKey;
  final String type;
  final String level;
  final int priority;
  final DateTime? achievedAtUtc;
  final String? ctaHref;
  final Map<String, String> data;
  final List<LearningMomentBenefit> benefits;

  bool get isMajor => level.trim().toLowerCase() == 'major';
}

@immutable
class PendingLearningMoments {
  const PendingLearningMoments({
    this.items = const <LearningMoment>[],
    this.serverUtcNow,
  });

  final List<LearningMoment> items;
  final DateTime? serverUtcNow;
}

@immutable
class ClaimLearningMomentResult {
  const ClaimLearningMomentResult({
    required this.claimed,
    this.moment,
  });

  final bool claimed;
  final LearningMoment? moment;
}

@immutable
class LearnerAchievement {
  const LearnerAchievement({
    required this.code,
    required this.category,
    this.value,
    this.achievedAtUtc,
  });

  final String code;
  final String category;
  final int? value;
  final DateTime? achievedAtUtc;
}

@immutable
class LearnerAchievementsSnapshot {
  const LearnerAchievementsSnapshot({
    this.achieved = const <LearnerAchievement>[],
    this.next = const <LearnerAchievement>[],
  });

  final List<LearnerAchievement> achieved;
  final List<LearnerAchievement> next;
}
