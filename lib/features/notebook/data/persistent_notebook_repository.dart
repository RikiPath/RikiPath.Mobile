import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/features/notebook/data/notebook_local_store.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_repository.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';

typedef NotebookOwnerIdLoader = Future<int?> Function();

class PersistentNotebookRepository
    implements
        NotebookRepository,
        LessonNotebookRepository,
        NotebookV3Repository {
  const PersistentNotebookRepository(
    this._remote,
    this._local,
    this._loadOwnerUserId,
  );

  final NotebookRemoteDataSource _remote;
  final NotebookLocalStore _local;
  final NotebookOwnerIdLoader _loadOwnerUserId;

  bool get supportsNotebookV3 => _remote is NotebookV3Repository;

  NotebookV3Repository get _remoteV3 {
    final remote = _remote;
    if (remote is! NotebookV3Repository) {
      throw UnsupportedError('Remote data source does not support Notebook V3.');
    }
    return remote as NotebookV3Repository;
  }

  @override
  Stream<Set<String>> watchSavedVocabularyKeys() async* {
    final ownerUserId = await _ownerUserId();
    yield* _local.watchSavedVocabularyKeys(ownerUserId);
  }

  @override
  Future<bool> isVocabularySaved(String vocabularyRouteKey) async {
    final ownerUserId = await _ownerUserId();
    return await _local.findByVocabularyRouteKey(
          ownerUserId,
          vocabularyRouteKey,
        ) !=
        null;
  }

  @override
  Future<List<NotebookCollection>> loadCollections() async {
    final ownerUserId = await _ownerUserId();
    try {
      final remoteCollections = await _remote.loadCollections();
      await _local.cacheCollections(ownerUserId, remoteCollections);
      return await _local.loadCollections(ownerUserId);
    } catch (_) {
      final cached = await _local.loadCollections(ownerUserId);
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  @override
  Future<List<NotebookEntry>> loadEntries(NotebookCollection collection) async {
    final ownerUserId = await _ownerUserId();
    if (collection.remoteId == null) {
      return _local.loadEntries(ownerUserId, collection.routeKey);
    }

    try {
      final remoteEntries = await _remote.loadEntries(collection);
      await _local.replaceEntries(ownerUserId, collection, remoteEntries);
    } catch (_) {
      if (!await _local.hasEntriesSnapshot(ownerUserId, collection.routeKey)) {
        rethrow;
      }
      // A previously loaded collection remains readable/searchable offline.
    }
    return _local.loadEntries(ownerUserId, collection.routeKey);
  }

  @override
  Future<NotebookCollection> createCollection({
    required String name,
    String? description,
  }) async {
    final ownerUserId = await _ownerUserId();
    final created = await _remote.createCollection(
      name: name,
      description: description,
    );
    await _local.saveCollection(ownerUserId, created);
    return created;
  }

  @override
  Future<NotebookEntry> addManualEntry({
    required NotebookCollection collection,
    required String word,
    String? reading,
    required String meaning,
    String? note,
  }) async {
    if (collection.source != NotebookDataSource.remote ||
        collection.remoteId == null ||
        collection.remoteId! <= 0) {
      throw ArgumentError.value(
        collection.routeKey,
        'collection',
        'Manual entries require a verified LIVE notebook collection.',
      );
    }
    final ownerUserId = await _ownerUserId();
    final entry = await _remote.addManualEntry(
      collection: collection,
      word: word,
      reading: reading,
      meaning: meaning,
      note: note,
    );
    await _local.saveEntry(ownerUserId, collection, entry);
    return entry;
  }

  @override
  Future<NotebookBookmark> bookmarkVocabulary({
    required NotebookVocabularyDraft vocabulary,
    required NotebookCollection collection,
  }) async {
    final vocabularyId = vocabulary.remoteId;
    if (collection.source != NotebookDataSource.remote ||
        collection.remoteId == null ||
        collection.remoteId! <= 0 ||
        vocabularyId == null ||
        vocabularyId <= 0) {
      throw ArgumentError(
        'A LIVE collection and positive backend vocabulary ID are required.',
      );
    }
    final ownerUserId = await _ownerUserId();
    final existing = await _local.findByVocabularyRouteKey(
      ownerUserId,
      vocabulary.routeKey,
    );
    if (existing != null) {
      return NotebookBookmark(
        noteEntryId: existing.remoteNoteEntryId,
        collectionRouteKey: collection.routeKey,
        collectionName: collection.name,
      );
    }

    final bookmark = await _remote.bookmarkVocabulary(
      vocabularyEntryId: vocabularyId,
      collection: collection,
    );

    final noteEntryId = bookmark.noteEntryId;
    if (noteEntryId == null || noteEntryId <= 0) {
      throw StateError('LIVE bookmark response omitted a note-entry ID.');
    }
    final entry = NotebookEntry(
      key: NotebookEntryKey.live(
        contentType: NotebookContentType.vocabulary,
        noteEntryId: noteEntryId,
      ),
      remoteNoteEntryId: noteEntryId,
      contentType: NotebookContentType.vocabulary,
      term: vocabulary.term,
      reading: _optionalText(vocabulary.reading),
      meaning: vocabulary.meaning,
      addedAt: DateTime.now().toUtc(),
      vocabularyRouteKey: vocabulary.routeKey,
      sourceVocabularyId: vocabularyId,
    );
    await _local.saveEntry(ownerUserId, collection, entry);
    return bookmark;
  }

  @override
  Future<NotebookBookmark> bookmarkKanji({
    required NotebookKanjiDraft kanji,
    required NotebookCollection collection,
  }) async {
    if (collection.source != NotebookDataSource.remote ||
        collection.remoteId == null ||
        collection.remoteId! <= 0 ||
        kanji.remoteId <= 0) {
      throw ArgumentError(
        'A LIVE collection and positive backend Kanji ID are required.',
      );
    }
    final remote = _remote;
    if (remote is! LessonNotebookRemoteDataSource) {
      throw StateError('The Notebook data source cannot bookmark Kanji.');
    }
    final ownerUserId = await _ownerUserId();
    final existing = await _local.findByKanjiId(ownerUserId, kanji.remoteId);
    if (existing != null) {
      return NotebookBookmark(
        noteEntryId: existing.remoteNoteEntryId,
        collectionRouteKey: collection.routeKey,
        collectionName: collection.name,
      );
    }

    final bookmark = await (remote as LessonNotebookRemoteDataSource)
        .bookmarkKanji(kanjiId: kanji.remoteId, collection: collection);
    final noteEntryId = bookmark.noteEntryId;
    if (noteEntryId == null || noteEntryId <= 0) {
      throw StateError('LIVE Kanji bookmark response omitted a note-entry ID.');
    }
    await _local.saveEntry(
      ownerUserId,
      collection,
      NotebookEntry(
        key: NotebookEntryKey.live(
          contentType: NotebookContentType.kanji,
          noteEntryId: noteEntryId,
        ),
        remoteNoteEntryId: noteEntryId,
        contentType: NotebookContentType.kanji,
        term: kanji.character,
        reading: _optionalText(kanji.reading),
        meaning: kanji.meaning,
        addedAt: DateTime.now().toUtc(),
        sourceKanjiId: kanji.remoteId,
      ),
    );
    return bookmark;
  }

  @override
  Future<void> bookmarkGrammar(int grammarPatternId) async {
    final remote = _remote;
    if (remote is! LessonNotebookRemoteDataSource) {
      throw StateError('The Notebook data source cannot bookmark Grammar.');
    }
    await _ownerUserId();
    await (remote as LessonNotebookRemoteDataSource).bookmarkGrammar(
      grammarPatternId,
    );
  }

  @override
  Future<void> removeEntry(NotebookEntry entry) async {
    if (entry.origin != NotebookItemOrigin.live ||
        entry.key.liveNoteEntryId == null ||
        entry.remoteNoteEntryId != entry.key.liveNoteEntryId) {
      throw ArgumentError.value(
        entry.routeKey,
        'entry',
        'A verified LIVE notebook entry is required.',
      );
    }
    final ownerUserId = await _ownerUserId();
    await _remote.removeEntry(entry);
    await _local.removeEntry(ownerUserId, entry);
  }

  Future<int> _ownerUserId() async {
    final userId = await _loadOwnerUserId();
    if (userId == null || userId <= 0) {
      throw const UnauthorizedError();
    }
    return userId;
  }

  String? _optionalText(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  @override
  Future<NotebookTree> loadTree() async {
    await _ownerUserId();
    return _remoteV3.loadTree();
  }

  @override
  Future<NotebookFolderTree> createFolder(String name) async {
    await _ownerUserId();
    return _remoteV3.createFolder(name);
  }

  @override
  Future<NotebookFolderTree> renameFolder(
    int folderId,
    String name, {
    int? expectedRevision,
  }) async {
    await _ownerUserId();
    return _remoteV3.renameFolder(
      folderId,
      name,
      expectedRevision: expectedRevision,
    );
  }

  @override
  Future<void> deleteFolder(int folderId, {bool cascade = true}) async {
    await _ownerUserId();
    await _remoteV3.deleteFolder(folderId, cascade: cascade);
  }

  @override
  Future<NotebookFileTree> createFile({
    required int? folderId,
    required String name,
    String? description,
  }) async {
    await _ownerUserId();
    return _remoteV3.createFile(
      folderId: folderId,
      name: name,
      description: description,
    );
  }

  @override
  Future<NotebookFileTree> updateFile(
    int fileId, {
    String? name,
    String? description,
    int? folderId,
    int? expectedRevision,
  }) async {
    await _ownerUserId();
    return _remoteV3.updateFile(
      fileId,
      name: name,
      description: description,
      folderId: folderId,
      expectedRevision: expectedRevision,
    );
  }

  @override
  Future<void> deleteFile(int fileId, {bool cascade = true}) async {
    await _ownerUserId();
    await _remoteV3.deleteFile(fileId, cascade: cascade);
  }

  @override
  Future<NotebookPageDetail> loadPage(int pageId) async {
    await _ownerUserId();
    return _remoteV3.loadPage(pageId);
  }

  @override
  Future<NotebookPageDetail> createPage({
    required int fileId,
    required String title,
    String? contentJson,
  }) async {
    await _ownerUserId();
    return _remoteV3.createPage(
      fileId: fileId,
      title: title,
      contentJson: contentJson,
    );
  }

  @override
  Future<NotebookPageDetail> updatePage(
    int pageId, {
    String? title,
    String? contentJson,
    int? fileId,
    bool? isFavorite,
    int? expectedRevision,
  }) async {
    await _ownerUserId();
    return _remoteV3.updatePage(
      pageId,
      title: title,
      contentJson: contentJson,
      fileId: fileId,
      isFavorite: isFavorite,
      expectedRevision: expectedRevision,
    );
  }

  @override
  Future<NotebookPageSummary> togglePageFavorite(
    int pageId,
    bool isFavorite,
  ) async {
    await _ownerUserId();
    return _remoteV3.togglePageFavorite(pageId, isFavorite);
  }

  @override
  Future<void> deletePage(int pageId) async {
    await _ownerUserId();
    await _remoteV3.deletePage(pageId);
  }

  @override
  Future<List<NotebookPageSummary>> loadFavoritePages() async {
    await _ownerUserId();
    return _remoteV3.loadFavoritePages();
  }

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
  }) async {
    await _ownerUserId();
    return _remoteV3.loadSavedItems(
      search: search,
      kind: kind,
      pageId: pageId,
      fileId: fileId,
      folderId: folderId,
      favoriteOnly: favoriteOnly,
      sortBy: sortBy,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<NotebookSearchResult> searchAll(
    String query, {
    int limit = 20,
  }) async {
    await _ownerUserId();
    return _remoteV3.searchAll(query, limit: limit);
  }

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
  }) async {
    await _ownerUserId();
    return _remoteV3.addSavedItem(
      learnerNoteId: learnerNoteId,
      notebookPageId: notebookPageId,
      word: word,
      reading: reading,
      meaning: meaning,
      note: note,
      itemKind: itemKind,
      highlightColor: highlightColor,
      exampleSentence: exampleSentence,
      enrollSrs: enrollSrs,
    );
  }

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
    await _ownerUserId();
    return _remoteV3.updateEntry(
      noteEntryId,
      notebookPageId: notebookPageId,
      learnerNoteId: learnerNoteId,
      word: word,
      reading: reading,
      meaning: meaning,
      note: note,
      itemKind: itemKind,
      highlightColor: highlightColor,
      exampleSentence: exampleSentence,
      isFavorite: isFavorite,
      expectedRevision: expectedRevision,
    );
  }

  @override
  Future<void> deleteEntry(int noteEntryId) async {
    await _ownerUserId();
    await _remoteV3.deleteEntry(noteEntryId);
  }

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
  }) async {
    await _ownerUserId();
    return _remoteV3.quickSave(
      notebookPageId: notebookPageId,
      text: text,
      reading: reading,
      meaning: meaning,
      note: note,
      itemKind: itemKind,
      exampleSentence: exampleSentence,
      enrollSrs: enrollSrs,
    );
  }

  @override
  Future<NotebookSavedItem> enrollEntryToSrs(int noteEntryId) async {
    await _ownerUserId();
    return _remoteV3.enrollEntryToSrs(noteEntryId);
  }
}
