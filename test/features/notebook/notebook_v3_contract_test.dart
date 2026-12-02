import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_controller.dart';
import 'package:rikipath_mobile/features/notebook/data/api_notebook_repository.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_repository.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';
import 'package:rikipath_mobile/features/notebook/presentation/widgets/notebook_v3_workspace_view.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

import '../../support/test_auth_session.dart';

void main() {
  group('ApiNotebookRepository V3 contract', () {
    test('loads tree, toggles favorite, quick-saves, searches, and enrolls SRS', () async {
      final client = _RecordingNotebookV3ApiClient();
      final repo = ApiNotebookRepository(client);

      final tree = await repo.loadTree();
      expect(tree.stats.totalFolders, 1);
      expect(tree.folders.single.files.single.pages.single.title, 'Ngữ pháp N3');

      final fav = await repo.togglePageFavorite(11, true);
      expect(fav.isFavorite, isTrue);

      final favList = await repo.loadFavoritePages();
      expect(favList.single.id, 11);

      final savedPage = await repo.loadSavedItems(kind: 'vocabulary');
      expect(savedPage.items.single.term, '経験');

      final searchResult = await repo.searchAll('経験');
      expect(searchResult.savedItems.single.noteEntryId, 501);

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
        contentJson: NotebookContentDocument.encodeParagraphs('Dòng 1\n- [ ] Ôn tập'),
      );
      expect(client.calls, containsAll(<String>[
        'GET /api/Notebook/tree',
        'PATCH /api/Notebook/pages/11/favorite',
        'GET /api/Notebook/pages/favorites',
        'GET /api/Notebook/saved-items',
        'GET /api/Notebook/search',
        'POST /api/Notebook/quick-save',
        'POST /api/Notebook/entries/501/srs',
        'PUT /api/Notebook/pages/11',
      ]));
    });
  });

  testWidgets('NotebookV3WorkspaceView renders tree, page editor, saved tab & SRS enroll', (
    tester,
  ) async {
    final repo = _FakeNotebookV3Repo();
    final countersRepo = _SpySidebarCountersRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionControllerProvider.overrideWith(
            (_) => createTestAuthSession(),
          ),
          notebookRepositoryProvider.overrideWithValue(repo),
          sidebarCountersRepositoryProvider.overrideWithValue(countersRepo),
        ],
        child: const MaterialApp(
          locale: Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: NotebookV3WorkspaceView(collectionsBody: SizedBox.shrink()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('notebook_v3_tree_view')),
      findsOneWidget,
    );
    expect(find.text('Ngữ pháp N3'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('notebook_v3_page_11')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('notebook_v3_page_title_field')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('notebook_v3_page_save_button')),
    );
    await tester.pumpAndSettle();
    expect(repo.updatePageCalled, isTrue);

    await tester.tap(find.byKey(const ValueKey<String>('notebook_v3_tab_saved')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('notebook_v3_item_srs_501')));
    await tester.pumpAndSettle();
    expect(repo.enrolledIds, contains(501));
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
        'result': _pageDetailJson(),
      } as T,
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
  'contentJson': '{"type":"doc","version":1,"blocks":[{"type":"paragraph","text":"Nội dung trang"}]}',
  'contentPlainText': 'Nội dung trang',
  'savedItems': <Object?>[_savedItemJson()],
};

Map<String, Object?> _savedItemJson() => <String, Object?>{
  'noteEntryId': 501,
  'learnerNoteId': 5,
  'fileName': 'Sổ bài 1',
  'notebookPageId': 11,
  'notebookPageTitle': 'Ngữ pháp N3',
  'contentType': 'vocabulary',
  'itemKind': 'vocabulary',
  'term': '経験',
  'reading': 'けいけん',
  'meaning': 'Kinh nghiệm',
  'tags': <Object?>['N3'],
};

class _FakeNotebookV3Repo implements NotebookRepository, NotebookV3Repository {
  bool updatePageCalled = false;
  final List<int> enrolledIds = <int>[];

  @override
  Future<NotebookTree> loadTree() async => NotebookTree(
    folders: const <NotebookFolderTree>[
      NotebookFolderTree(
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
    ],
    stats: const NotebookV3Stats(
      totalFolders: 1,
      totalFiles: 1,
      totalPages: 1,
      totalSavedItems: 1,
    ),
  );

  @override
  Future<NotebookPageDetail> loadPage(int pageId) async =>
      const NotebookPageDetail(
        id: 11,
        fileId: 5,
        fileName: 'Sổ bài 1',
        folderId: 1,
        folderName: 'JLPT N3',
        title: 'Ngữ pháp N3',
        contentJson: '{"type":"doc","version":1,"blocks":[]}',
        contentPlainText: 'Nội dung mẫu',
        revision: 1,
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
    items: <NotebookSavedItem>[
      NotebookSavedItem(
        noteEntryId: 501,
        learnerNoteId: 5,
        contentType: 'vocabulary',
        itemKind: 'vocabulary',
        term: '経験',
        reading: 'けいけん',
        meaning: 'Kinh nghiệm',
      ),
    ],
  );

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
  Future<NotebookFolderTree> createFolder(String name) =>
      throw UnimplementedError();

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
  Future<List<NotebookCollection>> loadCollections() async =>
      const <NotebookCollection>[];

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
