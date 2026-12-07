import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/config/app_env.dart';

final appConfigProvider = Provider<AppConfig>((ref) {
  throw StateError('AppConfig must be provided during application bootstrap.');
});

enum ApiProfile {
  localEmulator,
  remote;

  static ApiProfile parse(String value) {
    return switch (value.trim().toLowerCase()) {
      'local-emulator' => ApiProfile.localEmulator,
      'remote' => ApiProfile.remote,
      _ => throw const FormatException(
        'API_PROFILE must be local-emulator or remote.',
      ),
    };
  }
}

class AppConfig {
  static const String defaultDevelopmentEnvironment = 'development';
  static const String defaultRemoteEnvironment = 'staging';
  static const String localEmulatorApiBaseUrl =
      'http://10.0.2.2:5265';
  static const String localEmulatorSwaggerUrl =
      'http://10.0.2.2:5265/swagger/index.html';
  static const String remoteApiBaseUrl =
      'https://meetings-vessels-towards-reading.trycloudflare.com';
  static const String remoteSwaggerUrl =
      'https://meetings-vessels-towards-reading.trycloudflare.com/swagger/index.html';
  static const String localEmulatorApiLogging = 'true';
  static const String remoteApiLogging = 'false';

  static const String _undefinedDartDefine =
      '__RIKIPATH_UNDEFINED_DART_DEFINE__';

  const AppConfig({
    required this.environment,
    required this.apiProfile,
    required this.apiBaseUrl,
    required this.swaggerUrl,
    required this.enableApiLogging,
    this.configSource = 'values',
  });

  factory AppConfig.fromEnvironment() => AppConfig.fromEnvironmentAndDotEnv(null);

  /// Resolves config with explicit `--dart-define` / `--dart-define-from-file`
  /// values taking precedence over bundled `.env` values and built-in defaults.
  factory AppConfig.fromEnvironmentAndDotEnv(String? dotEnvContent) {
    const environmentValue = String.fromEnvironment(
      'APP_ENV',
      defaultValue: _undefinedDartDefine,
    );
    const apiProfileValue = String.fromEnvironment(
      'API_PROFILE',
      defaultValue: _undefinedDartDefine,
    );
    const apiBaseUrlValue = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: _undefinedDartDefine,
    );
    const swaggerUrlValue = String.fromEnvironment(
      'SWAGGER_URL',
      defaultValue: _undefinedDartDefine,
    );
    const apiLoggingValue = String.fromEnvironment(
      'ENABLE_API_LOGGING',
      defaultValue: _undefinedDartDefine,
    );

    return resolve(
      dartDefines: {
        if (environmentValue != _undefinedDartDefine)
          'APP_ENV': environmentValue,
        if (apiProfileValue != _undefinedDartDefine)
          'API_PROFILE': apiProfileValue,
        if (apiBaseUrlValue != _undefinedDartDefine)
          'API_BASE_URL': apiBaseUrlValue,
        if (swaggerUrlValue != _undefinedDartDefine)
          'SWAGGER_URL': swaggerUrlValue,
        if (apiLoggingValue != _undefinedDartDefine)
          'ENABLE_API_LOGGING': apiLoggingValue,
      },
      dotEnvContent: dotEnvContent,
    );
  }

  /// Parses simple `KEY=VALUE` `.env` text, ignoring blank lines and `#` comments.
  static Map<String, String> parseDotEnv(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const {};
    final values = <String, String>{};
    for (final line in raw.split(RegExp(r'\r\n|\n|\r'))) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final eqIndex = trimmed.indexOf('=');
      if (eqIndex <= 0) continue;
      final key = trimmed.substring(0, eqIndex).trim();
      var value = trimmed.substring(eqIndex + 1).trim();
      if (value.length >= 2 &&
          ((value.startsWith('"') && value.endsWith('"')) ||
              (value.startsWith("'") && value.endsWith("'")))) {
        value = value.substring(1, value.length - 1);
      }
      if (key.isNotEmpty) {
        values[key] = value;
      }
    }
    return values;
  }

  /// Resolves [AppConfig] using `--dart-define` values first, then `.env`
  /// entries, then profile defaults. Prevents profile mismatch if `--dart-define`
  /// switches `API_PROFILE` away from `.env`.
  static AppConfig resolve({
    required Map<String, String?> dartDefines,
    String? dotEnvContent,
  }) {
    final dotEnv = parseDotEnv(dotEnvContent);

    String? pickDefine(String key) {
      final raw = dartDefines[key]?.trim();
      if (raw == null || raw.isEmpty || raw == _undefinedDartDefine) {
        return null;
      }
      return raw;
    }

    String? pickDotEnv(String key) {
      final raw = dotEnv[key]?.trim();
      return (raw == null || raw.isEmpty) ? null : raw;
    }

    final defineProfileRaw = pickDefine('API_PROFILE');
    final dotEnvProfileRaw = pickDotEnv('API_PROFILE');
    final profileSwitchedByDefine =
        defineProfileRaw != null &&
        dotEnvProfileRaw != null &&
        defineProfileRaw.toLowerCase() != dotEnvProfileRaw.toLowerCase();

    final apiProfileRaw = defineProfileRaw ?? dotEnvProfileRaw ?? 'remote';
    final apiProfile = ApiProfile.parse(apiProfileRaw);

    final defaultEnvForProfile = apiProfile == ApiProfile.localEmulator
        ? defaultDevelopmentEnvironment
        : defaultRemoteEnvironment;
    final environmentRaw =
        pickDefine('APP_ENV') ??
        (profileSwitchedByDefine
            ? defaultEnvForProfile
            : (pickDotEnv('APP_ENV') ?? defaultEnvForProfile));

    final configSource = defineProfileRaw != null ||
            pickDefine('API_BASE_URL') != null ||
            pickDefine('APP_ENV') != null
        ? 'dart-define'
        : (dotEnv.isNotEmpty ? 'dot-env' : 'built-in-default');

    String resolveValue(
      String key, {
      String localDefault = '',
      String remoteDefault = '',
    }) {
      final defined = pickDefine(key);
      if (defined != null) return defined;
      if (!profileSwitchedByDefine) {
        final fromEnv = pickDotEnv(key);
        if (fromEnv != null) return fromEnv;
      }
      return apiProfile == ApiProfile.localEmulator
          ? localDefault
          : remoteDefault;
    }

    return AppConfig.fromValues(
      {
        'APP_ENV': environmentRaw,
        'API_PROFILE': apiProfileRaw,
        'API_BASE_URL': resolveValue(
          'API_BASE_URL',
          localDefault: localEmulatorApiBaseUrl,
          remoteDefault: remoteApiBaseUrl,
        ),
        'SWAGGER_URL': resolveValue(
          'SWAGGER_URL',
          localDefault: localEmulatorSwaggerUrl,
          remoteDefault: remoteSwaggerUrl,
        ),
        'ENABLE_API_LOGGING': resolveValue(
          'ENABLE_API_LOGGING',
          localDefault: localEmulatorApiLogging,
          remoteDefault: remoteApiLogging,
        ),
      },
      configSource: configSource,
    );
  }

  factory AppConfig.fromValues(
    Map<String, String> values, {
    String configSource = 'values',
  }) {
    final environment = AppEnv.parse(_required(values, 'APP_ENV'));
    final apiProfile = ApiProfile.parse(_required(values, 'API_PROFILE'));
    final apiBaseUrl = _absoluteHttpUri(
      _configuredValue(
        values,
        'API_BASE_URL',
        profile: apiProfile,
        localDefault: localEmulatorApiBaseUrl,
      ),
      name: 'API_BASE_URL',
      originOnly: true,
    );
    final swaggerUrl = _absoluteHttpUri(
      _configuredValue(
        values,
        'SWAGGER_URL',
        profile: apiProfile,
        localDefault: localEmulatorSwaggerUrl,
      ),
      name: 'SWAGGER_URL',
    );
    final enableApiLogging = _boolean(
      _configuredValue(
        values,
        'ENABLE_API_LOGGING',
        profile: apiProfile,
        localDefault: localEmulatorApiLogging,
        remoteDefault: remoteApiLogging,
      ),
      name: 'ENABLE_API_LOGGING',
    );

    if (apiProfile == ApiProfile.localEmulator) {
      if (environment != AppEnv.development) {
        throw const FormatException(
          'The local-emulator API profile is only valid in development.',
        );
      }
      if (apiBaseUrl.host != '10.0.2.2') {
        throw const FormatException(
          'The local-emulator API profile must target Android host alias 10.0.2.2.',
        );
      }
    } else {
      if (apiBaseUrl.scheme != 'https' || swaggerUrl.scheme != 'https') {
        throw const FormatException(
          'Remote API and Swagger endpoints must use HTTPS.',
        );
      }
      if (_isLocalHost(apiBaseUrl.host) || _isLocalHost(swaggerUrl.host)) {
        throw const FormatException(
          'The remote API profile cannot target a loopback or emulator host.',
        );
      }
    }

    if (environment.isProduction && apiBaseUrl.scheme != 'https') {
      throw const FormatException('Production API_BASE_URL must use HTTPS.');
    }
    if (environment.isProduction && enableApiLogging) {
      throw const FormatException(
        'ENABLE_API_LOGGING must be false in production.',
      );
    }

    return AppConfig(
      environment: environment,
      apiProfile: apiProfile,
      apiBaseUrl: apiBaseUrl,
      swaggerUrl: swaggerUrl,
      enableApiLogging: enableApiLogging,
      configSource: configSource,
    );
  }

  final AppEnv environment;
  final ApiProfile apiProfile;
  final Uri apiBaseUrl;
  final Uri swaggerUrl;
  final bool enableApiLogging;
  final String configSource;

  bool get shouldLogApi =>
      environment == AppEnv.development && enableApiLogging;

  static String _configuredValue(
    Map<String, String> values,
    String name, {
    required ApiProfile profile,
    String localDefault = '',
    String remoteDefault = '',
  }) {
    final value = values[name]?.trim() ?? '';
    if (value.isNotEmpty) return value;
    if (profile == ApiProfile.localEmulator) return localDefault;
    if (remoteDefault.isNotEmpty) return remoteDefault;
    return _required(values, name);
  }

  static bool _isLocalHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == 'localhost' ||
        normalized == '127.0.0.1' ||
        normalized == '::1' ||
        normalized == '10.0.2.2';
  }

  static String _required(Map<String, String> values, String name) {
    final value = values[name]?.trim() ?? '';
    if (value.isEmpty) {
      throw FormatException('$name is required.');
    }
    return value;
  }

  static Uri _absoluteHttpUri(
    String value, {
    required String name,
    bool originOnly = false,
  }) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw FormatException('$name must be an absolute HTTP(S) URL.');
    }
    if (originOnly && uri.path.isNotEmpty && uri.path != '/') {
      throw FormatException(
        '$name must contain only the deployment origin, without /api or '
        'Swagger paths.',
      );
    }

    return originOnly && uri.path == '/' ? uri.replace(path: '') : uri;
  }

  static bool _boolean(String value, {required String name}) {
    return switch (value.trim().toLowerCase()) {
      'true' => true,
      'false' => false,
      _ => throw FormatException('$name must be true or false.'),
    };
  }
}
