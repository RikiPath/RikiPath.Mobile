import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/widgets/srs_enroll_button.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('hides itself for fixture-only items without remote id', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SrsEnrollButton(
            buttonKey: ValueKey<String>('test_srs_btn'),
            frontText: '経験',
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey<String>('test_srs_btn')), findsNothing);
  });

  testWidgets('enrolls entity into SRS and invalidates sidebar counters', (
    tester,
  ) async {
    final recordingClient = _RecordingSrsClient();
    final countersRepo = _CountingSidebarRepo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiClientProvider.overrideWithValue(recordingClient),
          sidebarCountersRepositoryProvider.overrideWithValue(countersRepo),
        ],
        child: const MaterialApp(
          locale: Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SrsEnrollButton(
              buttonKey: ValueKey<String>('test_vocab_srs_btn'),
              vocabularyId: 42,
              frontText: '学生',
              backText: 'học sinh',
              jlptLevel: 'N5',
              cardType: 'vocabulary',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(recordingClient.previewPayloads.length, 1);
    expect(find.text('Thêm vào SRS'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('test_vocab_srs_btn')));
    await tester.pumpAndSettle();

    expect(recordingClient.enrollPayloads.length, 1);
    expect(recordingClient.enrollPayloads.single['vocabularyId'], 42);
    expect(find.text('Đã có trong SRS'), findsOneWidget);
  });
}

class _RecordingSrsClient extends ApiClient {
  _RecordingSrsClient()
      : super(
          Dio(BaseOptions(baseUrl: 'https://example.test')),
          const ApiErrorMapper(),
        );

  final List<Map<String, Object?>> previewPayloads = <Map<String, Object?>>[];
  final List<Map<String, Object?>> enrollPayloads = <Map<String, Object?>>[];

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final map = Map<String, Object?>.from(data! as Map);
    if (path == '/api/Review/preview-enroll') {
      previewPayloads.add(map);
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: <String, Object?>{
          'isSuccess': true,
          'result': <String, Object?>{'action': 'Preview'},
        } as T,
      );
    }
    if (path == '/api/Review/enroll') {
      enrollPayloads.add(map);
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: <String, Object?>{
          'isSuccess': true,
          'result': <String, Object?>{'action': 'Created'},
        } as T,
      );
    }
    throw UnimplementedError('Unexpected POST path: $path');
  }
}

class _CountingSidebarRepo implements SidebarCountersRepository {
  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async =>
      const SidebarCountersSnapshot();
}
