import 'package:flutter/foundation.dart';

/// Canonical sidebar counter keys returned by Backend `SidebarCounterService`.
abstract final class SidebarCounterKeys {
  static const String learnerSrsDue = 'learner.srs_due';
  static const String learnerHomeworkPending = 'learner.homework_pending';
}

@immutable
class SidebarCounterItem {
  const SidebarCounterItem({
    required this.key,
    required this.count,
    this.kind = 'ActionRequired',
    this.metadata = const <String, Object?>{},
  });

  final String key;
  final int count;
  final String kind;
  final Map<String, Object?> metadata;
}

@immutable
class SidebarCountersSnapshot {
  const SidebarCountersSnapshot({
    this.role = 'Learner',
    this.updatedAtUtc,
    this.serverVersionMs = 0,
    this.nextDueAtUtc,
    this.counters = const <String, SidebarCounterItem>{},
  });

  final String role;
  final DateTime? updatedAtUtc;
  final int serverVersionMs;
  final DateTime? nextDueAtUtc;
  final Map<String, SidebarCounterItem> counters;

  int countFor(String key) {
    final value = counters[key]?.count ?? 0;
    return value > 0 ? value : 0;
  }

  int get srsDueCount => countFor(SidebarCounterKeys.learnerSrsDue);
  int get homeworkPendingCount =>
      countFor(SidebarCounterKeys.learnerHomeworkPending);

  SidebarCounterItem? itemFor(String key) => counters[key];
}
