import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/data/cohort_repository.dart';

void main() {
  group('Learner payment reconcile & cancel pending enrollment', () {
    test(
      'reconcilePayment posts exact path and reloads my courses',
      () async {
        final calls = <String>[];
        var reconciled = false;
        final dio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              calls.add('${options.method} ${options.path}');
              if (options.method == 'POST' &&
                  options.path == '/api/study-courses/77/payment/reconcile') {
                reconciled = true;
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: <String, Object?>{'isSuccess': true},
                  ),
                );
                return;
              }
              if (options.method == 'GET' &&
                  options.path == '/api/study-courses') {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: <String, Object?>{
                      'isSuccess': true,
                      'result': [
                        <String, Object?>{
                          'id': 77,
                          'studyCoursePlanId': 1,
                          'title': 'JLPT N5 Lớp Sáng',
                          'mentorId': 5,
                          'mentorName': 'Tanaka',
                          'durationMonths': 3,
                          'sessionsPerWeek': 3,
                          'totalSessions': 30,
                          'sessionMinutes': 90,
                          'amount': 2000000,
                          'paymentStatus': reconciled ? 'Paid' : 'Pending',
                          'status': reconciled ? 'Active' : 'Pending',
                          'eligibility': <String, Object?>{
                            'canClaim': false,
                            'passedOnTimeHomework': 0,
                            'requiredHomework': 1,
                            'absentSessions': 0,
                            'countedSessions': 0,
                            'reasons': const <String>[],
                          },
                          'sessions': const <Object?>[],
                          'requests': const <Object?>[],
                        },
                      ],
                    },
                  ),
                );
                return;
              }
              handler.reject(DioException(requestOptions: options));
            },
          ),
        );

        final container = ProviderContainer(
          overrides: [
            cohortRepositoryProvider.overrideWithValue(
              ApiCohortRepository(ApiClient(dio, const ApiErrorMapper())),
            ),
          ],
        );
        addTearDown(container.dispose);

        final initial = await container.read(learnerMyCoursesProvider.future);
        expect(initial.single.status, 'Pending');

        await container
            .read(learnerMyCoursesProvider.notifier)
            .reconcilePayment(77);

        final refreshed = await container.read(learnerMyCoursesProvider.future);
        expect(refreshed.single.status, 'Active');
        expect(
          calls,
          contains('POST /api/study-courses/77/payment/reconcile'),
        );
      },
    );

    test(
      'cancelPendingEnrollment posts exact cancel-pending-enrollment path',
      () async {
        final calls = <String>[];
        final dio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              calls.add('${options.method} ${options.path}');
              if (options.method == 'POST' &&
                  options.path ==
                      '/api/study-courses/77/cancel-pending-enrollment') {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: <String, Object?>{'isSuccess': true},
                  ),
                );
                return;
              }
              if (options.method == 'GET' &&
                  options.path == '/api/study-courses') {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: <String, Object?>{
                      'isSuccess': true,
                      'result': const <Object?>[],
                    },
                  ),
                );
                return;
              }
              handler.reject(DioException(requestOptions: options));
            },
          ),
        );

        final container = ProviderContainer(
          overrides: [
            cohortRepositoryProvider.overrideWithValue(
              ApiCohortRepository(ApiClient(dio, const ApiErrorMapper())),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(learnerMyCoursesProvider.future);
        await container
            .read(learnerMyCoursesProvider.notifier)
            .cancelPendingEnrollment(77);

        expect(
          calls,
          contains('POST /api/study-courses/77/cancel-pending-enrollment'),
        );
      },
    );
  });
}
