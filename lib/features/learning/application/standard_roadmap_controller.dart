import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/learning/data/api_standard_roadmap_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap_repository.dart';

final standardRoadmapRepositoryProvider = Provider<StandardRoadmapRepository>(
  (ref) => ApiStandardRoadmapRepository(ref.watch(apiClientProvider)),
);

final standardRoadmapProvider = FutureProvider.autoDispose<StandardRoadmap>(
  (ref) {
    ref.watch(authenticatedUserIdProvider);
    final repo = ref.watch(standardRoadmapRepositoryProvider);
    if (repo is AdaptiveRoadmapRepository) {
      return (repo as AdaptiveRoadmapRepository).loadAdaptive();
    }
    return repo.load();
  },
);
