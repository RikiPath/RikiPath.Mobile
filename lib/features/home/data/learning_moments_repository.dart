import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/network/json_read_helpers.dart';
import 'package:rikipath_mobile/features/home/domain/learning_moment.dart';

abstract interface class LearningMomentsRepository {
  Future<PendingLearningMoments> loadPending();
  Future<ClaimLearningMomentResult> claim(String occurrenceKey);
  Future<LearnerAchievementsSnapshot> loadAchievements();
}

class ApiLearningMomentsRepository implements LearningMomentsRepository {
  ApiLearningMomentsRepository(this._apiClient);

  final ApiClient _apiClient;

  static const String pendingEndpoint = '/api/LearningMoments/pending';
  static const String claimEndpoint = '/api/LearningMoments/claim';
  static const String achievementsEndpoint = '/api/LearningMoments/achievements';

  @override
  Future<PendingLearningMoments> loadPending() async {
    final response = await _apiClient.get<Object?>(pendingEndpoint);
    final payload = readEnvelopeObject(response.data);
    final rawItems = payload['items'] as List<Object?>? ?? const <Object?>[];
    final items = rawItems
        .whereType<Map<Object?, Object?>>()
        .map((e) => _parseMoment(Map<String, Object?>.from(e)))
        .where((m) => m.occurrenceKey.isNotEmpty)
        .toList(growable: false)
      ..sort((a, b) => a.priority.compareTo(b.priority));

    return PendingLearningMoments(
      items: items,
      serverUtcNow: readOptionalTimestamp(payload, 'serverUtcNow')?.value,
    );
  }

  @override
  Future<ClaimLearningMomentResult> claim(String occurrenceKey) async {
    final response = await _apiClient.post<Object?>(
      claimEndpoint,
      data: <String, Object?>{'occurrenceKey': occurrenceKey},
    );
    final payload = readEnvelopeObject(response.data);
    final claimed = payload['claimed'] == true;
    final rawMoment = payload['moment'];
    final moment = rawMoment is Map<Object?, Object?>
        ? _parseMoment(Map<String, Object?>.from(rawMoment))
        : null;
    return ClaimLearningMomentResult(claimed: claimed, moment: moment);
  }

  @override
  Future<LearnerAchievementsSnapshot> loadAchievements() async {
    final response = await _apiClient.get<Object?>(achievementsEndpoint);
    final payload = readEnvelopeObject(response.data);
    return LearnerAchievementsSnapshot(
      achieved: _parseAchievements(payload['achieved']),
      next: _parseAchievements(payload['next']),
    );
  }

  List<LearnerAchievement> _parseAchievements(Object? raw) {
    if (raw is! List<Object?>) return const <LearnerAchievement>[];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map((entry) {
          final map = Map<String, Object?>.from(entry);
          return LearnerAchievement(
            code: readStringOrEmpty(map, 'code'),
            category: readStringOrEmpty(map, 'category'),
            value: readOptionalInt(map, 'value'),
            achievedAtUtc: readOptionalTimestamp(map, 'achievedAtUtc')?.value,
          );
        })
        .where((item) => item.code.isNotEmpty)
        .toList(growable: false);
  }

  LearningMoment _parseMoment(Map<String, Object?> map) {
    final rawData = map['data'];
    final data = <String, String>{};
    if (rawData is Map<Object?, Object?>) {
      for (final entry in rawData.entries) {
        final key = entry.key?.toString() ?? '';
        if (key.isEmpty || entry.value == null) continue;
        data[key] = entry.value.toString();
      }
    }
    final rawBenefits = map['benefits'] as List<Object?>? ?? const <Object?>[];
    final benefits = rawBenefits
        .whereType<Map<Object?, Object?>>()
        .map((entry) {
          final b = Map<String, Object?>.from(entry);
          return LearningMomentBenefit(
            code: readStringOrEmpty(b, 'code'),
            name: readStringOrEmpty(b, 'name'),
            description: readOptionalString(b, 'description'),
            category: readOptionalString(b, 'category') ?? 'general',
            isNew: b['isNew'] != false,
          );
        })
        .where((b) => b.name.isNotEmpty)
        .toList(growable: false);

    return LearningMoment(
      occurrenceKey: readStringOrEmpty(map, 'occurrenceKey'),
      type: readStringOrEmpty(map, 'type'),
      level: readOptionalString(map, 'level') ?? 'milestone',
      priority: readOptionalInt(map, 'priority') ?? 50,
      achievedAtUtc: readOptionalTimestamp(map, 'achievedAtUtc')?.value,
      ctaHref: readOptionalString(map, 'ctaHref'),
      data: data,
      benefits: benefits,
    );
  }
}
