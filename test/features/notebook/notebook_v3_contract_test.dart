import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/analytics/domain/analytics_repository.dart';
import 'package:rikipath_mobile/features/analytics/domain/learner_analytics.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_controller.dart';
import 'package:rikipath_mobile/features/notebook/data/api_notebook_repository.dart';
import 'package:rikipath_mobile/features/notebook/data/notebook_v3_mapper.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_repository.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';
import 'package:rikipath_mobile/features/notebook/presentation/notebook_screen.dart';
import 'package:rikipath_mobile/features/notifications/application/notification_controller.dart';
import 'package:rikipath_mobile/features/notifications/domain/app_notification.dart';
import 'package:rikipath_mobile/features/notifications/domain/notification_repository.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

import '../../support/test_auth_session.dart';

void main() {
  group('Notebook V3 Mapper & Rich Document Codec', () {
    test(
      'NotebookV3Mapper accepts Backend synthetic orphan folder id == 0',
      () {
        final tree = NotebookV3Mapper.treeFromJson(<String, Object?>{
          'folders': <Object?>[
            <String, Object?>{
              'id': 0,
              'name': 'Sổ tay chung',
              'isDefault': true,
              'sortOrder': -1,
              'revision': 1,
              'fileCount': 1,
              'pageCount': 1,
              'savedItemCount': 0,
              'files': <Object?>[
                <String, Object?>{
                  'id': 5,
                  'folderId': null,
                  'folderName': 'Sổ tay chung',
                  'name': 'Ghi chú nhanh',
                  'pages': <Object?>[_pageSummaryJson(false)],
                },
              ],
            },
          ],
          'stats': <String, Object?>{
            'totalFolders': 1,
            'totalFiles': 1,
            'totalPages': 1,
          },
        });

        expect(tree.folders, hasLength(1));
        expect(tree.folders.single.id, 0);
        expect(tree.folders.single.name, 'Sổ tay chung');
        expect(tree.folders.single.files.single.pages.single.id, 11);
      },
    );

    test(
      'NotebookContentDocument encodes and parses canonical Web/Backend AST',
      () {
        final encoded = NotebookContentDocument.encodeParagraphs(
          '# Chủ đề N3\n'
          '## Mục tiêu\n'
          '- [ ] Học 10 từ mới\n'
          '- [x] Ôn Kanji\n'
          '- Ghi chú phụ\n'
          '1. Bước một\n'
          '> Trích dẫn mẫu',
        );
        final decoded = jsonDecode(encoded) as Map<String, Object?>;
        final blocks = (decoded['blocks']! as List<Object?>)
            .cast<Map<String, Object?>>();

        expect(blocks[0]['type'], 'heading');
        expect(blocks[0]['level'], 1);
        expect(blocks[2]['type'], 'checklist_item');
        expect(blocks[2]['checked'], isFalse);
        expect(blocks[3]['type'], 'checklist_item');
        expect(blocks[3]['checked'], isTrue);
        expect(blocks[4]['type'], 'bullet_item');
        expect(blocks[5]['type'], 'ordered_item');
        expect(blocks[6]['type'], 'quote');
        expect((blocks[0]['runs']! as List<Object?>).single, <String, Object?>{
          'text': 'Chủ đề N3',
        });

        final parsed = NotebookContentDocument.parseDocument(encoded);
        expect(
          NotebookContentDocument.countChecklist(parsed),
          (total: 2, completed: 1),
        );
        expect(
          NotebookContentDocument.documentToEditableText(parsed),
          '# Chủ đề N3\n'
          '## Mục tiêu\n'
          '- [ ] Học 10 từ mới\n'
          '- [x] Ôn Kanji\n'
          '- Ghi chú phụ\n'
          '1. Bước một\n'
          '> Trích dẫn mẫu',
        );
      },
    );
  });

  group('ApiNotebookRepository V3 contract', () {
    test(
      'loads tree, toggles favorite, CRUD entries, quick-saves, searches, and enrolls SRS',
      () async {
        final client = _RecordingNotebookV3ApiClient();
        final repo = ApiNotebookRepository(client);

        final tree = await repo.loadTree();
        expect(tree.stats.totalFolders, 1);
        expect(
          tree.folders.single.files.single.pages.single.title,
          'Ngữ pháp N3',
        );

        final fav = await repo.togglePageFavorite(11, true);
        expect(fav.isFavorite, isTrue);

        final favList = await repo.loadFavoritePages();
        expect(favList.single.id, 11);

        final savedPage = await repo.loadSavedItems(kind: 'vocabulary');
        expect(savedPage.items.single.term, '経験');

        final searchResult = await repo.searchAll('経験');
        expect(searchResult.savedItems.single.noteEntryId, 501);

        final added = await repo.addSavedItem(
          notebookPageId: 11,
          word: '努力',
          reading: 'どりょく',
          meaning: 'Nỗ lực',
        );
        expect(added.term, '努力');

        final updatedEntry = await repo.updateEntry(
          501,
          note: 'Ghi chú mới',
          highlightColor: 'mint',
          expectedRevision: 1,
        );
        expect(updatedEntry.note, 'Ghi chú mới');

        await repo.deleteEntry(501);

        final quick = await repo.quickSave(
          text: '約束',
          reading: 'やくそく',
          meaning: 'Lời hứa',
          enrollSrs: true,
        );
        expect(quick.term, '約束');

        final enrolled = await repo.enrollEntryToSrs(501);
        expect(enrolled.reviewCardId, 900);

        await repo.updatePage(
          11,
          title: 'Ngữ pháp N3 (đã sửa)',
          contentJson: NotebookContentDocument.encodeParagraphs(
            'Dòng 1\n- [ ] Ôn tập',
          ),
        );

        expect(
          client.calls,
          containsAll(<String>[
            'GET /api/Notebook/tree',
            'PATCH /api/Notebook/pages/11/favorite',
            'GET /api/Notebook/pages/favorites',
            'GET /api/Notebook/saved-items',
            'GET /api/Notebook/search',
            'POST /api/Notebook/entries',
            'PUT /api/Notebook/entries/501',
            'DELETE /api/Notebook/entries/501',
            'POST /api/Notebook/quick-save',
            'POST /api/Notebook/entries/501/srs',
            'PUT /api/Notebook/pages/11',
          ]),
        );
      },
    );
  });

  group('NotebookScreen & Workspace V3 UI under AppTheme.light', () {
    Future<void> pumpNotebookApp(
      WidgetTester tester,
      _FakeNotebookV3Repo repo, {
      Size size = const Size(390, 844),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionControllerProvider.overrideWith(
              (_) => createTestAuthSession(),
            ),
            notebookRepositoryProvider.overrideWithValue(repo),
            sidebarCountersRepositoryProvider.overrideWithValue(
              _SpySidebarCountersRepo(),
            ),
            analyticsRepositoryProvider.overrideWithValue(
              _StubAnalyticsRepo(),
            ),
            notificationRepositoryProvider.overrideWithValue(
              _StubNotificationRepo(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const NotebookScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'Phone layout lists notes, then opens a full-screen autosaving editor',
      (tester) async {
        final repo = _FakeNotebookV3Repo();
        await pumpNotebookApp(tester, repo);

        expect(tester.takeException(), isNull);
        expect(repo.legacyLoadCollectionsCalled, isFalse);
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_open_tree_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_create_button')),
          findsOneWidget,
        );
        // Master view: the editor is not inlined under the list.
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_page_title_field')),
          findsNothing,
        );
        expect(find.text('Lưu thay đổi'), findsNothing);

        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_note_card_11')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_page_title_field')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_mode_preview')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_page_save_button')),
          findsNothing,
        );

        // Typing autosaves after a short pause.
        await tester.enterText(
          find.byKey(const ValueKey<String>('notebook_v3_page_body_field')),
          'Nội dung mới\n- [ ] Ôn tập',
        );
        await tester.pump();
        expect(find.text('Đang lưu...'), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(repo.updatePageCalled, isTrue);
        expect(find.text('Đã tự động lưu'), findsOneWidget);

        // Checklist opens in its own sheet instead of a preview mode.
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_checklist_button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CheckboxListTile), findsOneWidget);
        await tester.tap(find.byTooltip('Đóng').last);
        await tester.pumpAndSettle();

        // Saved vocabulary lives in its own segment.
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_editor_tab_items')),
        );
        await tester.pumpAndSettle();
        final srsBtn = find.byKey(
          const ValueKey<String>('notebook_v3_item_srs_501'),
        );
        await tester.ensureVisible(srsBtn);
        await tester.tap(srsBtn);
        await tester.pumpAndSettle();
        expect(repo.enrolledIds, contains(501));

        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_editor_back_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_note_card_11')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Wide layout keeps the inline page editor with write/preview modes',
      (tester) async {
        final repo = _FakeNotebookV3Repo();
        await pumpNotebookApp(tester, repo, size: const Size(1024, 900));

        expect(tester.takeException(), isNull);
        expect(repo.legacyLoadCollectionsCalled, isFalse);
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_open_tree_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_create_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_page_title_field')),
          findsOneWidget,
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('notebook_v3_page_save_button')),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_page_save_button')),
        );
        await tester.pumpAndSettle();
        expect(repo.updatePageCalled, isTrue);

        // Toggle preview mode and verify checklist checkbox renders cleanly.
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('notebook_v3_mode_preview')),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_mode_preview')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CheckboxListTile), findsOneWidget);

        // Enroll saved item to SRS inside page saved items card.
        final srsBtn = find.byKey(
          const ValueKey<String>('notebook_v3_item_srs_501'),
        );
        await tester.ensureVisible(srsBtn);
        await tester.tap(srsBtn);
        await tester.pumpAndSettle();
        expect(repo.enrolledIds, contains(501));
      },
    );

    testWidgets(
      'Nav tree sheet navigates Folder -> File -> Page, Favorites, and All Saved Items under AppTheme.light',
      (tester) async {
        final repo = _FakeNotebookV3Repo();
        await pumpNotebookApp(tester, repo);

        // Open tree sheet and select folder.
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_open_tree_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_folder_1')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_folder_1')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_folder_view_1')),
          findsOneWidget,
        );

        // Tap file card -> FileContextView.
        await tester.tap(find.text('Sổ bài 1'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_file_view_5')),
          findsOneWidget,
        );

        // Tap Favorites strip -> Favorites view.
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('notebook_v3_tab_favorites')),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_tab_favorites')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_favorites_view')),
          findsOneWidget,
        );

        // Tap Saved strip -> AllSavedItemsView + filter + detail sheet + update/delete.
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('notebook_v3_tab_saved')),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_tab_saved')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_saved_items_view')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_kind_filter')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_kind_vocabulary')).last,
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_saved_card_501')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_detail_note_field')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const ValueKey<String>('notebook_v3_detail_note_field')),
          'Mẹo ghi nhớ mới',
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('notebook_v3_detail_save_btn')),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_detail_save_btn')),
        );
        await tester.pumpAndSettle();
        expect(repo.updatedEntryIds, contains(501));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Page Editor displays revision conflict banner and reloads latest on NOTEBOOK_REVISION_CONFLICT',
      (tester) async {
        final repo = _FakeNotebookV3Repo()..throwConflictOnNextUpdate = true;
        await pumpNotebookApp(tester, repo);

        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_note_card_11')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey<String>('notebook_v3_page_body_field')),
          'Sửa nội dung',
        );
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('notebook_v3_reload_conflict_btn')),
          findsOneWidget,
        );
        // Leaving with a conflict keeps the learner on the editor.
        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_editor_back_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_page_body_field')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_reload_conflict_btn')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('notebook_v3_reload_conflict_btn')),
          findsNothing,
        );
        expect(find.textContaining('Nội dung mẫu'), findsWidgets);
      },
    );

    testWidgets(
      'Unified Create sheet creates folder and saved item cleanly under AppTheme.light',
      (tester) async {
        final repo = _FakeNotebookV3Repo();
        await pumpNotebookApp(tester, repo);

        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_create_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('notebook_v3_create_kind_folder')),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('notebook_v3_create_name_field')),
          'JLPT N2',
        );
        await tester.ensureVisible(
          find.byKey(
            const ValueKey<String>('notebook_v3_create_submit_button'),
          ),
        );
        await tester.tap(
          find.byKey(
            const ValueKey<String>('notebook_v3_create_submit_button'),
          ),
        );
        await tester.pumpAndSettle();

        expect(repo.createdFolders, contains('JLPT N2'));
        expect(tester.takeException(), isNull);
      },
    );
  });
}

class _RecordingNotebookV3ApiClient extends ApiClient {
  _RecordingNotebookV3ApiClient()
      : super(
          Dio(BaseOptions(baseUrl: 'https://example.test')),
          const ApiErrorMapper(),
        );

  final List<String> calls = <String>[];

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add('GET $path');
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, Object?>{
        'isSuccess': true,
        'result': switch (path) {
          '/api/Notebook/tree' => _treeJson(),
          '/api/Notebook/pages/favorites' => <Object?>[_pageSummaryJson(true)],
          '/api/Notebook/saved-items' => <String, Object?>{
            'items': <Object?>[_savedItemJson()],
            'page': 1,
            'pageSize': 24,
            'totalCount': 1,
            'totalPages': 1,
          },
          '/api/Notebook/search' => <String, Object?>{
            'query': '経験',
            'folders': <Object?>[],
            'files': <Object?>[],
            'pages': <Object?>[_pageSummaryJson(false)],
            'savedItems': <Object?>[_savedItemJson()],
            'totalSavedItems': 1,
          },
          _ => throw UnimplementedError('GET $path'),
        },
      } as T,
    );
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add('POST $path');
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, Object?>{
        'isSuccess': true,
        'result': switch (path) {
          '/api/Notebook/entries' => <String, Object?>{
            ..._savedItemJson(),
            'noteEntryId': 503,
            'term': '努力',
            'reading': 'どりょく',
            'meaning': 'Nỗ lực',
          },
          '/api/Notebook/quick-save' => <String, Object?>{
            ..._savedItemJson(),
            'noteEntryId': 502,
            'term': '約束',
            'reading': 'やくそく',
            'meaning': 'Lời hứa',
            'reviewCardId': 901,
          },
          '/api/Notebook/entries/501/srs' => <String, Object?>{
            ..._savedItemJson(),
            'reviewCardId': 900,
          },
          _ => throw UnimplementedError('POST $path'),
        },
      } as T,
    );
  }

  @override
  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add('PUT $path');
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, Object?>{
        'isSuccess': true,
        'result': switch (path) {
          '/api/Notebook/entries/501' => <String, Object?>{
            ..._savedItemJson(),
            'note': 'Ghi chú mới',
            'highlightColor': 'mint',
            'revision': 2,
          },
          _ => _pageDetailJson(),
        },
      } as T,
    );
  }

  @override
  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add('DELETE $path');
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, Object?>{'isSuccess': true, 'result': null} as T,
    );
  }

  @override
  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add('PATCH $path');
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, Object?>{
        'isSuccess': true,
        'result': _pageSummaryJson(true),
      } as T,
    );
  }
}

Map<String, Object?> _treeJson() => <String, Object?>{
  'folders': <Object?>[
    <String, Object?>{
      'id': 1,
      'name': 'JLPT N3',
      'fileCount': 1,
      'pageCount': 1,
      'savedItemCount': 1,
      'files': <Object?>[
        <String, Object?>{
          'id': 5,
          'folderId': 1,
          'folderName': 'JLPT N3',
          'name': 'Sổ bài 1',
          'pageCount': 1,
          'savedItemCount': 1,
          'pages': <Object?>[_pageSummaryJson(false)],
        },
      ],
    },
  ],
  'stats': <String, Object?>{
    'totalFolders': 1,
    'totalFiles': 1,
    'totalPages': 1,
    'totalSavedItems': 1,
    'favoritePagesCount': 0,
  },
};

Map<String, Object?> _pageSummaryJson(bool fav) => <String, Object?>{
  'id': 11,
  'fileId': 5,
  'fileName': 'Sổ bài 1',
  'folderId': 1,
  'folderName': 'JLPT N3',
  'title': 'Ngữ pháp N3',
  'excerpt': 'Tóm tắt trọng tâm',
  'isFavorite': fav,
  'revision': 2,
};

Map<String, Object?> _pageDetailJson() => <String, Object?>{
  ..._pageSummaryJson(false),
  'contentJson':
      '{"type":"doc","version":1,"blocks":[{"id":"b1","type":"paragraph","runs":[{"text":"Nội dung trang"}]},{"id":"b2","type":"checklist_item","checked":false,"runs":[{"text":"Ôn tập"}]}]}',
  'contentPlainText': 'Nội dung trang',
  'savedItems': <Object?>[_savedItemJson()],
};

Map<String, Object?> _savedItemJson() => <String, Object?>{
  'noteEntryId': 501,
  'learnerNoteId': 5,
  'fileName': 'Sổ bài 1',
  'notebookPageId': 11,
  'notebookPageTitle': 'Ngữ pháp N3',
  'folderId': 1,
  'folderName': 'JLPT N3',
  'contentType': 'vocabulary',
  'itemKind': 'vocabulary',
  'term': '経験',
  'reading': 'けいけん',
  'meaning': 'Kinh nghiệm',
  'revision': 1,
  'tags': <Object?>['N3'],
};

class _FakeNotebookV3Repo implements NotebookRepository, NotebookV3Repository {
  bool updatePageCalled = false;
  bool throwConflictOnNextUpdate = false;
  bool legacyLoadCollectionsCalled = false;
  final List<int> enrolledIds = <int>[];
  final List<int> updatedEntryIds = <int>[];
  final List<String> createdFolders = <String>[];

  static const _item = NotebookSavedItem(
    noteEntryId: 501,
    learnerNoteId: 5,
    fileName: 'Sổ bài 1',
    notebookPageId: 11,
    notebookPageTitle: 'Ngữ pháp N3',
    folderId: 1,
    folderName: 'JLPT N3',
    contentType: 'vocabulary',
    itemKind: 'vocabulary',
    term: '経験',
    reading: 'けいけん',
    meaning: 'Kinh nghiệm',
    revision: 1,
  );

  @override
  Future<NotebookTree> loadTree() async => NotebookTree(
    folders: <NotebookFolderTree>[
      const NotebookFolderTree(
        id: 1,
        name: 'JLPT N3',
        fileCount: 1,
        pageCount: 1,
        savedItemCount: 1,
        files: <NotebookFileTree>[
          NotebookFileTree(
            id: 5,
            folderId: 1,
            folderName: 'JLPT N3',
            name: 'Sổ bài 1',
            pageCount: 1,
            savedItemCount: 1,
            pages: <NotebookPageSummary>[
              NotebookPageSummary(
                id: 11,
                fileId: 5,
                fileName: 'Sổ bài 1',
                folderId: 1,
                folderName: 'JLPT N3',
                title: 'Ngữ pháp N3',
                excerpt: 'Tóm tắt',
              ),
            ],
          ),
        ],
      ),
      for (var i = 0; i < createdFolders.length; i++)
        NotebookFolderTree(id: 100 + i, name: createdFolders[i]),
    ],
    stats: NotebookV3Stats(
      totalFolders: 1 + createdFolders.length,
      totalFiles: 1,
      totalPages: 1,
      totalSavedItems: 1,
    ),
  );

  @override
  Future<NotebookPageDetail> loadPage(int pageId) async => NotebookPageDetail(
    id: pageId,
    fileId: 5,
    fileName: 'Sổ bài 1',
    folderId: 1,
    folderName: 'JLPT N3',
    title: 'Ngữ pháp N3',
    contentJson:
        '{"type":"doc","version":1,"blocks":[{"id":"b1","type":"paragraph","runs":[{"text":"Nội dung mẫu"}]},{"id":"b2","type":"checklist_item","checked":false,"runs":[{"text":"Ôn tập"}]}]}',
    contentPlainText: 'Nội dung mẫu',
    revision: 1,
    savedItems: <NotebookSavedItem>[
      if (enrolledIds.contains(501))
        const NotebookSavedItem(
          noteEntryId: 501,
          learnerNoteId: 5,
          fileName: 'Sổ bài 1',
          notebookPageId: 11,
          notebookPageTitle: 'Ngữ pháp N3',
          folderId: 1,
          folderName: 'JLPT N3',
          contentType: 'vocabulary',
          itemKind: 'vocabulary',
          term: '経験',
          reading: 'けいけん',
          meaning: 'Kinh nghiệm',
          reviewCardId: 88,
        )
      else
        _item,
    ],
  );

  @override
  Future<NotebookPageDetail> updatePage(
    int pageId, {
    String? title,
    String? contentJson,
    int? fileId,
    bool? isFavorite,
    int? expectedRevision,
  }) async {
    if (throwConflictOnNextUpdate) {
      throwConflictOnNextUpdate = false;
      throw const ConflictError(
        message: 'Trang vừa được cập nhật ở nơi khác.',
        errorCode: 'NOTEBOOK_REVISION_CONFLICT',
      );
    }
    updatePageCalled = true;
    return NotebookPageDetail(
      id: pageId,
      fileId: 5,
      fileName: 'Sổ bài 1',
      folderId: 1,
      folderName: 'JLPT N3',
      title: title ?? 'Ngữ pháp N3',
      contentJson: contentJson ?? '{}',
      contentPlainText: '',
      revision: 2,
      savedItems: const <NotebookSavedItem>[_item],
    );
  }

  @override
  Future<List<NotebookPageSummary>> loadFavoritePages() async =>
      const <NotebookPageSummary>[];

  @override
  Future<NotebookSavedItemsPage> loadSavedItems({
    String? search,
    String? kind,
    int? pageId,
    int? fileId,
    int? folderId,
    bool? favoriteOnly,
    String sortBy = 'recent',
    int page = 1,
    int pageSize = 24,
  }) async => const NotebookSavedItemsPage(
    totalCount: 1,
    totalPages: 1,
    items: <NotebookSavedItem>[_item],
  );

  @override
  Future<NotebookSavedItem> addSavedItem({
    int learnerNoteId = 0,
    int? notebookPageId,
    required String word,
    String? reading,
    required String meaning,
    String? note,
    String itemKind = 'manual',
    String? highlightColor,
    String? exampleSentence,
    bool enrollSrs = false,
  }) async => NotebookSavedItem(
    noteEntryId: 503,
    learnerNoteId: 5,
    notebookPageId: notebookPageId,
    contentType: itemKind,
    itemKind: itemKind,
    term: word,
    reading: reading,
    meaning: meaning,
    note: note,
    reviewCardId: enrollSrs ? 89 : null,
  );

  @override
  Future<NotebookSavedItem> updateEntry(
    int noteEntryId, {
    int? notebookPageId,
    int? learnerNoteId,
    String? word,
    String? reading,
    String? meaning,
    String? note,
    String? itemKind,
    String? highlightColor,
    String? exampleSentence,
    bool? isFavorite,
    int? expectedRevision,
  }) async {
    updatedEntryIds.add(noteEntryId);
    return NotebookSavedItem(
      noteEntryId: noteEntryId,
      learnerNoteId: 5,
      notebookPageId: notebookPageId ?? 11,
      contentType: 'vocabulary',
      itemKind: itemKind ?? 'vocabulary',
      term: word ?? '経験',
      reading: reading ?? 'けいけん',
      meaning: meaning ?? 'Kinh nghiệm',
      note: note,
      highlightColor: highlightColor,
      revision: 2,
    );
  }

  @override
  Future<void> deleteEntry(int noteEntryId) async {}

  @override
  Future<NotebookSavedItem> enrollEntryToSrs(int noteEntryId) async {
    enrolledIds.add(noteEntryId);
    return NotebookSavedItem(
      noteEntryId: noteEntryId,
      learnerNoteId: 5,
      contentType: 'vocabulary',
      itemKind: 'vocabulary',
      term: '経験',
      meaning: 'Kinh nghiệm',
      reviewCardId: 88,
    );
  }

  @override
  Future<NotebookFolderTree> createFolder(String name) async {
    createdFolders.add(name);
    return NotebookFolderTree(id: 100 + createdFolders.length, name: name);
  }

  @override
  Future<NotebookFolderTree> renameFolder(
    int folderId,
    String name, {
    int? expectedRevision,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteFolder(int folderId, {bool cascade = true}) =>
      throw UnimplementedError();

  @override
  Future<NotebookFileTree> createFile({
    required int? folderId,
    required String name,
    String? description,
  }) => throw UnimplementedError();

  @override
  Future<NotebookFileTree> updateFile(
    int fileId, {
    String? name,
    String? description,
    int? folderId,
    int? expectedRevision,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteFile(int fileId, {bool cascade = true}) =>
      throw UnimplementedError();

  @override
  Future<NotebookPageDetail> createPage({
    required int fileId,
    required String title,
    String? contentJson,
  }) => throw UnimplementedError();

  @override
  Future<NotebookPageSummary> togglePageFavorite(int pageId, bool isFavorite) =>
      throw UnimplementedError();

  @override
  Future<void> deletePage(int pageId) => throw UnimplementedError();

  @override
  Future<NotebookSearchResult> searchAll(String query, {int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<NotebookSavedItem> quickSave({
    int? notebookPageId,
    required String text,
    String? reading,
    String? meaning,
    String? note,
    String? itemKind,
    String? exampleSentence,
    bool enrollSrs = false,
  }) => throw UnimplementedError();

  @override
  Stream<Set<String>> watchSavedVocabularyKeys() =>
      Stream<Set<String>>.value(const <String>{});

  @override
  Future<bool> isVocabularySaved(String vocabularyRouteKey) async => false;

  @override
  Future<List<NotebookCollection>> loadCollections() async {
    legacyLoadCollectionsCalled = true;
    return const <NotebookCollection>[];
  }

  @override
  Future<List<NotebookEntry>> loadEntries(NotebookCollection collection) async =>
      const <NotebookEntry>[];

  @override
  Future<NotebookCollection> createCollection({
    required String name,
    String? description,
  }) => throw UnimplementedError();

  @override
  Future<NotebookEntry> addManualEntry({
    required NotebookCollection collection,
    required String word,
    String? reading,
    required String meaning,
    String? note,
  }) => throw UnimplementedError();

  @override
  Future<NotebookBookmark> bookmarkVocabulary({
    required NotebookVocabularyDraft vocabulary,
    required NotebookCollection collection,
  }) => throw UnimplementedError();

  @override
  Future<void> removeEntry(NotebookEntry entry) => throw UnimplementedError();
}

class _SpySidebarCountersRepo implements SidebarCountersRepository {
  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async =>
      const SidebarCountersSnapshot();
}

class _StubAnalyticsRepo implements AnalyticsRepository {
  @override
  Future<LearnerAnalytics> loadLearnerAnalytics() async =>
      const LearnerAnalytics(
        streakDays: 0,
        completedLessons: 0,
        totalLessons: 0,
        skills: <SkillBreakdown>[],
      );
}

class _StubNotificationRepo implements NotificationRepository {
  @override
  Future<List<AppNotification>> loadNotifications({
    bool unreadOnly = false,
  }) async => const <AppNotification>[];

  @override
  Future<int> loadUnreadCount() async => 0;

  @override
  Future<void> markAllRead() async {}

  @override
  Future<void> markRead(int notificationId) async {}
}
