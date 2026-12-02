import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/network/json_read_helpers.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';

abstract interface class SidebarCountersRepository {
  Future<SidebarCountersSnapshot> loadMyCounters();
}

class ApiSidebarCountersRepository implements SidebarCountersRepository {
  ApiSidebarCountersRepository(this._apiClient);

  final ApiClient _apiClient;

  static const String endpoint = '/api/me/sidebar-counters';

  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async {
    final response = await _apiClient.get<Object?>(endpoint);
    final payload = readEnvelopeObject(response.data);
    final rawList = payload['counters'] as List<Object?>? ?? const <Object?>[];
    final byKey = <String, SidebarCounterItem>{};
    for (final entry in rawList) {
      if (entry is! Map<Object?, Object?>) continue;
      final map = Map<String, Object?>.from(entry);
      final key = readStringOrEmpty(map, 'key');
      if (key.isEmpty) continue;
      final rawMeta = map['metadata'];
      final metadata = rawMeta is Map<Object?, Object?>
          ? Map<String, Object?>.from(rawMeta)
          : const <String, Object?>{};
      byKey[key] = SidebarCounterItem(
        key: key,
        count: readIntOrZero(map, 'count'),
        kind: readOptionalString(map, 'kind') ?? 'ActionRequired',
        metadata: metadata,
      );
    }

    final updatedAtUtc = readOptionalTimestamp(payload, 'updatedAtUtc')?.value;
    final nextDueAtUtc = readOptionalTimestamp(payload, 'nextDueAtUtc')?.value;
    final serverVersionMs =
        readOptionalInt(payload, 'serverVersionMs') ??
        updatedAtUtc?.millisecondsSinceEpoch ??
        0;

    return SidebarCountersSnapshot(
      role: readStringOrEmpty(payload, 'role'),
      updatedAtUtc: updatedAtUtc,
      serverVersionMs: serverVersionMs,
      nextDueAtUtc: nextDueAtUtc,
      counters: byKey,
    );
  }
}
