import 'package:flutter/foundation.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';

enum SubscriptionPlanGroup {
  selfStudy('self_study', 'Gói tự học'),
  practicePack('ai_pack', 'Gói luyện tập'),
  combo('combo', 'Gói toàn diện'),
  legacy('legacy', 'Gói trước đây');

  const SubscriptionPlanGroup(this.code, this.label);

  final String code;
  final String label;

  static const Set<String> _retiredKinds = <String>{
    'mentor',
    'mentor_legacy',
    'speaking',
    'writing',
    'ai_grading',
    'learning_path',
  };

  static bool isSellableKind(String kind) =>
      !_retiredKinds.contains(kind.trim().toLowerCase());

  static SubscriptionPlanGroup fromKind(String kind) => switch (kind.trim().toLowerCase()) {
    'self_study' => SubscriptionPlanGroup.selfStudy,
    'ai_pack' => SubscriptionPlanGroup.practicePack,
    'combo' => SubscriptionPlanGroup.combo,
    _ => SubscriptionPlanGroup.legacy,
  };
}

@immutable
class FeatureEntitlement {
  const FeatureEntitlement({
    required this.code,
    required this.name,
    required this.allowed,
    this.accessMode = 'PLAN_REQUIRED',
    this.accessSource = '',
    this.isCoreFree = false,
    this.requiresCredit = false,
    this.creditsRemaining = 0,
    this.creditCost = 0,
    this.lockReason,
    this.unlockPath,
    this.grantedByPlanName,
    this.routes = const <String>[],
  });

  final String code;
  final String name;
  final bool allowed;
  final String accessMode;
  final String accessSource;
  final bool isCoreFree;
  final bool requiresCredit;
  final int creditsRemaining;
  final int creditCost;
  final String? lockReason;
  final String? unlockPath;
  final String? grantedByPlanName;
  final List<String> routes;
}

@immutable
class LegacyAiBalance {
  const LegacyAiBalance({
    required this.category,
    required this.label,
    required this.remaining,
    this.earliestExpiryUtc,
  });

  final String category;
  final String label;
  final int remaining;
  final DateTime? earliestExpiryUtc;
}

@immutable
class ResolvedFeatureAccess {
  const ResolvedFeatureAccess({
    required this.allowed,
    this.isUnknown = false,
    this.isDisabled = false,
    this.isTestFree = false,
    this.requiresCredit = false,
    this.creditsRemaining = 0,
    this.creditCost = 0,
    this.lockReason,
    this.grantedByPlanName,
  });

  static const ResolvedFeatureAccess unknown = ResolvedFeatureAccess(
    allowed: true,
    isUnknown: true,
  );

  final bool allowed;
  final bool isUnknown;
  final bool isDisabled;
  final bool isTestFree;
  final bool requiresCredit;
  final int creditsRemaining;
  final int creditCost;
  final String? lockReason;
  final String? grantedByPlanName;
}

ResolvedFeatureAccess resolveFeatureAccess(
  StudyAccessStatus? access,
  String featureCode, {
  String? creditKey,
}) {
  if (access == null) return ResolvedFeatureAccess.unknown;
  final target = featureCode.trim().toUpperCase();
  final feature = access.features
      .where((f) => f.code.trim().toUpperCase() == target)
      .firstOrNull;
  if (feature != null) {
    final isDisabled = feature.accessMode.trim().toUpperCase() == 'DISABLED';
    final isTestFree =
        !isDisabled && feature.accessSource.trim().toUpperCase() == 'TEST_FREE';
    final cost = feature.creditCost > 0
        ? feature.creditCost
        : (creditKey != null ? (access.aiFeatureCosts[creditKey] ?? 0) : 0);
    return ResolvedFeatureAccess(
      allowed: !isDisabled && (feature.allowed || isTestFree),
      isDisabled: isDisabled,
      isTestFree: isTestFree,
      requiresCredit: feature.requiresCredit && !isTestFree,
      creditsRemaining: feature.creditsRemaining,
      creditCost: cost,
      lockReason: feature.lockReason,
      grantedByPlanName: feature.grantedByPlanName ?? access.planName,
    );
  }

  return switch (target) {
    'LESSONS_CONTENT' => ResolvedFeatureAccess(
      allowed: access.active,
      grantedByPlanName: access.planName,
      lockReason: access.active
          ? null
          : 'Bạn cần gói tự học đang hiệu lực để mở nội dung bài học này.',
    ),
    'AI_SPEAKING' => ResolvedFeatureAccess(
      allowed:
          access.speaking ||
          access.unifiedAiUsesRemaining > 0 ||
          access.speakingUsesRemaining > 0 ||
          access.aiGradingUsesRemaining > 0,
      requiresCredit: true,
      creditsRemaining: access.unifiedAiUsesRemaining > 0
          ? access.unifiedAiUsesRemaining
          : (access.speakingUsesRemaining > 0
                ? access.speakingUsesRemaining
                : access.aiGradingUsesRemaining),
      creditCost: access.aiFeatureCosts['speaking'] ?? 1,
      grantedByPlanName: access.planName,
    ),
    'AI_WRITING' => ResolvedFeatureAccess(
      allowed:
          access.writing ||
          access.unifiedAiUsesRemaining > 0 ||
          access.writingUsesRemaining > 0 ||
          access.aiGradingUsesRemaining > 0,
      requiresCredit: true,
      creditsRemaining: access.unifiedAiUsesRemaining > 0
          ? access.unifiedAiUsesRemaining
          : (access.writingUsesRemaining > 0
                ? access.writingUsesRemaining
                : access.aiGradingUsesRemaining),
      creditCost: access.aiFeatureCosts['writing'] ?? 1,
      grantedByPlanName: access.planName,
    ),
    _ => ResolvedFeatureAccess(
      allowed: true,
      grantedByPlanName: access.planName,
    ),
  };
}

@immutable
class SubscriptionPlanOffer {
  const SubscriptionPlanOffer({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationDays,
    required this.aiUses,
    required this.isPopular,
    required this.kind,
    this.features = const <String>[],
    this.sortOrder = 0,
  });

  final int id;
  final String name;
  final String? description;
  final double price;
  final int durationDays;
  final int aiUses;
  final bool isPopular;
  final String kind;
  final List<String> features;
  final int sortOrder;

  SubscriptionPlanGroup get planGroup => SubscriptionPlanGroup.fromKind(kind);

  bool get isSellable => SubscriptionPlanGroup.isSellableKind(kind);

  String get kindLabel => switch (kind.trim().toLowerCase()) {
    'self_study' => 'Gói tự học',
    'ai_pack' => 'Gói luyện tập',
    'combo' => 'Gói toàn diện',
    'speaking' => 'Luyện nói',
    'writing' => 'Luyện viết',
    'ai_grading' => 'Chấm bài tự động',
    'learning_path' => 'Lộ trình cá nhân hóa',
    _ => 'Gói tự học',
  };
}

@immutable
class PurchasedSubscriptionRecord {
  const PurchasedSubscriptionRecord({
    required this.id,
    required this.planId,
    required this.planName,
    required this.amountPaid,
    required this.active,
    required this.aiUsesRemaining,
    this.startDate,
    this.endDate,
    this.purchasedAt,
    this.status,
    this.category,
    this.durationDays,
    this.aiUsesGranted,
  });

  final int id;
  final int planId;
  final String planName;
  final double amountPaid;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? purchasedAt;
  final bool active;
  final int aiUsesRemaining;
  final String? status;
  final String? category;
  final int? durationDays;
  final int? aiUsesGranted;
}

@immutable
class SubscriptionHistoryPage {
  const SubscriptionHistoryPage({
    this.items = const <PurchasedSubscriptionRecord>[],
    this.total = 0,
    this.page = 1,
    this.pageSize = 8,
    this.hasMore = false,
    this.availableCategories = const <String>[],
  });

  final List<PurchasedSubscriptionRecord> items;
  final int total;
  final int page;
  final int pageSize;
  final bool hasMore;
  final List<String> availableCategories;
}

@immutable
class StudyAccessStatus {
  const StudyAccessStatus({
    required this.active,
    required this.speaking,
    required this.writing,
    required this.aiGradingUsesRemaining,
    required this.speakingUsesRemaining,
    required this.writingUsesRemaining,
    required this.learningPathUsesRemaining,
    required this.purchases,
    this.planName,
    this.selfStudyExpiresAt,
    this.selfStudyDaysRemaining,
    this.unifiedAiUsesRemaining = 0,
    this.features = const <FeatureEntitlement>[],
    this.legacyAiBalances = const <LegacyAiBalance>[],
    this.aiFeatureCosts = const <String, int>{},
  });

  final bool active;
  final String? planName;
  final bool speaking;
  final bool writing;
  final int aiGradingUsesRemaining;
  final int speakingUsesRemaining;
  final int writingUsesRemaining;
  final int learningPathUsesRemaining;
  final DateTime? selfStudyExpiresAt;
  final int? selfStudyDaysRemaining;
  final List<PurchasedSubscriptionRecord> purchases;
  final int unifiedAiUsesRemaining;
  final List<FeatureEntitlement> features;
  final List<LegacyAiBalance> legacyAiBalances;
  final Map<String, int> aiFeatureCosts;
}

@immutable
class SubscriptionCheckoutResult {
  const SubscriptionCheckoutResult({
    required this.purchaseId,
    required this.checkoutUrl,
    this.expiresAt,
    this.resumed = false,
  });

  final int purchaseId;
  final String checkoutUrl;
  final DateTime? expiresAt;
  final bool resumed;
}

bool isSubscriptionOrAiGateError(Object error) =>
    error is ApiError &&
    const <String>{
      'SELF_STUDY_PACKAGE_REQUIRED',
      'WRITING_PACKAGE_REQUIRED',
      'SPEAKING_PACKAGE_REQUIRED',
      'AI_CREDIT_REQUIRED',
      'FEATURE_PLAN_REQUIRED',
      'FEATURE_DISABLED',
      'FEATURE_POLICY_RESTRICTED',
      'LEARNING_PATH_PACKAGE_REQUIRED',
      'SUBSCRIPTION_REQUIRED',
      'LEARNING_PATH_AI_QUOTA',
    }.contains(error.errorCode);
