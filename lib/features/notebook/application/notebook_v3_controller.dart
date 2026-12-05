import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/locale_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_controller.dart';
import 'package:rikipath_mobile/features/notebook/data/persistent_notebook_repository.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_repository.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';

final notebookV3RepositoryProvider = Provider<NotebookV3Repository?>((ref) {
  final NotebookRepository repo;
  try {
    repo = ref.watch(notebookRepositoryProvider);
  } catch (_) {
    return null;
  }
  if (repo is PersistentNotebookRepository) {
    return repo.supportsNotebookV3 ? repo : null;
  }
  if (repo is NotebookV3Repository) {
    return repo as NotebookV3Repository;
  }
  return null;
});

@immutable
class NotebookV3State {
  const NotebookV3State({
    this.tree = const NotebookTree(),
    this.favorites = const <NotebookPageSummary>[],
    this.savedItemsPage = const NotebookSavedItemsPage(),
    this.selection = const NotebookV3Selection.allItems(),
    this.activePage,
    this.isLoadingPage = false,
    this.pageError,
    this.pageRevisionConflict = false,
    this.searchResult,
    this.searchQuery = '',
    this.savedSearchQuery = '',
    this.savedKindFilter = 'all',
    this.savedSortBy = 'recent',
    this.savedPageNumber = 1,
    this.isLoadingSavedItems = false,
    this.savedItemsError,
    this.collapsedFolderIds = const <int>{},
    this.collapsedFileIds = const <int>{},
    this.isMutating = false,
    this.error,
  });

  final NotebookTree tree;
  final List<NotebookPageSummary> favorites;
  final NotebookSavedItemsPage savedItemsPage;
  final NotebookV3Selection selection;
  final NotebookPageDetail? activePage;
  final bool isLoadingPage;
  final String? pageError;
  final bool pageRevisionConflict;
  final NotebookSearchResult? searchResult;
  final String searchQuery;
  final String savedSearchQuery;
  final String savedKindFilter;
  final String savedSortBy;
  final int savedPageNumber;
  final bool isLoadingSavedItems;
  final String? savedItemsError;
  final Set<int> collapsedFolderIds;
  final Set<int> collapsedFileIds;
  final bool isMutating;
  final String? error;

  List<NotebookFileTree> get allFiles {
    final files = <NotebookFileTree>[];
    for (final folder in tree.folders) {
      for (final file in folder.files) {
        files.add(
          file.folderId != null && file.folderName.isNotEmpty
              ? file
              : NotebookFileTree(
                  id: file.id,
                  folderId: file.folderId ?? folder.id,
                  folderName:
                      file.folderName.isNotEmpty ? file.folderName : folder.name,
                  name: file.name,
                  description: file.description,
                  isDefault: file.isDefault,
                  sortOrder: file.sortOrder,
                  revision: file.revision,
                  pageCount: file.pageCount,
                  savedItemCount: file.savedItemCount,
                  modifiedDate: file.modifiedDate,
                  pages: file.pages,
                ),
        );
      }
    }
    return files;
  }

  List<NotebookPageSummary> get allPages {
    final pages = <NotebookPageSummary>[];
    for (final folder in tree.folders) {
      for (final file in folder.files) {
        for (final page in file.pages) {
          pages.add(
            NotebookPageSummary(
              id: page.id,
              fileId: page.fileId > 0 ? page.fileId : file.id,
              fileName: page.fileName.isNotEmpty ? page.fileName : file.name,
              folderId: page.folderId ?? folder.id,
              folderName: page.folderName.isNotEmpty
                  ? page.folderName
                  : folder.name,
              title: page.title,
              excerpt: page.excerpt,
              checklistTotalCount: page.checklistTotalCount,
              checklistCompletedCount: page.checklistCompletedCount,
              isFavorite: page.isFavorite,
              isDefault: page.isDefault,
              savedItemCount: page.savedItemCount,
              sortOrder: page.sortOrder,
              revision: page.revision,
              createdDate: page.createdDate,
              modifiedDate: page.modifiedDate,
            ),
          );
        }
      }
    }
    return pages;
  }

  NotebookFolderTree? get activeFolder {
    if (selection.view != NotebookV3ViewKind.folder || selection.id == null) {
      return null;
    }
    for (final folder in tree.folders) {
      if (folder.id == selection.id) return folder;
    }
    return null;
  }

  NotebookFileTree? get activeFile {
    if (selection.view != NotebookV3ViewKind.file || selection.id == null) {
      return null;
    }
    for (final file in allFiles) {
      if (file.id == selection.id) return file;
    }
    return null;
  }

  NotebookPageSummary? get activePageSummary {
    if (selection.view != NotebookV3ViewKind.page || selection.id == null) {
      return null;
    }
    for (final page in allPages) {
      if (page.id == selection.id) return page;
    }
    return null;
  }

  bool isFolderExpanded(int folderId) =>
      !collapsedFolderIds.contains(folderId);

  bool isFileExpanded(int fileId) => !collapsedFileIds.contains(fileId);

  NotebookV3State copyWith({
    NotebookTree? tree,
    List<NotebookPageSummary>? favorites,
    NotebookSavedItemsPage? savedItemsPage,
    NotebookV3Selection? selection,
    NotebookPageDetail? activePage,
    bool clearActivePage = false,
    bool? isLoadingPage,
    String? pageError,
    bool clearPageError = false,
    bool? pageRevisionConflict,
    NotebookSearchResult? searchResult,
    bool clearSearchResult = false,
    String? searchQuery,
    String? savedSearchQuery,
    String? savedKindFilter,
    String? savedSortBy,
    int? savedPageNumber,
    bool? isLoadingSavedItems,
    String? savedItemsError,
    bool clearSavedItemsError = false,
    Set<int>? collapsedFolderIds,
    Set<int>? collapsedFileIds,
    bool? isMutating,
    String? error,
    bool clearError = false,
  }) {
    return NotebookV3State(
      tree: tree ?? this.tree,
      favorites: favorites ?? this.favorites,
      savedItemsPage: savedItemsPage ?? this.savedItemsPage,
      selection: selection ?? this.selection,
      activePage: clearActivePage ? null : (activePage ?? this.activePage),
      isLoadingPage: isLoadingPage ?? this.isLoadingPage,
      pageError: clearPageError ? null : (pageError ?? this.pageError),
      pageRevisionConflict: pageRevisionConflict ?? this.pageRevisionConflict,
      searchResult:
          clearSearchResult ? null : (searchResult ?? this.searchResult),
      searchQuery: searchQuery ?? this.searchQuery,
      savedSearchQuery: savedSearchQuery ?? this.savedSearchQuery,
      savedKindFilter: savedKindFilter ?? this.savedKindFilter,
      savedSortBy: savedSortBy ?? this.savedSortBy,
      savedPageNumber: savedPageNumber ?? this.savedPageNumber,
      isLoadingSavedItems: isLoadingSavedItems ?? this.isLoadingSavedItems,
      savedItemsError: clearSavedItemsError
          ? null
          : (savedItemsError ?? this.savedItemsError),
      collapsedFolderIds: collapsedFolderIds ?? this.collapsedFolderIds,
      collapsedFileIds: collapsedFileIds ?? this.collapsedFileIds,
      isMutating: isMutating ?? this.isMutating,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final notebookV3ControllerProvider =
    AsyncNotifierProvider<NotebookV3Controller, NotebookV3State>(
      NotebookV3Controller.new,
      retry: (_, _) => null,
    );

class NotebookV3Controller extends AsyncNotifier<NotebookV3State> {
  static const int _defaultSavedPageSize = 24;

  NotebookV3Repository? get _repo => ref.read(notebookV3RepositoryProvider);

  @override
  Future<NotebookV3State> build() async {
    final repo = ref.watch(notebookV3RepositoryProvider);
    if (repo == null) {
      return const NotebookV3State();
    }
    return _loadAll(repo);
  }

  Future<NotebookV3State> _loadAll(
    NotebookV3Repository repo, {
    NotebookV3State? base,
    NotebookV3Selection? preferredSelection,
    bool loadActivePageDetail = true,
  }) async {
    final savedSearch = base?.savedSearchQuery ?? '';
    final savedKind = base?.savedKindFilter ?? 'all';
    final savedSort = base?.savedSortBy ?? 'recent';
    final savedPage = base?.savedPageNumber ?? 1;

    final results = await Future.wait<Object?>(<Future<Object?>>[
      repo.loadTree(),
      repo.loadFavoritePages(),
      repo.loadSavedItems(
        search: savedSearch.trim().isEmpty ? null : savedSearch.trim(),
        kind: savedKind == 'all' ? null : savedKind,
        sortBy: savedSort,
        page: savedPage,
        pageSize: _defaultSavedPageSize,
      ),
    ]);

    final tree = results[0]! as NotebookTree;
    final favorites = results[1]! as List<NotebookPageSummary>;
    final savedItemsPage = results[2]! as NotebookSavedItemsPage;

    final nextSelection = _resolveValidSelection(
      tree,
      preferredSelection ?? base?.selection,
    );

    NotebookPageDetail? activePage;
    String? pageError;
    var clearActivePage = false;

    if (nextSelection.view == NotebookV3ViewKind.page &&
        nextSelection.id != null) {
      if (loadActivePageDetail) {
        try {
          activePage = await repo.loadPage(nextSelection.id!);
        } catch (error) {
          pageError = _localizedError(error);
          clearActivePage = true;
        }
      } else if (base?.activePage?.id == nextSelection.id) {
        activePage = base?.activePage;
      }
    } else {
      clearActivePage = true;
    }

    return (base ?? const NotebookV3State()).copyWith(
      tree: tree,
      favorites: favorites,
      savedItemsPage: savedItemsPage,
      selection: nextSelection,
      activePage: activePage,
      clearActivePage: clearActivePage,
      isLoadingPage: false,
      pageError: pageError,
      clearPageError: pageError == null,
      pageRevisionConflict: false,
      isMutating: false,
      isLoadingSavedItems: false,
      clearSavedItemsError: true,
      clearError: true,
    );
  }

  NotebookV3Selection _resolveValidSelection(
    NotebookTree tree,
    NotebookV3Selection? candidate,
  ) {
    final probeState = NotebookV3State(tree: tree);
    final allFiles = probeState.allFiles;
    final allPages = probeState.allPages;

    if (candidate != null) {
      switch (candidate.view) {
        case NotebookV3ViewKind.allItems:
        case NotebookV3ViewKind.favorites:
          return candidate;
        case NotebookV3ViewKind.folder:
          if (candidate.id != null &&
              tree.folders.any((f) => f.id == candidate.id)) {
            return candidate;
          }
        case NotebookV3ViewKind.file:
          if (candidate.id != null &&
              allFiles.any((f) => f.id == candidate.id)) {
            return candidate;
          }
        case NotebookV3ViewKind.page:
          if (candidate.id != null &&
              allPages.any((p) => p.id == candidate.id)) {
            return candidate;
          }
      }
    }

    if (allPages.isNotEmpty) {
      return NotebookV3Selection.page(allPages.first.id);
    }
    if (allFiles.isNotEmpty) {
      return NotebookV3Selection.file(allFiles.first.id);
    }
    if (tree.folders.isNotEmpty) {
      return NotebookV3Selection.folder(tree.folders.first.id);
    }
    return const NotebookV3Selection.allItems();
  }

  Future<void> refresh() async {
    final repo = _repo;
    if (repo == null) return;
    final current = state.value;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _loadAll(repo, base: current));
  }

  void clearError() {
    final current = state.value;
    if (current == null || current.error == null) return;
    state = AsyncData(current.copyWith(clearError: true));
  }

  void toggleFolderExpanded(int folderId) {
    final current = state.value;
    if (current == null) return;
    final next = Set<int>.from(current.collapsedFolderIds);
    if (!next.add(folderId)) {
      next.remove(folderId);
    }
    state = AsyncData(current.copyWith(collapsedFolderIds: next));
  }

  void toggleFileExpanded(int fileId) {
    final current = state.value;
    if (current == null) return;
    final next = Set<int>.from(current.collapsedFileIds);
    if (!next.add(fileId)) {
      next.remove(fileId);
    }
    state = AsyncData(current.copyWith(collapsedFileIds: next));
  }

  Future<void> selectView(
    NotebookV3ViewKind view, {
    int? id,
    bool clearGlobalSearch = true,
  }) async {
    final repo = _repo;
    final current = state.value;
    if (current == null) return;

    final nextSelection = NotebookV3Selection(view: view, id: id);
    final nextCollapsedFolders = Set<int>.from(current.collapsedFolderIds);
    final nextCollapsedFiles = Set<int>.from(current.collapsedFileIds);

    if (view == NotebookV3ViewKind.folder && id != null) {
      nextCollapsedFolders.remove(id);
    } else if (view == NotebookV3ViewKind.file && id != null) {
      nextCollapsedFiles.remove(id);
      for (final f in current.allFiles) {
        if (f.id == id && f.folderId != null) {
          nextCollapsedFolders.remove(f.folderId);
          break;
        }
      }
    } else if (view == NotebookV3ViewKind.page && id != null) {
      for (final p in current.allPages) {
        if (p.id == id) {
          if (p.folderId != null) nextCollapsedFolders.remove(p.folderId);
          nextCollapsedFiles.remove(p.fileId);
          break;
        }
      }
    }

    final shouldClearSearch =
        clearGlobalSearch && current.searchQuery.isNotEmpty;

    if (view != NotebookV3ViewKind.page || id == null) {
      state = AsyncData(
        current.copyWith(
          selection: nextSelection,
          collapsedFolderIds: nextCollapsedFolders,
          collapsedFileIds: nextCollapsedFiles,
          clearActivePage: true,
          isLoadingPage: false,
          clearPageError: true,
          pageRevisionConflict: false,
          searchQuery: shouldClearSearch ? '' : current.searchQuery,
          clearSearchResult: shouldClearSearch,
          clearError: true,
        ),
      );
      if (view == NotebookV3ViewKind.favorites && repo != null) {
        await _refreshFavoritesSilently(repo);
      } else if (view == NotebookV3ViewKind.allItems && repo != null) {
        await loadSavedItems();
      }
      return;
    }

    state = AsyncData(
      current.copyWith(
        selection: nextSelection,
        collapsedFolderIds: nextCollapsedFolders,
        collapsedFileIds: nextCollapsedFiles,
        clearActivePage: current.activePage?.id != id,
        isLoadingPage: true,
        clearPageError: true,
        pageRevisionConflict: false,
        searchQuery: shouldClearSearch ? '' : current.searchQuery,
        clearSearchResult: shouldClearSearch,
        clearError: true,
      ),
    );

    if (repo == null) return;
    try {
      final page = await repo.loadPage(id);
      final latest = state.value;
      if (latest == null ||
          latest.selection != NotebookV3Selection.page(id)) {
        return;
      }
      state = AsyncData(
        latest.copyWith(
          activePage: page,
          isLoadingPage: false,
          clearPageError: true,
          pageRevisionConflict: false,
        ),
      );
    } catch (error) {
      final latest = state.value;
      if (latest == null ||
          latest.selection != NotebookV3Selection.page(id)) {
        return;
      }
      state = AsyncData(
        latest.copyWith(
          isLoadingPage: false,
          pageError: _localizedError(error),
        ),
      );
    }
  }

  Future<void> _refreshFavoritesSilently(NotebookV3Repository repo) async {
    try {
      final favs = await repo.loadFavoritePages();
      final latest = state.value;
      if (latest != null) {
        state = AsyncData(latest.copyWith(favorites: favs));
      }
    } catch (_) {}
  }

  Future<void> reloadActivePage() async {
    final pageId = state.value?.selection.id;
    if (pageId == null ||
        state.value?.selection.view != NotebookV3ViewKind.page) {
      return;
    }
    await selectView(NotebookV3ViewKind.page, id: pageId);
  }

  Future<bool> createFolder(String name) async {
    final repo = _repo;
    final current = state.value;
    final trimmed = name.trim();
    if (repo == null || current == null || trimmed.isEmpty) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final created = await repo.createFolder(trimmed);
      final reloaded = await _loadAll(
        repo,
        base: current,
        preferredSelection: NotebookV3Selection.folder(created.id),
      );
      state = AsyncData(reloaded);
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<bool> renameFolder(
    int folderId,
    String name, {
    int? expectedRevision,
  }) async {
    final repo = _repo;
    final current = state.value;
    final trimmed = name.trim();
    if (repo == null || current == null || trimmed.isEmpty) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.renameFolder(
        folderId,
        trimmed,
        expectedRevision: expectedRevision,
      );
      final reloaded = await _loadAll(repo, base: current);
      state = AsyncData(reloaded);
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<bool> deleteFolder(int folderId, {bool cascade = false}) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.deleteFolder(folderId, cascade: cascade);
      final wasInDeletedFolder =
          (current.selection.view == NotebookV3ViewKind.folder &&
              current.selection.id == folderId) ||
          (current.activeFile?.folderId == folderId) ||
          (current.activePageSummary?.folderId == folderId);
      final nextSelection = wasInDeletedFolder
          ? const NotebookV3Selection.allItems()
          : current.selection;
      final reloaded = await _loadAll(
        repo,
        base: current,
        preferredSelection: nextSelection,
      );
      state = AsyncData(reloaded);
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<bool> createFile({
    required int? folderId,
    required String name,
    String? description,
  }) async {
    final repo = _repo;
    final current = state.value;
    final trimmed = name.trim();
    if (repo == null || current == null || trimmed.isEmpty) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final created = await repo.createFile(
        folderId: folderId,
        name: trimmed,
        description: description,
      );
      final initialPage =
          created.pages.isNotEmpty ? created.pages.first : null;
      final preferred = initialPage != null
          ? NotebookV3Selection.page(initialPage.id)
          : NotebookV3Selection.file(created.id);
      final reloaded = await _loadAll(
        repo,
        base: current,
        preferredSelection: preferred,
      );
      state = AsyncData(reloaded);
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<bool> updateFile(
    int fileId, {
    String? name,
    String? description,
    int? folderId,
    int? expectedRevision,
  }) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.updateFile(
        fileId,
        name: name,
        description: description,
        folderId: folderId,
        expectedRevision: expectedRevision,
      );
      final reloaded = await _loadAll(repo, base: current);
      state = AsyncData(reloaded);
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<bool> deleteFile(int fileId, {bool cascade = false}) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      int? parentFolderId;
      for (final file in current.allFiles) {
        if (file.id == fileId) {
          parentFolderId = file.folderId;
          break;
        }
      }
      await repo.deleteFile(fileId, cascade: cascade);
      final wasInDeletedFile =
          (current.selection.view == NotebookV3ViewKind.file &&
              current.selection.id == fileId) ||
          (current.selection.view == NotebookV3ViewKind.page &&
              current.activePageSummary?.fileId == fileId);
      final nextSelection = wasInDeletedFile
          ? (parentFolderId != null
                ? NotebookV3Selection.folder(parentFolderId)
                : const NotebookV3Selection.allItems())
          : current.selection;
      final reloaded = await _loadAll(
        repo,
        base: current,
        preferredSelection: nextSelection,
      );
      state = AsyncData(reloaded);
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<NotebookPageDetail?> createPage(int fileId, String title) async {
    final repo = _repo;
    final current = state.value;
    final trimmed = title.trim();
    if (repo == null || current == null || trimmed.isEmpty) return null;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final created = await repo.createPage(
        fileId: fileId,
        title: trimmed,
        contentJson: NotebookContentDocument.encodeParagraphs(''),
      );
      final reloaded = await _loadAll(
        repo,
        base: current,
        preferredSelection: NotebookV3Selection.page(created.id),
        loadActivePageDetail: false,
      );
      state = AsyncData(reloaded.copyWith(activePage: created));
      return created;
    } catch (error) {
      _setError(current, error);
      return null;
    }
  }

  Future<NotebookPageDetail?> savePage({
    required int pageId,
    required String title,
    String? plainText,
    String? contentJson,
    int? expectedRevision,
  }) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null || title.trim().isEmpty) return null;
    state = AsyncData(
      current.copyWith(
        isMutating: true,
        pageRevisionConflict: false,
        clearError: true,
      ),
    );
    try {
      final payloadJson = contentJson ??
          NotebookContentDocument.encodeParagraphs(plainText ?? '');
      final updated = await repo.updatePage(
        pageId,
        title: title.trim(),
        contentJson: payloadJson,
        expectedRevision: expectedRevision,
      );
      final reloaded = await _loadAll(
        repo,
        base: current,
        preferredSelection: current.selection,
        loadActivePageDetail: false,
      );
      final keepUpdated =
          reloaded.selection == NotebookV3Selection.page(pageId);
      state = AsyncData(
        reloaded.copyWith(
          activePage: keepUpdated ? updated : reloaded.activePage,
          pageRevisionConflict: false,
        ),
      );
      return updated;
    } catch (error) {
      final isConflict =
          error is ApiError && error.errorCode == 'NOTEBOOK_REVISION_CONFLICT';
      state = AsyncData(
        (state.value ?? current).copyWith(
          isMutating: false,
          pageRevisionConflict: isConflict,
          error: isConflict ? error.message : _localizedError(error),
        ),
      );
      return null;
    }
  }

  Future<bool> renameOrMovePage({
    required int pageId,
    String? title,
    int? fileId,
    int? expectedRevision,
  }) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final updated = await repo.updatePage(
        pageId,
        title: title?.trim(),
        fileId: fileId,
        expectedRevision: expectedRevision,
      );
      final reloaded = await _loadAll(
        repo,
        base: current,
        loadActivePageDetail: false,
      );
      final isCurrentPage =
          reloaded.selection == NotebookV3Selection.page(pageId);
      state = AsyncData(
        reloaded.copyWith(
          activePage: isCurrentPage ? updated : reloaded.activePage,
        ),
      );
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<void> togglePageFavorite(int pageId, bool nextFavorite) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.togglePageFavorite(pageId, nextFavorite);
      final reloaded = await _loadAll(
        repo,
        base: current,
        loadActivePageDetail:
            current.selection == NotebookV3Selection.page(pageId),
      );
      state = AsyncData(reloaded);
    } catch (error) {
      _setError(current, error);
    }
  }

  Future<bool> deletePage(int pageId) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      NotebookV3Selection nextSelection = current.selection;
      if (current.selection == NotebookV3Selection.page(pageId)) {
        final summary = current.allPages
            .where((p) => p.id == pageId)
            .firstOrNull;
        if (summary != null) {
          final siblings = current.allPages
              .where((p) => p.fileId == summary.fileId && p.id != pageId)
              .toList(growable: false);
          if (siblings.isNotEmpty) {
            nextSelection = NotebookV3Selection.page(siblings.first.id);
          } else {
            nextSelection = NotebookV3Selection.file(summary.fileId);
          }
        } else {
          nextSelection = const NotebookV3Selection.allItems();
        }
      }

      await repo.deletePage(pageId);
      final reloaded = await _loadAll(
        repo,
        base: current,
        preferredSelection: nextSelection,
      );
      state = AsyncData(reloaded);
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<void> search(String query) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      state = AsyncData(
        current.copyWith(
          searchQuery: '',
          clearSearchResult: true,
          clearError: true,
        ),
      );
      return;
    }
    state = AsyncData(
      current.copyWith(
        searchQuery: trimmed,
        isMutating: true,
        clearError: true,
      ),
    );
    try {
      final result = await repo.searchAll(trimmed);
      state = AsyncData(
        (state.value ?? current).copyWith(
          searchQuery: trimmed,
          searchResult: result,
          isMutating: false,
        ),
      );
    } catch (error) {
      _setError(current, error);
    }
  }

  Future<void> loadSavedItems({
    String? search,
    String? kind,
    String? sortBy,
    int? page,
  }) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;

    final nextSearch = search ?? current.savedSearchQuery;
    final nextKind = kind ?? current.savedKindFilter;
    final nextSort = sortBy ?? current.savedSortBy;
    final nextPage = page ?? current.savedPageNumber;

    state = AsyncData(
      current.copyWith(
        savedSearchQuery: nextSearch,
        savedKindFilter: nextKind,
        savedSortBy: nextSort,
        savedPageNumber: nextPage,
        isLoadingSavedItems: true,
        clearSavedItemsError: true,
      ),
    );
    try {
      final result = await repo.loadSavedItems(
        search: nextSearch.trim().isEmpty ? null : nextSearch.trim(),
        kind: nextKind == 'all' ? null : nextKind,
        sortBy: nextSort,
        page: nextPage,
        pageSize: _defaultSavedPageSize,
      );
      state = AsyncData(
        (state.value ?? current).copyWith(
          savedSearchQuery: nextSearch,
          savedKindFilter: nextKind,
          savedSortBy: nextSort,
          savedPageNumber: nextPage,
          savedItemsPage: result,
          isLoadingSavedItems: false,
          clearSavedItemsError: true,
        ),
      );
    } catch (error) {
      state = AsyncData(
        (state.value ?? current).copyWith(
          isLoadingSavedItems: false,
          savedItemsError: _localizedError(error),
        ),
      );
    }
  }

  Future<NotebookSavedItem?> addSavedItem({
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
    final repo = _repo;
    final current = state.value;
    if (repo == null ||
        current == null ||
        word.trim().isEmpty ||
        meaning.trim().isEmpty) {
      return null;
    }
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final targetPageId = notebookPageId ?? current.activePage?.id;
      final created = await repo.addSavedItem(
        learnerNoteId: learnerNoteId,
        notebookPageId: targetPageId,
        word: word.trim(),
        reading: reading,
        meaning: meaning.trim(),
        note: note,
        itemKind: itemKind,
        highlightColor: highlightColor,
        exampleSentence: exampleSentence,
        enrollSrs: enrollSrs,
      );
      final preferredSelection =
          created.notebookPageId != null &&
              current.selection.view == NotebookV3ViewKind.page
          ? NotebookV3Selection.page(created.notebookPageId!)
          : current.selection;
      final reloaded = await _loadAll(
        repo,
        base: current,
        preferredSelection: preferredSelection,
      );
      state = AsyncData(reloaded);
      if (enrollSrs) {
        ref.invalidate(sidebarCountersProvider);
      }
      return created;
    } catch (error) {
      _setError(current, error);
      return null;
    }
  }

  Future<NotebookSavedItem?> updateSavedItem(
    int noteEntryId, {
    int? notebookPageId,
    String? word,
    String? reading,
    String? meaning,
    String? note,
    String? highlightColor,
    String? exampleSentence,
    int? expectedRevision,
  }) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return null;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final updated = await repo.updateEntry(
        noteEntryId,
        notebookPageId: notebookPageId,
        word: word,
        reading: reading,
        meaning: meaning,
        note: note,
        highlightColor: highlightColor,
        exampleSentence: exampleSentence,
        expectedRevision: expectedRevision,
      );
      final reloaded = await _loadAll(repo, base: current);
      state = AsyncData(reloaded);
      return updated;
    } catch (error) {
      _setError(current, error);
      return null;
    }
  }

  Future<bool> deleteSavedItem(int noteEntryId) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.deleteEntry(noteEntryId);
      final reloaded = await _loadAll(repo, base: current);
      state = AsyncData(reloaded);
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<bool> quickSave({
    int? notebookPageId,
    required String text,
    String? reading,
    String? meaning,
    String? note,
    bool enrollSrs = false,
  }) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null || text.trim().isEmpty) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.quickSave(
        notebookPageId: notebookPageId ?? current.activePage?.id,
        text: text.trim(),
        reading: reading,
        meaning: meaning,
        note: note,
        enrollSrs: enrollSrs,
      );
      final refreshed = await _loadAll(repo, base: current);
      state = AsyncData(refreshed);
      if (enrollSrs) {
        ref.invalidate(sidebarCountersProvider);
      }
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<NotebookSavedItem?> enrollSavedItemToSrs(int noteEntryId) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return null;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final updated = await repo.enrollEntryToSrs(noteEntryId);
      final reloaded = await _loadAll(repo, base: current);
      state = AsyncData(reloaded);
      ref.invalidate(sidebarCountersProvider);
      return updated;
    } catch (error) {
      _setError(current, error);
      return null;
    }
  }

  String _localizedError(Object error) {
    return appErrorMessage(error, ref.read(appLocalizationsProvider));
  }

  void _setError(NotebookV3State base, Object error) {
    state = AsyncData(
      (state.value ?? base).copyWith(
        isMutating: false,
        error: _localizedError(error),
      ),
    );
  }
}
