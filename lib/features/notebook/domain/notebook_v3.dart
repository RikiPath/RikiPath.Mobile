import 'dart:convert';

import 'package:flutter/foundation.dart';

@immutable
class NotebookV3Stats {
  const NotebookV3Stats({
    this.totalFolders = 0,
    this.totalFiles = 0,
    this.totalPages = 0,
    this.totalSavedItems = 0,
    this.favoritePagesCount = 0,
  });

  final int totalFolders;
  final int totalFiles;
  final int totalPages;
  final int totalSavedItems;
  final int favoritePagesCount;
}

@immutable
class NotebookPageSummary {
  const NotebookPageSummary({
    required this.id,
    required this.fileId,
    required this.fileName,
    required this.title,
    this.folderId,
    this.folderName = '',
    this.excerpt = '',
    this.checklistTotalCount = 0,
    this.checklistCompletedCount = 0,
    this.isFavorite = false,
    this.isDefault = false,
    this.savedItemCount = 0,
    this.sortOrder = 0,
    this.revision = 0,
    this.createdDate,
    this.modifiedDate,
  });

  final int id;
  final int fileId;
  final String fileName;
  final int? folderId;
  final String folderName;
  final String title;
  final String excerpt;
  final int checklistTotalCount;
  final int checklistCompletedCount;
  final bool isFavorite;
  final bool isDefault;
  final int savedItemCount;
  final int sortOrder;
  final int revision;
  final DateTime? createdDate;
  final DateTime? modifiedDate;

  NotebookPageSummary copyWith({
    String? title,
    bool? isFavorite,
    int? revision,
  }) {
    return NotebookPageSummary(
      id: id,
      fileId: fileId,
      fileName: fileName,
      folderId: folderId,
      folderName: folderName,
      title: title ?? this.title,
      excerpt: excerpt,
      checklistTotalCount: checklistTotalCount,
      checklistCompletedCount: checklistCompletedCount,
      isFavorite: isFavorite ?? this.isFavorite,
      isDefault: isDefault,
      savedItemCount: savedItemCount,
      sortOrder: sortOrder,
      revision: revision ?? this.revision,
      createdDate: createdDate,
      modifiedDate: modifiedDate,
    );
  }
}

@immutable
class NotebookSavedItem {
  const NotebookSavedItem({
    required this.noteEntryId,
    required this.learnerNoteId,
    required this.contentType,
    required this.itemKind,
    required this.term,
    required this.meaning,
    this.fileName = '',
    this.notebookPageId,
    this.notebookPageTitle,
    this.folderId,
    this.folderName,
    this.reviewCardId,
    this.vocabularyId,
    this.kanjiId,
    this.grammarPatternId,
    this.reading,
    this.note,
    this.highlightColor,
    this.sourceTitle,
    this.contextSnippet,
    this.exampleSentence,
    this.exampleMeaning,
    this.tags = const <String>[],
    this.isFavorite = false,
    this.addedAt,
  });

  final int noteEntryId;
  final int learnerNoteId;
  final String fileName;
  final int? notebookPageId;
  final String? notebookPageTitle;
  final int? folderId;
  final String? folderName;
  final int? reviewCardId;
  final int? vocabularyId;
  final int? kanjiId;
  final int? grammarPatternId;
  final String contentType;
  final String itemKind;
  final String term;
  final String? reading;
  final String meaning;
  final String? note;
  final String? highlightColor;
  final String? sourceTitle;
  final String? contextSnippet;
  final String? exampleSentence;
  final String? exampleMeaning;
  final List<String> tags;
  final bool isFavorite;
  final DateTime? addedAt;

  bool get isEnrolledInSrs => reviewCardId != null && reviewCardId! > 0;
}

@immutable
class NotebookPageDetail {
  const NotebookPageDetail({
    required this.id,
    required this.fileId,
    required this.fileName,
    required this.title,
    required this.contentJson,
    required this.contentPlainText,
    this.folderId,
    this.folderName = '',
    this.checklistTotalCount = 0,
    this.checklistCompletedCount = 0,
    this.isFavorite = false,
    this.isDefault = false,
    this.sourceType,
    this.sourceId,
    this.sourceTitle,
    this.revision = 0,
    this.createdDate,
    this.modifiedDate,
    this.savedItems = const <NotebookSavedItem>[],
  });

  final int id;
  final int fileId;
  final String fileName;
  final int? folderId;
  final String folderName;
  final String title;
  final String contentJson;
  final String contentPlainText;
  final int checklistTotalCount;
  final int checklistCompletedCount;
  final bool isFavorite;
  final bool isDefault;
  final String? sourceType;
  final int? sourceId;
  final String? sourceTitle;
  final int revision;
  final DateTime? createdDate;
  final DateTime? modifiedDate;
  final List<NotebookSavedItem> savedItems;
}

@immutable
class NotebookFileTree {
  const NotebookFileTree({
    required this.id,
    required this.name,
    this.folderId,
    this.folderName = '',
    this.description,
    this.isDefault = false,
    this.sortOrder = 0,
    this.revision = 0,
    this.pageCount = 0,
    this.savedItemCount = 0,
    this.pages = const <NotebookPageSummary>[],
  });

  final int id;
  final int? folderId;
  final String folderName;
  final String name;
  final String? description;
  final bool isDefault;
  final int sortOrder;
  final int revision;
  final int pageCount;
  final int savedItemCount;
  final List<NotebookPageSummary> pages;
}

@immutable
class NotebookFolderTree {
  const NotebookFolderTree({
    required this.id,
    required this.name,
    this.isDefault = false,
    this.sortOrder = 0,
    this.revision = 0,
    this.fileCount = 0,
    this.pageCount = 0,
    this.savedItemCount = 0,
    this.files = const <NotebookFileTree>[],
  });

  final int id;
  final String name;
  final bool isDefault;
  final int sortOrder;
  final int revision;
  final int fileCount;
  final int pageCount;
  final int savedItemCount;
  final List<NotebookFileTree> files;
}

@immutable
class NotebookTree {
  const NotebookTree({
    this.folders = const <NotebookFolderTree>[],
    this.stats = const NotebookV3Stats(),
  });

  final List<NotebookFolderTree> folders;
  final NotebookV3Stats stats;
}

@immutable
class NotebookSavedItemsPage {
  const NotebookSavedItemsPage({
    this.items = const <NotebookSavedItem>[],
    this.page = 1,
    this.pageSize = 24,
    this.totalCount = 0,
    this.totalPages = 0,
  });

  final List<NotebookSavedItem> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
}

@immutable
class NotebookSearchResult {
  const NotebookSearchResult({
    required this.query,
    this.folders = const <NotebookFolderTree>[],
    this.files = const <NotebookFileTree>[],
    this.pages = const <NotebookPageSummary>[],
    this.savedItems = const <NotebookSavedItem>[],
    this.totalSavedItems = 0,
  });

  final String query;
  final List<NotebookFolderTree> folders;
  final List<NotebookFileTree> files;
  final List<NotebookPageSummary> pages;
  final List<NotebookSavedItem> savedItems;
  final int totalSavedItems;
}

/// Converts plain paragraphs into the structured Notebook V3 `ContentJson` schema.
abstract final class NotebookContentDocument {
  static String encodeParagraphs(String text) {
    final lines = text
        .split('\n')
        .map((line) => line.trimRight())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
    final blocks = <Map<String, Object?>>[
      for (final line in lines)
        if (line.startsWith('- [ ] ') || line.startsWith('- [x] '))
          <String, Object?>{
            'type': 'checklist',
            'checked': line.startsWith('- [x] '),
            'text': line.substring(6).trim(),
          }
        else if (line.startsWith('# '))
          <String, Object?>{'type': 'heading', 'text': line.substring(2).trim()}
        else
          <String, Object?>{'type': 'paragraph', 'text': line},
    ];
    return jsonEncode(<String, Object?>{
      'type': 'doc',
      'version': 1,
      'blocks': blocks,
    });
  }

  static String extractPlainText(NotebookPageDetail detail) {
    if (detail.contentPlainText.trim().isNotEmpty) {
      return detail.contentPlainText;
    }
    try {
      final decoded = jsonDecode(detail.contentJson);
      if (decoded is Map<String, Object?>) {
        final blocks = decoded['blocks'];
        if (blocks is List<Object?>) {
          final lines = <String>[];
          for (final block in blocks) {
            if (block is Map<Object?, Object?>) {
              final text = block['text']?.toString().trim();
              if (text != null && text.isNotEmpty) {
                lines.add(text);
              }
            }
          }
          if (lines.isNotEmpty) return lines.join('\n');
        }
      }
    } catch (_) {}
    return '';
  }
}

/// Sibling Notebook V3 capability interface implemented by live repositories.
/// Legacy [NotebookRepository] fakes do not need to implement this interface.
abstract interface class NotebookV3Repository {
  Future<NotebookTree> loadTree();

  Future<NotebookFolderTree> createFolder(String name);

  Future<NotebookFolderTree> renameFolder(
    int folderId,
    String name, {
    int? expectedRevision,
  });

  Future<void> deleteFolder(int folderId, {bool cascade = true});

  Future<NotebookFileTree> createFile({
    required int? folderId,
    required String name,
    String? description,
  });

  Future<NotebookFileTree> updateFile(
    int fileId, {
    String? name,
    String? description,
    int? folderId,
    int? expectedRevision,
  });

  Future<void> deleteFile(int fileId, {bool cascade = true});

  Future<NotebookPageDetail> loadPage(int pageId);

  Future<NotebookPageDetail> createPage({
    required int fileId,
    required String title,
    String? contentJson,
  });

  Future<NotebookPageDetail> updatePage(
    int pageId, {
    String? title,
    String? contentJson,
    int? fileId,
    bool? isFavorite,
    int? expectedRevision,
  });

  Future<NotebookPageSummary> togglePageFavorite(int pageId, bool isFavorite);

  Future<void> deletePage(int pageId);

  Future<List<NotebookPageSummary>> loadFavoritePages();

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
  });

  Future<NotebookSearchResult> searchAll(String query, {int limit = 20});

  Future<NotebookSavedItem> quickSave({
    int? notebookPageId,
    required String text,
    String? reading,
    String? meaning,
    String? note,
    String? itemKind,
    String? exampleSentence,
    bool enrollSrs = false,
  });

  Future<NotebookSavedItem> enrollEntryToSrs(int noteEntryId);
}
