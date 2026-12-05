import 'package:rikipath_mobile/core/network/json_read_helpers.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';

abstract final class NotebookV3Mapper {
  static NotebookTree readTreeEnvelope(Object? body) {
    final map = readEnvelopeObject(body);
    return treeFromJson(map);
  }

  static NotebookTree treeFromJson(Map<String, Object?> json) {
    final rawFolders = _objectList(json['folders']);
    final statsMap = _nullableObjectMap(json['stats']);
    return NotebookTree(
      folders: rawFolders.map(folderFromJson).toList(growable: false),
      stats: statsMap == null
          ? const NotebookV3Stats()
          : NotebookV3Stats(
              totalFolders: readIntOrZero(statsMap, 'totalFolders'),
              totalFiles: readIntOrZero(statsMap, 'totalFiles'),
              totalPages: readIntOrZero(statsMap, 'totalPages'),
              totalSavedItems: readIntOrZero(statsMap, 'totalSavedItems'),
              favoritePagesCount: readIntOrZero(statsMap, 'favoritePagesCount'),
            ),
    );
  }

  static NotebookFolderTree readFolderEnvelope(Object? body) {
    return folderFromJson(readEnvelopeObject(body));
  }

  static NotebookFolderTree folderFromJson(Map<String, Object?> json) {
    final rawFiles = _objectList(json['files']);
    return NotebookFolderTree(
      id: readIntOrZero(json, 'id'),
      name: readStringOrEmpty(json, 'name'),
      isDefault: readBoolOrFalse(json, 'isDefault'),
      sortOrder: readIntOrZero(json, 'sortOrder'),
      revision: readIntOrZero(json, 'revision'),
      fileCount: readIntOrZero(json, 'fileCount'),
      pageCount: readIntOrZero(json, 'pageCount'),
      savedItemCount: readIntOrZero(json, 'savedItemCount'),
      files: rawFiles.map(fileFromJson).toList(growable: false),
    );
  }

  static NotebookFileTree readFileEnvelope(Object? body) {
    return fileFromJson(readEnvelopeObject(body));
  }

  static NotebookFileTree fileFromJson(Map<String, Object?> json) {
    final rawPages = _objectList(json['pages']);
    return NotebookFileTree(
      id: readRequiredPositiveInt(json, 'id'),
      folderId: readOptionalInt(json, 'folderId'),
      folderName: readStringOrEmpty(json, 'folderName'),
      name: readStringOrEmpty(json, 'name'),
      description: readOptionalString(json, 'description'),
      isDefault: readBoolOrFalse(json, 'isDefault'),
      sortOrder: readIntOrZero(json, 'sortOrder'),
      revision: readIntOrZero(json, 'revision'),
      pageCount: readIntOrZero(json, 'pageCount'),
      savedItemCount: readIntOrZero(json, 'savedItemCount'),
      modifiedDate: readOptionalTimestamp(json, 'modifiedDate')?.value,
      pages: rawPages.map(pageSummaryFromJson).toList(growable: false),
    );
  }

  static NotebookPageSummary readPageSummaryEnvelope(Object? body) {
    return pageSummaryFromJson(readEnvelopeObject(body));
  }

  static List<NotebookPageSummary> readPageSummaryListEnvelope(Object? body) {
    return readEnvelopeList(
      body,
    ).map(pageSummaryFromJson).toList(growable: false);
  }

  static NotebookPageSummary pageSummaryFromJson(Map<String, Object?> json) {
    return NotebookPageSummary(
      id: readRequiredPositiveInt(json, 'id'),
      fileId: readIntOrZero(json, 'fileId'),
      fileName: readStringOrEmpty(json, 'fileName'),
      folderId: readOptionalInt(json, 'folderId'),
      folderName: readStringOrEmpty(json, 'folderName'),
      title: readStringOrEmpty(json, 'title'),
      excerpt: readStringOrEmpty(json, 'excerpt'),
      checklistTotalCount: readIntOrZero(json, 'checklistTotalCount'),
      checklistCompletedCount: readIntOrZero(json, 'checklistCompletedCount'),
      isFavorite: readBoolOrFalse(json, 'isFavorite'),
      isDefault: readBoolOrFalse(json, 'isDefault'),
      savedItemCount: readIntOrZero(json, 'savedItemCount'),
      sortOrder: readIntOrZero(json, 'sortOrder'),
      revision: readIntOrZero(json, 'revision'),
      createdDate: readOptionalTimestamp(json, 'createdDate')?.value,
      modifiedDate: readOptionalTimestamp(json, 'modifiedDate')?.value,
    );
  }

  static NotebookPageDetail readPageDetailEnvelope(Object? body) {
    return pageDetailFromJson(readEnvelopeObject(body));
  }

  static NotebookPageDetail pageDetailFromJson(Map<String, Object?> json) {
    final rawItems = _objectList(json['savedItems']);
    return NotebookPageDetail(
      id: readRequiredPositiveInt(json, 'id'),
      fileId: readIntOrZero(json, 'fileId'),
      fileName: readStringOrEmpty(json, 'fileName'),
      folderId: readOptionalInt(json, 'folderId'),
      folderName: readStringOrEmpty(json, 'folderName'),
      title: readStringOrEmpty(json, 'title'),
      contentJson: readStringOrEmpty(json, 'contentJson'),
      contentPlainText: readStringOrEmpty(json, 'contentPlainText'),
      checklistTotalCount: readIntOrZero(json, 'checklistTotalCount'),
      checklistCompletedCount: readIntOrZero(json, 'checklistCompletedCount'),
      isFavorite: readBoolOrFalse(json, 'isFavorite'),
      isDefault: readBoolOrFalse(json, 'isDefault'),
      sourceType: readOptionalString(json, 'sourceType'),
      sourceId: readOptionalInt(json, 'sourceId'),
      sourceTitle: readOptionalString(json, 'sourceTitle'),
      revision: readIntOrZero(json, 'revision'),
      createdDate: readOptionalTimestamp(json, 'createdDate')?.value,
      modifiedDate: readOptionalTimestamp(json, 'modifiedDate')?.value,
      savedItems: rawItems.map(savedItemFromJson).toList(growable: false),
    );
  }

  static NotebookSavedItem readSavedItemEnvelope(Object? body) {
    return savedItemFromJson(readEnvelopeObject(body));
  }

  static NotebookSavedItem savedItemFromJson(Map<String, Object?> json) {
    final tagsRaw = json['tags'];
    final tags = tagsRaw is List<Object?>
        ? tagsRaw.whereType<String>().toList(growable: false)
        : const <String>[];
    return NotebookSavedItem(
      noteEntryId: readRequiredPositiveInt(json, 'noteEntryId'),
      learnerNoteId: readIntOrZero(json, 'learnerNoteId'),
      fileName: readStringOrEmpty(json, 'fileName'),
      notebookPageId: readOptionalInt(json, 'notebookPageId'),
      notebookPageTitle: readOptionalString(json, 'notebookPageTitle'),
      folderId: readOptionalInt(json, 'folderId'),
      folderName: readOptionalString(json, 'folderName'),
      reviewCardId: readOptionalInt(json, 'reviewCardId'),
      vocabularyId: readOptionalInt(json, 'vocabularyId'),
      kanjiId: readOptionalInt(json, 'kanjiId'),
      grammarPatternId: readOptionalInt(json, 'grammarPatternId'),
      contentType: readStringOrEmpty(json, 'contentType'),
      itemKind: readOptionalString(json, 'itemKind') ?? 'manual',
      term: readStringOrEmpty(json, 'term'),
      reading: readOptionalString(json, 'reading'),
      meaning: readStringOrEmpty(json, 'meaning'),
      note: readOptionalString(json, 'note'),
      highlightColor: readOptionalString(json, 'highlightColor'),
      sourceType: readOptionalString(json, 'sourceType'),
      sourceId: readOptionalInt(json, 'sourceId'),
      sourcePath: readOptionalString(json, 'sourcePath'),
      sourceTitle: readOptionalString(json, 'sourceTitle'),
      contextSnippet: readOptionalString(json, 'contextSnippet'),
      exampleSentence: readOptionalString(json, 'exampleSentence'),
      exampleMeaning: readOptionalString(json, 'exampleMeaning'),
      tags: tags,
      isFavorite: readBoolOrFalse(json, 'isFavorite'),
      revision: readIntOrZero(json, 'revision') > 0
          ? readIntOrZero(json, 'revision')
          : 1,
      addedAt: readOptionalTimestamp(json, 'addedAt')?.value,
      modifiedDate: readOptionalTimestamp(json, 'modifiedDate')?.value,
    );
  }

  static NotebookSavedItemsPage readSavedItemsPageEnvelope(Object? body) {
    final map = readEnvelopeObject(body);
    return NotebookSavedItemsPage(
      items: _objectList(map['items'])
          .map(savedItemFromJson)
          .toList(growable: false),
      page: readIntOrZero(map, 'page'),
      pageSize: readIntOrZero(map, 'pageSize'),
      totalCount: readIntOrZero(map, 'totalCount'),
      totalPages: readIntOrZero(map, 'totalPages'),
    );
  }

  static NotebookSearchResult readSearchEnvelope(Object? body) {
    final map = readEnvelopeObject(body);
    return NotebookSearchResult(
      query: readStringOrEmpty(map, 'query'),
      folders: _objectList(map['folders'])
          .map(folderFromJson)
          .toList(growable: false),
      files: _objectList(map['files'])
          .map(fileFromJson)
          .toList(growable: false),
      pages: _objectList(map['pages'])
          .map(pageSummaryFromJson)
          .toList(growable: false),
      savedItems: _objectList(map['savedItems'])
          .map(savedItemFromJson)
          .toList(growable: false),
      totalSavedItems: readIntOrZero(map, 'totalSavedItems'),
    );
  }

  static Map<String, Object?>? _nullableObjectMap(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    return raw.map((key, value) => MapEntry(key.toString(), value));
  }

  static List<Map<String, Object?>> _objectList(Object? raw) {
    if (raw is! List<Object?>) return const <Map<String, Object?>>[];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map((m) => m.map((key, value) => MapEntry(key.toString(), value)))
        .toList(growable: false);
  }
}
