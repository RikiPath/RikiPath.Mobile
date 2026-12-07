import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/database/app_database.dart';
import 'package:rikipath_mobile/core/database/database_provider.dart';
import 'package:rikipath_mobile/core/storage/json_preference_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sessionResetServiceProvider = Provider<SessionResetService>((ref) {
  return SessionResetService(
    database: ref.watch(appDatabaseProvider),
    preferenceStore: ref.watch(jsonPreferenceStoreProvider),
  );
});

/// Clears user-scoped SQLite tables and local preference caches on logout or
/// active account changes while preserving device-wide preferences such as
/// the selected app language (`preferred_language_code`).
class SessionResetService {
  SessionResetService({
    required this.database,
    required this.preferenceStore,
  });

  final AppDatabase database;
  final JsonPreferenceStore preferenceStore;

  static const String _preservedLocaleKey = 'preferred_language_code';
  static const List<String> _userScopedPrefixes = <String>[
    'r3_learner_journey_',
    'placement_draft_v1:',
    'placement_dismissed_v1:',
    'r3_3_fixture_notebook_',
    'r3_fixture_notebook_',
    'r3_practice_session_',
    'lesson_notes_',
    'lesson_resume_',
    'pending_study_purchase_',
    'auth.mentor_application_intent',
  ];

  static bool isUserScopedKey(String key) {
    if (key == _preservedLocaleKey || key == 'rikipath_push_device_id') {
      return false;
    }
    for (final prefix in _userScopedPrefixes) {
      if (key.startsWith(prefix)) return true;
    }
    return false;
  }

  Future<void> clearAllCaches() async {
    try {
      await database.clearAllUserData();
    } catch (_) {
      // Best-effort cleanup; never block sign-out.
    }

    for (final key in const <String>[
      'r3_learner_journey_v1',
      'r3_3_fixture_notebook_v2',
      'r3_fixture_notebook_v1',
      'auth.mentor_application_intent',
    ]) {
      try {
        await preferenceStore.remove(key);
      } catch (_) {}
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final keysToRemove = prefs
          .getKeys()
          .where(isUserScopedKey)
          .toList(growable: false);
      for (final key in keysToRemove) {
        await prefs.remove(key);
      }
    } catch (_) {
      // Safe fallback in headless tests without platform SharedPreferences.
    }

    try {
      final asyncPrefs = SharedPreferencesAsync();
      final keys = await asyncPrefs.getKeys();
      for (final key in keys.where(isUserScopedKey)) {
        await asyncPrefs.remove(key);
      }
    } catch (_) {}
  }
}
