import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/notebook/data/notebook_api_paths.dart';
import 'package:rikipath_mobile/features/notebook/data/notebook_dtos.dart';
import 'package:rikipath_mobile/features/notebook/data/notebook_mapper.dart';
import 'package:rikipath_mobile/features/notebook/data/notebook_v3_api_paths.dart';
import 'package:rikipath_mobile/features/notebook/data/notebook_v3_mapper.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_repository.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';

class ApiNotebookRepository
    implements
        NotebookRemoteDataSource,
        LessonNotebookRemoteDataSource,
        NotebookV3Repository {
  const ApiNotebookRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<NotebookCollection>> loadCollections() async {
    final response = await _apiClient.get<Object?>(
      NotebookApiPaths.collections,
    );
    try {
      return readNotebookCollections(
        response.data,
      ).map(NotebookMapper.collectionFromRemote).toList(growable: false);
    } on FormatException {
      throw const UnknownError(
        message: 'The notebook list response did not match the contract.',
      );
    }
  }

  @override
  Future<List<NotebookEntry>> loadEntries(NotebookCollection collection) async {
    final collectionId = _remoteCollectionId(collection);
    final response = await _apiClient.get<Object?>(
      NotebookApiPaths.entries(collectionId),
    );
    try {
      return readNotebookEntries(
        response.data,
      ).map(NotebookMapper.entryFromRemote).toList(growable: false);
    } on FormatException {
      throw const UnknownError(
        message: 'The notebook entries response did not match the contract.',
      );
    }
  }

  @override
  Future<NotebookCollection> createCollection({
    required String name,
    String? description,
  }) async {
    final request = CreateNotebookCollectionRequestDto(
      name: name.trim(),
      description: _optionalText(description),
    );
    final response = await _apiClient.post<Object?>(
      NotebookApiPaths.collections,
      data: request.toJson(),
    );
    try {
      return NotebookMapper.collectionFromRemote(
        readNotebookCollection(response.data),
      );
    } on FormatException {
      throw const UnknownError(
        message: 'The created notebook list did not match the contract.',
      );
    }
  }

  @override
  Future<NotebookEntry> addManualEntry({
    required NotebookCollection collection,
    required String word,
    String? reading,
    required String meaning,
    String? note,
  }) async {
    final request = AddManualNotebookEntryRequestDto(
      learnerNoteId: _remoteCollectionId(collection),
      word: word.trim(),
      reading: _optionalText(reading),
      meaning: meaning.trim(),
      note: _optionalText(note),
    );
    final response = await _apiClient.post<Object?>(
      NotebookApiPaths.manualEntry,
      data: request.toJson(),
    );
    try {
      return NotebookMapper.entryFromRemote(readNotebookEntry(response.data));
    } on FormatException {
      throw const UnknownError(
        message: 'The manual notebook entry did not match the contract.',
      );
    }
  }

  @override
  Future<NotebookBookmark> bookmarkVocabulary({
    required int vocabularyEntryId,
    required NotebookCollection collection,
  }) async {
    final request = BookmarkVocabularyRequestDto(
      learnerNoteId: _remoteCollectionId(collection),
      vocabularyId: vocabularyEntryId,
    );
    final response = await _apiClient.post<Object?>(
      NotebookApiPaths.bookmarkVocabulary,
      data: request.toJson(),
    );
    try {
      final entry = readNotebookEntry(response.data);
      return NotebookBookmark(
        noteEntryId: entry.noteEntryId,
        collectionRouteKey: collection.routeKey,
        collectionName: collection.name,
      );
    } on FormatException {
      throw const UnknownError(
        message: 'The vocabulary bookmark response did not match the contract.',
      );
    }
  }

  @override
  Future<NotebookBookmark> bookmarkKanji({
    required int kanjiId,
    required NotebookCollection collection,
  }) async {
    final request = BookmarkKanjiRequestDto(
      learnerNoteId: _remoteCollectionId(collection),
      kanjiId: kanjiId,
    );
    final response = await _apiClient.post<Object?>(
      NotebookApiPaths.bookmarkKanji,
      data: request.toJson(),
    );
    try {
      final entry = readNotebookEntry(response.data);
      return NotebookBookmark(
        noteEntryId: entry.noteEntryId,
        collectionRouteKey: collection.routeKey,
        collectionName: collection.name,
      );
    } on FormatException {
      throw const UnknownError(
        message: 'The Kanji bookmark response did not match the contract.',
      );
    }
  }

  @override
  Future<void> bookmarkGrammar(int grammarPatternId) async {
    if (grammarPatternId <= 0) {
      throw ArgumentError.value(grammarPatternId, 'grammarPatternId');
    }
    await _apiClient.post<Object?>(
      NotebookApiPaths.bookmarkGrammar(grammarPatternId),
    );
  }

  @override
  Future<void> removeEntry(NotebookEntry entry) async {
    if (entry.origin != NotebookItemOrigin.live) {
      throw ArgumentError.value(
        entry.origin,
        'entry.origin',
        'A LIVE notebook entry is required.',
      );
    }
    final noteEntryId = entry.key.liveNoteEntryId;
    if (noteEntryId == null ||
        noteEntryId <= 0 ||
        entry.remoteNoteEntryId != noteEntryId) {
      throw ArgumentError.value(
        entry.remoteNoteEntryId,
        'entry',
        'The typed LIVE key and remote note-entry ID must match.',
      );
    }
    await _apiClient.delete<Object?>(NotebookApiPaths.removeEntry(noteEntryId));
  }

  int _remoteCollectionId(NotebookCollection collection) {
    if (collection.source != NotebookDataSource.remote) {
      throw ArgumentError.value(
        collection.source,
        'collection.source',
        'A LIVE notebook collection is required.',
      );
    }
    final id = collection.remoteId;
    if (id == null || id <= 0) {
      throw ArgumentError.value(
        id,
        'collection.remoteId',
        'A positive remote notebook list ID is required.',
      );
    }
    return id;
  }

  String? _optionalText(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  @override
  Future<NotebookTree> loadTree() async {
    final response = await _apiClient.get<Object?>(NotebookV3ApiPaths.tree);
    try {
      return NotebookV3Mapper.readTreeEnvelope(response.data);
    } on FormatException {
      throw const UnknownError(
        message: 'The notebook tree response did not match the contract.',
      );
    }
  }

  @override
  Future<NotebookFolderTree> createFolder(String name) async {
    final response = await _apiClient.post<Object?>(
      NotebookV3ApiPaths.folders,
      data: <String, Object?>{'name': name.trim()},
    );
    return NotebookV3Mapper.readFolderEnvelope(response.data);
  }

  @override
  Future<NotebookFolderTree> renameFolder(
    int folderId,
    String name, {
    int? expectedRevision,
  }) async {
    final response = await _apiClient.put<Object?>(
      NotebookV3ApiPaths.folder(folderId),
      data: <String, Object?>{
        'name': name.trim(),
        'expectedRevision': ?expectedRevision,
      },
    );
    return NotebookV3Mapper.readFolderEnvelope(response.data);
  }

  @override
  Future<void> deleteFolder(int folderId, {bool cascade = true}) async {
    await _apiClient.delete<Object?>(
      NotebookV3ApiPaths.folder(folderId),
      queryParameters: <String, Object?>{'cascade': cascade},
    );
  }

  @override
  Future<NotebookFileTree> createFile({
    required int? folderId,
    required String name,
    String? description,
  }) async {
    final normalizedDescription = _optionalText(description);
    final response = await _apiClient.post<Object?>(
      NotebookV3ApiPaths.files,
      data: <String, Object?>{
        if (folderId != null && folderId > 0) 'folderId': folderId,
        'name': name.trim(),
        'description': ?normalizedDescription,
        'createInitialPage': true,
      },
    );
    return NotebookV3Mapper.readFileEnvelope(response.data);
  }

  @override
  Future<NotebookFileTree> updateFile(
    int fileId, {
    String? name,
    String? description,
    int? folderId,
    int? expectedRevision,
  }) async {
    final normalizedName = _optionalText(name);
    final response = await _apiClient.put<Object?>(
      NotebookV3ApiPaths.file(fileId),
      data: <String, Object?>{
        'name': ?normalizedName,
        if (description != null) 'description': description.trim(),
        if (folderId != null && folderId > 0) 'folderId': folderId,
        'expectedRevision': ?expectedRevision,
      },
    );
    return NotebookV3Mapper.readFileEnvelope(response.data);
  }

  @override
  Future<void> deleteFile(int fileId, {bool cascade = true}) async {
    await _apiClient.delete<Object?>(
      NotebookV3ApiPaths.file(fileId),
      queryParameters: <String, Object?>{'cascade': cascade},
    );
  }

  @override
  Future<NotebookPageDetail> loadPage(int pageId) async {
    final response = await _apiClient.get<Object?>(
      NotebookV3ApiPaths.page(pageId),
    );
    return NotebookV3Mapper.readPageDetailEnvelope(response.data);
  }

  @override
  Future<NotebookPageDetail> createPage({
    required int fileId,
    required String title,
    String? contentJson,
  }) async {
    final response = await _apiClient.post<Object?>(
      NotebookV3ApiPaths.pages,
      data: <String, Object?>{
        'fileId': fileId,
        'title': title.trim(),
        'contentJson': ?contentJson,
      },
    );
    return NotebookV3Mapper.readPageDetailEnvelope(response.data);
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
    final normalizedTitle = _optionalText(title);
    final response = await _apiClient.put<Object?>(
      NotebookV3ApiPaths.page(pageId),
      data: <String, Object?>{
        'title': ?normalizedTitle,
        'contentJson': ?contentJson,
        if (fileId != null && fileId > 0) 'fileId': fileId,
        'isFavorite': ?isFavorite,
        'expectedRevision': ?expectedRevision,
      },
    );
    return NotebookV3Mapper.readPageDetailEnvelope(response.data);
  }

  @override
  Future<NotebookPageSummary> togglePageFavorite(
    int pageId,
    bool isFavorite,
  ) async {
    final response = await _apiClient.patch<Object?>(
      NotebookV3ApiPaths.pageFavorite(pageId),
      data: <String, Object?>{'isFavorite': isFavorite},
    );
    return NotebookV3Mapper.readPageSummaryEnvelope(response.data);
  }

  @override
  Future<void> deletePage(int pageId) async {
    await _apiClient.delete<Object?>(NotebookV3ApiPaths.page(pageId));
  }

  @override
  Future<List<NotebookPageSummary>> loadFavoritePages() async {
    final response = await _apiClient.get<Object?>(
      NotebookV3ApiPaths.favoritePages,
    );
    return NotebookV3Mapper.readPageSummaryListEnvelope(response.data);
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
    final normalizedSearch = _optionalText(search);
    final normalizedKind = _optionalText(kind);
    final response = await _apiClient.get<Object?>(
      NotebookV3ApiPaths.savedItems,
      queryParameters: <String, Object?>{
        'search': ?normalizedSearch,
        'kind': ?normalizedKind,
        if (pageId != null && pageId > 0) 'pageId': pageId,
        if (fileId != null && fileId > 0) 'fileId': fileId,
        if (folderId != null && folderId > 0) 'folderId': folderId,
        'favoriteOnly': ?favoriteOnly,
        'sortBy': sortBy,
        'page': page,
        'pageSize': pageSize,
      },
    );
    return NotebookV3Mapper.readSavedItemsPageEnvelope(response.data);
  }

  @override
  Future<NotebookSearchResult> searchAll(
    String query, {
    int limit = 20,
  }) async {
    final response = await _apiClient.get<Object?>(
      NotebookV3ApiPaths.search,
      queryParameters: <String, Object?>{'q': query.trim(), 'limit': limit},
    );
    return NotebookV3Mapper.readSearchEnvelope(response.data);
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
    final response = await _apiClient.post<Object?>(
      NotebookV3ApiPaths.entries,
      data: <String, Object?>{
        'learnerNoteId': learnerNoteId,
        if (notebookPageId != null && notebookPageId > 0)
          'notebookPageId': notebookPageId,
        'word': word.trim(),
        if (_optionalText(reading) != null) 'reading': _optionalText(reading),
        'meaning': meaning.trim(),
        if (_optionalText(note) != null) 'note': _optionalText(note),
        'itemKind': itemKind,
        if (_optionalText(highlightColor) != null)
          'highlightColor': _optionalText(highlightColor),
        if (_optionalText(exampleSentence) != null)
          'exampleSentence': _optionalText(exampleSentence),
        'enrollSrs': enrollSrs,
      },
    );
    return NotebookV3Mapper.readSavedItemEnvelope(response.data);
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
    final response = await _apiClient.put<Object?>(
      NotebookV3ApiPaths.entry(noteEntryId),
      data: <String, Object?>{
        if (notebookPageId != null && notebookPageId > 0)
          'notebookPageId': notebookPageId,
        if (learnerNoteId != null && learnerNoteId > 0)
          'learnerNoteId': learnerNoteId,
        if (word != null) 'word': word.trim(),
        if (reading != null) 'reading': reading.trim(),
        if (meaning != null) 'meaning': meaning.trim(),
        if (note != null) 'note': note.trim(),
        if (_optionalText(itemKind) != null)
          'itemKind': _optionalText(itemKind),
        if (highlightColor != null) 'highlightColor': highlightColor.trim(),
        if (exampleSentence != null) 'exampleSentence': exampleSentence.trim(),
        'isFavorite': ?isFavorite,
        'expectedRevision': ?expectedRevision,
      },
    );
    return NotebookV3Mapper.readSavedItemEnvelope(response.data);
  }

  @override
  Future<void> deleteEntry(int noteEntryId) async {
    await _apiClient.delete<Object?>(NotebookV3ApiPaths.entry(noteEntryId));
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
    final response = await _apiClient.post<Object?>(
      NotebookV3ApiPaths.quickSave,
      data: <String, Object?>{
        if (notebookPageId != null && notebookPageId > 0)
          'notebookPageId': notebookPageId,
        'text': text.trim(),
        if (_optionalText(reading) != null) 'reading': _optionalText(reading),
        if (_optionalText(meaning) != null) 'meaning': _optionalText(meaning),
        if (_optionalText(note) != null) 'note': _optionalText(note),
        if (_optionalText(itemKind) != null)
          'itemKind': _optionalText(itemKind),
        if (_optionalText(exampleSentence) != null)
          'exampleSentence': _optionalText(exampleSentence),
        'enrollSrs': enrollSrs,
      },
    );
    return NotebookV3Mapper.readSavedItemEnvelope(response.data);
  }

  @override
  Future<NotebookSavedItem> enrollEntryToSrs(int noteEntryId) async {
    final response = await _apiClient.post<Object?>(
      NotebookV3ApiPaths.entryEnrollSrs(noteEntryId),
    );
    return NotebookV3Mapper.readSavedItemEnvelope(response.data);
  }
}
