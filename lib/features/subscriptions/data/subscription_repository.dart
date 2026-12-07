import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';

abstract interface class SubscriptionRepository {
  Future<List<SubscriptionPlanOffer>> fetchPlans();

  Future<StudyAccessStatus> fetchMyAccess();

  Future<SubscriptionCheckoutResult> purchasePlan(int planId);

  Future<String> checkPurchaseStatus(int purchaseId);
}

/// Sibling V2 capability interface for paged `/api/subscriptions/history`.
abstract interface class SubscriptionV2Repository {
  Future<SubscriptionHistoryPage> fetchHistory({
    String? status,
    String? category,
    int? days,
    int page = 1,
    int pageSize = 8,
  });
}

class ApiSubscriptionRepository
    implements SubscriptionRepository, SubscriptionV2Repository {
  const ApiSubscriptionRepository(this._apiClient);

  final ApiClient _apiClient;

  static Object? _unwrap(Object? raw) {
    if (raw is Map && raw.containsKey('result')) return raw['result'];
    return raw;
  }

  static Map<String, Object?> _asMap(Object? raw) {
    final unwrapped = _unwrap(raw);
    if (unwrapped is Map<String, Object?>) return unwrapped;
    if (unwrapped is Map) {
      return unwrapped.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }

  static int _int(Object? v, [int fallback = 0]) =>
      v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? fallback;

  static double _double(Object? v) =>
      v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0;

  static DateTime? _date(Object? v) {
    final s = v?.toString();
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s)?.toLocal();
  }

  @override
  Future<List<SubscriptionPlanOffer>> fetchPlans() async {
    final res = await _apiClient.get<Object?>('/api/subscriptions/plans');
    final list = _unwrap(res.data);
    if (list is! Iterable) return const [];
    return list
        .whereType<Map>()
        .map((raw) {
          final m = raw.map((k, v) => MapEntry(k.toString(), v));
          final rawFeatures = m['features'];
          final features = <String>[
            if (rawFeatures is Iterable)
              for (final item in rawFeatures)
                if (item is String && item.trim().isNotEmpty)
                  item.trim()
                // Like Web: features free for every account and the AI question
                // explanation add-on are not plan benefits.
                else if (item is Map &&
                    item['accessMode']?.toString().toUpperCase() != 'FREE' &&
                    item['code']?.toString().toUpperCase() !=
                        'AI_MOCK_EXPLANATION' &&
                    (item['name'] ?? item['title']) != null &&
                    (item['name'] ?? item['title']).toString().trim().isNotEmpty)
                  (item['name'] ?? item['title']).toString().trim(),
          ];
          // Like Web: topic learning is unlocked together with the JLPT lesson
          // library, but has no feature row of its own.
          final lessonsIndex = rawFeatures is Iterable
              ? features.indexOf(
                  rawFeatures
                          .whereType<Map>()
                          .where(
                            (f) =>
                                f['code']?.toString().toUpperCase() ==
                                'LESSONS_CONTENT',
                          )
                          .map((f) => (f['name'] ?? '').toString().trim())
                          .firstOrNull ??
                      '',
                )
              : -1;
          if (lessonsIndex >= 0 && !features.contains('Học theo chủ đề')) {
            features.insert(lessonsIndex + 1, 'Học theo chủ đề');
          }
          return SubscriptionPlanOffer(
            id: _int(m['id']),
            name: m['name']?.toString() ?? '',
            description: m['description']?.toString(),
            price: _double(m['price']),
            durationDays: _int(m['durationDays']),
            aiUses: _int(m['aiUses'] ?? m['aiGradingQuota']),
            isPopular: m['isPopular'] == true,
            kind: m['kind']?.toString() ?? 'self_study',
            features: List<String>.unmodifiable(features),
            sortOrder: _int(m['sortOrder']),
          );
        })
        .toList();
  }

  @override
  Future<StudyAccessStatus> fetchMyAccess() async {
    final res = await _apiClient.get<Object?>('/api/subscriptions/me');
    final m = _asMap(res.data);
    final rawPurchases = m['purchases'];
    final purchases = rawPurchases is Iterable
        ? rawPurchases
              .whereType<Map>()
              .map(_purchaseFromMap)
              .toList(growable: false)
        : const <PurchasedSubscriptionRecord>[];
    final rawFeatures = m['features'];
    final features = rawFeatures is Iterable
        ? rawFeatures
              .whereType<Map>()
              .map(_featureFromMap)
              .toList(growable: false)
        : const <FeatureEntitlement>[];
    final rawLegacy = m['legacyAiBalances'];
    final legacyBalances = rawLegacy is Iterable
        ? rawLegacy
              .whereType<Map>()
              .map(_legacyFromMap)
              .toList(growable: false)
        : const <LegacyAiBalance>[];
    final rawCosts = m['aiFeatureCosts'];
    final featureCosts = <String, int>{
      if (rawCosts is Map)
        for (final entry in rawCosts.entries)
          if (entry.value is num) entry.key.toString(): (entry.value as num).toInt(),
    };

    return StudyAccessStatus(
      active: m['active'] == true,
      planName: m['planName']?.toString(),
      speaking: m['speaking'] == true,
      writing: m['writing'] == true,
      aiGradingUsesRemaining: _int(m['aiGradingUsesRemaining']),
      speakingUsesRemaining: _int(m['speakingUsesRemaining']),
      writingUsesRemaining: _int(m['writingUsesRemaining']),
      learningPathUsesRemaining: _int(m['learningPathUsesRemaining']),
      selfStudyExpiresAt: _date(m['selfStudyExpiresAt']),
      selfStudyDaysRemaining: m['selfStudyDaysRemaining'] is num
          ? (m['selfStudyDaysRemaining'] as num).toInt()
          : null,
      purchases: purchases,
      unifiedAiUsesRemaining: _int(m['unifiedAiUsesRemaining']),
      features: features,
      legacyAiBalances: legacyBalances,
      aiFeatureCosts: featureCosts,
    );
  }

  static FeatureEntitlement _featureFromMap(Map raw) {
    final f = raw.map((k, v) => MapEntry(k.toString(), v));
    final rawRoutes = f['routes'];
    return FeatureEntitlement(
      code: f['code']?.toString() ?? '',
      name: f['name']?.toString() ?? '',
      allowed: f['allowed'] == true,
      accessMode: f['accessMode']?.toString() ?? 'PLAN_REQUIRED',
      accessSource: f['accessSource']?.toString() ?? '',
      isCoreFree: f['isCoreFree'] == true,
      requiresCredit: f['requiresCredit'] == true,
      creditsRemaining: _int(f['creditsRemaining']),
      creditCost: _int(f['creditCost']),
      lockReason: f['lockReason']?.toString(),
      unlockPath: f['unlockPath']?.toString(),
      grantedByPlanName: f['grantedByPlanName']?.toString(),
      routes: rawRoutes is Iterable
          ? rawRoutes.map((e) => e.toString()).toList(growable: false)
          : const <String>[],
    );
  }

  static LegacyAiBalance _legacyFromMap(Map raw) {
    final l = raw.map((k, v) => MapEntry(k.toString(), v));
    return LegacyAiBalance(
      category: l['category']?.toString() ?? '',
      label: l['label']?.toString() ?? '',
      remaining: _int(l['remaining']),
      earliestExpiryUtc: _date(l['earliestExpiryUtc']),
    );
  }

  static PurchasedSubscriptionRecord _purchaseFromMap(Map raw) {
    final p = raw.map((k, v) => MapEntry(k.toString(), v));
    return PurchasedSubscriptionRecord(
      id: _int(p['id']),
      planId: _int(p['planId']),
      planName: p['planName']?.toString() ?? '',
      amountPaid: _double(p['amountPaid']),
      startDate: _date(p['startDate']),
      endDate: _date(p['endDate']),
      purchasedAt: _date(p['purchasedAt']),
      active: p['active'] == true,
      aiUsesRemaining: _int(p['aiUsesRemaining']),
      status: (p['paymentStatus'] ?? p['status'])?.toString(),
      category: (p['kind'] ?? p['category'])?.toString(),
      durationDays: p['durationDays'] is num ? (p['durationDays'] as num).toInt() : null,
      aiUsesGranted: p['aiUsesGranted'] is num ? (p['aiUsesGranted'] as num).toInt() : null,
    );
  }

  @override
  Future<SubscriptionHistoryPage> fetchHistory({
    String? status,
    String? category,
    int? days,
    int page = 1,
    int pageSize = 8,
  }) async {
    final res = await _apiClient.get<Object?>(
      '/api/subscriptions/history',
      queryParameters: <String, Object?>{
        if (status != null && status.isNotEmpty) 'status': status,
        if (category != null && category.isNotEmpty) 'category': category,
        'days': ?days,
        'page': page,
        'pageSize': pageSize,
      },
    );
    final m = _asMap(res.data);
    final rawItems = m['items'];
    final items = rawItems is Iterable
        ? rawItems
              .whereType<Map>()
              .map(_purchaseFromMap)
              .toList(growable: false)
        : const <PurchasedSubscriptionRecord>[];
    final rawCategories = m['availableCategories'];
    final categories = rawCategories is Iterable
        ? rawCategories.map((e) => e.toString()).toList(growable: false)
        : const <String>[];
    return SubscriptionHistoryPage(
      items: items,
      total: _int(m['total'], items.length),
      page: _int(m['page'], page),
      pageSize: _int(m['pageSize'], pageSize),
      hasMore: m['hasMore'] == true,
      availableCategories: categories,
    );
  }

  @override
  Future<SubscriptionCheckoutResult> purchasePlan(int planId) async {
    final res = await _apiClient.post<Object?>(
      '/api/subscriptions/purchase',
      data: {'subscriptionPlanId': planId},
    );
    final m = _asMap(res.data);
    return SubscriptionCheckoutResult(
      purchaseId: _int(m['purchaseId']),
      checkoutUrl: m['checkoutUrl']?.toString() ?? '',
      expiresAt: _date(m['expiresAt']),
      resumed: m['resumed'] == true,
    );
  }

  @override
  Future<String> checkPurchaseStatus(int purchaseId) async {
    final res = await _apiClient.get<Object?>(
      '/api/subscriptions/purchases/$purchaseId',
    );
    final unwrapped = _unwrap(res.data);
    if (unwrapped is Map) {
      return unwrapped['status']?.toString() ?? 'Pending';
    }
    return unwrapped?.toString() ?? 'Pending';
  }
}
