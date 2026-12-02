import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';

final sidebarCountersRepositoryProvider = Provider<SidebarCountersRepository>(
  (ref) => ApiSidebarCountersRepository(ref.watch(apiClientProvider)),
);

final sidebarCountersProvider =
    AsyncNotifierProvider<SidebarCountersController, SidebarCountersSnapshot>(
      SidebarCountersController.new,
    );

class SidebarCountersController extends AsyncNotifier<SidebarCountersSnapshot> {
  @override
  Future<SidebarCountersSnapshot> build() async {
    final session = ref.watch(authSessionControllerProvider);
    if (session.value != AuthSessionState.authenticated ||
        session.currentRole?.isMobileSupported != true) {
      return const SidebarCountersSnapshot();
    }
    try {
      return await ref.read(sidebarCountersRepositoryProvider).loadMyCounters();
    } catch (_) {
      return state.value ?? const SidebarCountersSnapshot();
    }
  }

  /// Refreshes counters with out-of-order response protection using
  /// `serverVersionMs` (matching Web `shouldAcceptCounterResponse`).
  Future<void> refresh() async {
    final session = ref.read(authSessionControllerProvider);
    if (session.value != AuthSessionState.authenticated ||
        session.currentRole?.isMobileSupported != true) {
      state = const AsyncData(SidebarCountersSnapshot());
      return;
    }
    try {
      final next = await ref
          .read(sidebarCountersRepositoryProvider)
          .loadMyCounters();
      final prev = state.value;
      if (prev != null &&
          prev.serverVersionMs > 0 &&
          next.serverVersionMs > 0 &&
          next.serverVersionMs < prev.serverVersionMs &&
          prev.role.toLowerCase() == next.role.toLowerCase()) {
        return;
      }
      state = AsyncData(next);
    } catch (_) {
      // Keep last known counters silently; never disrupt UI.
    }
  }
}
