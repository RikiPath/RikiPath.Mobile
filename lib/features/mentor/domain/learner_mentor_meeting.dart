import 'package:flutter/foundation.dart';

@immutable
class BookableMentor {
  const BookableMentor({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.headline,
    this.bio,
    this.jlptLevels = const [],
    this.teachingMethod,
    this.jlptCertificate,
    this.averageRating,
    this.reviewCount = 0,
    this.yearsOfExperience,
    this.recruitingCohortCount = 0,
    this.openRecruitingCohortCount = 0,
    this.completedCohortCount = 0,
    this.isBookable = true,
  });

  final int id;
  final String name;
  final String? avatarUrl;
  final String? headline;
  final String? bio;
  final List<String> jlptLevels;
  final String? teachingMethod;
  final String? jlptCertificate;
  final double? averageRating;
  final int reviewCount;
  final int? yearsOfExperience;
  final int recruitingCohortCount;
  final int openRecruitingCohortCount;
  final int completedCohortCount;
  final bool isBookable;

  List<String> get teachingJlptLevels => jlptLevels;
}
