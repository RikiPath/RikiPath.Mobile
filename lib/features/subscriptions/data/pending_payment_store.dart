import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class PendingPaymentRecord {
  const PendingPaymentRecord({
    required this.purchaseId,
    required this.checkoutUrl,
    this.planId,
    this.planName,
    this.expiresAt,
  });

  final int purchaseId;
  final String checkoutUrl;
  final int? planId;
  final String? planName;
  final DateTime? expiresAt;

  Map<String, Object?> toJson() => <String, Object?>{
    'purchaseId': purchaseId,
    'checkoutUrl': checkoutUrl,
    if (planId != null) 'planId': planId,
    if (planName != null) 'planName': planName,
    if (expiresAt != null) 'expiresAt': expiresAt!.toUtc().toIso8601String(),
  };

  static PendingPaymentRecord? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final purchaseId = map['purchaseId'];
      final url = map['checkoutUrl'];
      if (purchaseId is! int || purchaseId <= 0) return null;
      return PendingPaymentRecord(
        purchaseId: purchaseId,
        checkoutUrl: url is String ? url : '',
        planId: map['planId'] is int ? map['planId'] as int : null,
        planName: map['planName'] is String ? map['planName'] as String : null,
        expiresAt: map['expiresAt'] is String
            ? DateTime.tryParse(map['expiresAt'] as String)?.toUtc()
            : null,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Persists in-flight purchase IDs per authenticated user so app restarts or
/// external browser redirects can still reconcile payment status with Backend.
abstract final class PendingPaymentStore {
  static String _key(int? userId) => 'pending_study_purchase_${userId ?? 0}';

  static Future<void> save(
    int? userId,
    PendingPaymentRecord record,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(userId), jsonEncode(record.toJson()));
    } catch (_) {
      // Safe fallback in headless tests without SharedPreferences.
    }
  }

  static Future<PendingPaymentRecord?> load(int? userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return PendingPaymentRecord.tryParse(prefs.getString(_key(userId)));
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear(int? userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(userId));
    } catch (_) {}
  }
}
