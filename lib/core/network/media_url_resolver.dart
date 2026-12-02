import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/config/app_config.dart';

final mediaBaseUrlProvider = Provider<Uri?>((ref) {
  try {
    return ref.watch(appConfigProvider).apiBaseUrl;
  } catch (_) {
    return null;
  }
});

/// Resolves absolute HTTP(S) URLs as-is and turns relative Backend media paths
/// (such as `/api/audio/library/...` or `/api/FileStorage/...`) into absolute
/// URIs anchored on [apiBaseUrl].
abstract final class MediaUrlResolver {
  static Uri? resolveUri(String? rawUrl, {Uri? apiBaseUrl}) {
    final trimmed = rawUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    final parsed = Uri.tryParse(trimmed);
    if (parsed == null) return null;

    if (parsed.hasScheme) {
      final scheme = parsed.scheme.toLowerCase();
      if ((scheme == 'http' || scheme == 'https') && parsed.hasAuthority) {
        return parsed;
      }
      return null;
    }

    if (apiBaseUrl == null) return null;
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    final resolved = apiBaseUrl.resolve(normalizedPath);
    final resolvedScheme = resolved.scheme.toLowerCase();
    if ((resolvedScheme == 'http' || resolvedScheme == 'https') &&
        resolved.hasAuthority) {
      return resolved;
    }
    return null;
  }

  static String? resolveString(String? rawUrl, {Uri? apiBaseUrl}) {
    return resolveUri(rawUrl, apiBaseUrl: apiBaseUrl)?.toString();
  }
}
