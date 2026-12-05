import 'dart:convert';

import 'package:flutter/foundation.dart';

enum NotebookV3ViewKind { page, file, folder, allItems, favorites }

@immutable
class NotebookV3Selection {
  const NotebookV3Selection({required this.view, this.id});

  const NotebookV3Selection.allItems()
      : view = NotebookV3ViewKind.allItems,
        id = null;

  const NotebookV3Selection.favorites()
      : view = NotebookV3ViewKind.favorites,
        id = null;

  const NotebookV3Selection.folder(int folderId)
      : view = NotebookV3ViewKind.folder,
        id = folderId;

  const NotebookV3Selection.file(int fileId)
      : view = NotebookV3ViewKind.file,
        id = fileId;

  const NotebookV3Selection.page(int pageId)
      : view = NotebookV3ViewKind.page,
        id = pageId;

  final NotebookV3ViewKind view;
  final int? id;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotebookV3Selection && view == other.view && id == other.id;

  @override
  int get hashCode => Object.hash(view, id);
}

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
    int? fileId,
    String? fileName,
    bool? isFavorite,
    int? revision,
    int? savedItemCount,
    int? checklistTotalCount,
    int? checklistCompletedCount,
  }) {
    return NotebookPageSummary(
      id: id,
      fileId: fileId ?? this.fileId,
      fileName: fileName ?? this.fileName,
      folderId: folderId,
      folderName: folderName,
      title: title ?? this.title,
      excerpt: excerpt,
      checklistTotalCount: checklistTotalCount ?? this.checklistTotalCount,
      checklistCompletedCount:
          checklistCompletedCount ?? this.checklistCompletedCount,
      isFavorite: isFavorite ?? this.isFavorite,
      isDefault: isDefault,
      savedItemCount: savedItemCount ?? this.savedItemCount,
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
    this.sourceType,
    this.sourceId,
    this.sourcePath,
    this.sourceTitle,
    this.contextSnippet,
    this.exampleSentence,
    this.exampleMeaning,
    this.tags = const <String>[],
    this.isFavorite = false,
    this.revision = 1,
    this.addedAt,
    this.modifiedDate,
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
  final String? sourceType;
  final int? sourceId;
  final String? sourcePath;
  final String? sourceTitle;
  final String? contextSnippet;
  final String? exampleSentence;
  final String? exampleMeaning;
  final List<String> tags;
  final bool isFavorite;
  final int revision;
  final DateTime? addedAt;
  final DateTime? modifiedDate;

  bool get isEnrolledInSrs => reviewCardId != null && reviewCardId! > 0;
  bool get isBankLinked => vocabularyId != null || kanjiId != null;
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
    this.modifiedDate,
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
  final DateTime? modifiedDate;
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

@immutable
class NotebookRichRun {
  const NotebookRichRun({
    required this.text,
    this.bold = false,
    this.italic = false,
    this.highlight,
  });

  final String text;
  final bool bold;
  final bool italic;
  final String? highlight;

  Map<String, Object?> toJson() => <String, Object?>{
    'text': text,
    if (bold) 'bold': true,
    if (italic) 'italic': true,
    if (highlight != null && highlight!.isNotEmpty) 'highlight': highlight,
  };
}

@immutable
class NotebookRichBlock {
  const NotebookRichBlock({
    required this.id,
    required this.type,
    this.level = 2,
    this.checked = false,
    this.runs = const <NotebookRichRun>[],
  });

  final String id;
  final String type;
  final int level;
  final bool checked;
  final List<NotebookRichRun> runs;

  String get plainText => runs.map((r) => r.text).join();

  NotebookRichBlock copyWith({
    String? type,
    int? level,
    bool? checked,
    List<NotebookRichRun>? runs,
  }) {
    return NotebookRichBlock(
      id: id,
      type: type ?? this.type,
      level: level ?? this.level,
      checked: checked ?? this.checked,
      runs: runs ?? this.runs,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'type': type,
    if (type == 'heading') 'level': level.clamp(1, 3),
    if (type == 'checklist_item') 'checked': checked,
    'runs': runs.map((r) => r.toJson()).toList(growable: false),
  };
}

@immutable
class NotebookRichDocument {
  const NotebookRichDocument({this.blocks = const <NotebookRichBlock>[]});

  final List<NotebookRichBlock> blocks;

  Map<String, Object?> toJson() => <String, Object?>{
    'type': 'doc',
    'version': 1,
    'blocks': blocks.map((b) => b.toJson()).toList(growable: false),
  };
}

/// Converts between plain/markdown-like text and Backend/Web's canonical
/// Notebook V3 `ContentJson` AST schema (`NotebookDocumentHelper.cs` & `notebookModel.js`).
abstract final class NotebookContentDocument {
  static const Set<String> _allowedTypes = <String>{
    'paragraph',
    'heading',
    'bullet_item',
    'ordered_item',
    'checklist_item',
    'quote',
  };

  static final RegExp _orderedPrefix = RegExp(r'^\d+\.\s+');

  static NotebookRichDocument parseDocument(
    String rawJsonOrText, {
    String fallbackPlainText = '',
  }) {
    final trimmed = rawJsonOrText.trim();
    if (trimmed.isEmpty) {
      return _parsePlainLines(fallbackPlainText);
    }

    if (trimmed.startsWith('{')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<Object?, Object?>) {
          final blocksRaw = decoded['blocks'];
          if (blocksRaw is List<Object?>) {
            final blocks = <NotebookRichBlock>[];
            for (var i = 0; i < blocksRaw.length && blocks.length < 500; i++) {
              final rawBlock = blocksRaw[i];
              if (rawBlock is! Map<Object?, Object?>) continue;
              final parsed = _parseBlock(rawBlock, i + 1);
              blocks.add(parsed);
            }
            if (blocks.isNotEmpty) {
              return NotebookRichDocument(blocks: blocks);
            }
            if (fallbackPlainText.trim().isNotEmpty) {
              return _parsePlainLines(fallbackPlainText);
            }
            return const NotebookRichDocument();
          }
        }
      } catch (_) {
        // Fall through to plain-text parsing below.
      }
    }

    return _parsePlainLines(rawJsonOrText);
  }

  static NotebookRichBlock _parseBlock(
    Map<Object?, Object?> rawBlock,
    int fallbackIndex,
  ) {
    final rawType = rawBlock['type']?.toString().trim().toLowerCase() ?? 'paragraph';
    final normalizedType = rawType == 'checklist' ? 'checklist_item' : rawType;
    final type = _allowedTypes.contains(normalizedType)
        ? normalizedType
        : 'paragraph';

    final rawId = rawBlock['id']?.toString().trim() ?? '';
    final id = rawId.isNotEmpty ? rawId : 'b$fallbackIndex';

    final runs = <NotebookRichRun>[];
    final runsRaw = rawBlock['runs'];
    if (runsRaw is List<Object?>) {
      for (final rawRun in runsRaw) {
        if (rawRun is! Map<Object?, Object?>) continue;
        final text = rawRun['text']?.toString() ?? '';
        if (text.isEmpty) continue;
        final highlightRaw = rawRun['highlight'];
        final highlight = highlightRaw == true
            ? 'yellow'
            : (highlightRaw is String && highlightRaw.trim().isNotEmpty
                ? highlightRaw.trim().toLowerCase()
                : null);
        runs.add(
          NotebookRichRun(
            text: text,
            bold: rawRun['bold'] == true,
            italic: rawRun['italic'] == true,
            highlight: highlight,
          ),
        );
      }
    } else if (rawBlock['text'] is String) {
      final text = (rawBlock['text'] as String);
      if (text.isNotEmpty) {
        runs.add(NotebookRichRun(text: text));
      }
    }

    final levelRaw = rawBlock['level'];
    final parsedLevel = levelRaw is num ? levelRaw.toInt() : 2;
    return NotebookRichBlock(
      id: id,
      type: type,
      level: parsedLevel.clamp(1, 3),
      checked: rawBlock['checked'] == true,
      runs: runs,
    );
  }

  static NotebookRichDocument _parsePlainLines(String rawText) {
    final normalized = rawText.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    if (normalized.trim().isEmpty) {
      return const NotebookRichDocument();
    }
    final lines = normalized.split('\n');
    final blocks = <NotebookRichBlock>[];
    for (var i = 0; i < lines.length && blocks.length < 500; i++) {
      final line = lines[i].trimRight();
      final id = 'b${i + 1}';
      var type = 'paragraph';
      var level = 2;
      var checked = false;
      var content = line;

      if (line.startsWith('### ')) {
        type = 'heading';
        level = 3;
        content = line.substring(4);
      } else if (line.startsWith('## ')) {
        type = 'heading';
        level = 2;
        content = line.substring(3);
      } else if (line.startsWith('# ')) {
        type = 'heading';
        level = 1;
        content = line.substring(2);
      } else if (line.startsWith('- [x] ') ||
          line.startsWith('- [X] ') ||
          line.startsWith('[x] ') ||
          line.startsWith('[X] ')) {
        type = 'checklist_item';
        checked = true;
        content = line.startsWith('- ') ? line.substring(6) : line.substring(4);
      } else if (line.startsWith('- [ ] ') || line.startsWith('[ ] ')) {
        type = 'checklist_item';
        checked = false;
        content = line.startsWith('- ') ? line.substring(6) : line.substring(4);
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        type = 'bullet_item';
        content = line.substring(2);
      } else if (_orderedPrefix.hasMatch(line)) {
        type = 'ordered_item';
        content = line.replaceFirst(_orderedPrefix, '');
      } else if (line.startsWith('> ')) {
        type = 'quote';
        content = line.substring(2);
      }

      blocks.add(
        NotebookRichBlock(
          id: id,
          type: type,
          level: level,
          checked: checked,
          runs: content.isNotEmpty
              ? <NotebookRichRun>[NotebookRichRun(text: content)]
              : const <NotebookRichRun>[],
        ),
      );
    }
    return NotebookRichDocument(blocks: blocks);
  }

  static String encodeDocument(NotebookRichDocument document) =>
      jsonEncode(document.toJson());

  static String encodeParagraphs(String text) =>
      encodeDocument(_parsePlainLines(text));

  static String documentToEditableText(NotebookRichDocument doc) {
    final lines = <String>[];
    var orderedNumber = 0;
    for (final block in doc.blocks) {
      final text = block.plainText;
      if (block.type == 'ordered_item') {
        orderedNumber += 1;
        lines.add('$orderedNumber. $text');
        continue;
      }
      orderedNumber = 0;
      switch (block.type) {
        case 'heading':
          final hashes = '#' * block.level.clamp(1, 3);
          lines.add('$hashes $text');
        case 'checklist_item':
          lines.add('${block.checked ? '- [x] ' : '- [ ] '}$text');
        case 'bullet_item':
          lines.add('- $text');
        case 'quote':
          lines.add('> $text');
        default:
          lines.add(text);
      }
    }
    return lines.join('\n').trimRight();
  }

  static String extractPlainText(NotebookPageDetail detail) {
    final parsed = parseDocument(
      detail.contentJson,
      fallbackPlainText: detail.contentPlainText,
    );
    if (parsed.blocks.isNotEmpty) {
      return documentToEditableText(parsed);
    }
    if (detail.contentPlainText.trim().isNotEmpty) {
      return detail.contentPlainText;
    }
    return '';
  }

  static ({int total, int completed}) countChecklist(
    NotebookRichDocument doc,
  ) {
    var total = 0;
    var completed = 0;
    for (final block in doc.blocks) {
      if (block.type == 'checklist_item') {
        total += 1;
        if (block.checked) completed += 1;
      }
    }
    return (total: total, completed: completed);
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
  });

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
  });

  Future<void> deleteEntry(int noteEntryId);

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
