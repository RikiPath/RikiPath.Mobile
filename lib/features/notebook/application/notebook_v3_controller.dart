import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/locale_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_controller.dart';
import 'package:rikipath_mobile/features/notebook/data/persistent_notebook_repository.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';

final notebookV3RepositoryProvider = Provider<NotebookV3Repository?>((ref) {
  final repo = ref.watch(notebookRepositoryProvider);
  if (repo is PersistentNotebookRepository) {
    return repo.supportsNotebookV3 ? repo : null;
  }
  if (repo is NotebookV3Repository) {
    return repo as NotebookV3Repository;
  }
  return null;
});

enum NotebookV3Tab { workspace, favorites, saved, collections }

class NotebookV3State {
  const NotebookV3State({
    this.tree = const NotebookTree(),
    this.favorites = const <NotebookPageSummary>[],
    this.savedItemsPage = const NotebookSavedItemsPage(),
    this.activePage,
    this.searchResult,
    this.searchQuery = '',
    this.kindFilter,
    this.activeTab = NotebookV3Tab.workspace,
    this.isMutating = false,
    this.error,
  });

  final NotebookTree tree;
  final List<NotebookPageSummary> favorites;
  final NotebookSavedItemsPage savedItemsPage;
  final NotebookPageDetail? activePage;
  final NotebookSearchResult? searchResult;
  final String searchQuery;
  final String? kindFilter;
  final NotebookV3Tab activeTab;
  final bool isMutating;
  final String? error;

  NotebookV3State copyWith({
    NotebookTree? tree,
    List<NotebookPageSummary>? favorites,
    NotebookSavedItemsPage? savedItemsPage,
    NotebookPageDetail? activePage,
    bool clearActivePage = false,
    NotebookSearchResult? searchResult,
    bool clearSearchResult = false,
    String? searchQuery,
    String? kindFilter,
    bool clearKindFilter = false,
    NotebookV3Tab? activeTab,
    bool? isMutating,
    String? error,
    bool clearError = false,
  }) {
    return NotebookV3State(
      tree: tree ?? this.tree,
      favorites: favorites ?? this.favorites,
      savedItemsPage: savedItemsPage ?? this.savedItemsPage,
      activePage: clearActivePage ? null : (activePage ?? this.activePage),
      searchResult: clearSearchResult
          ? null
          : (searchResult ?? this.searchResult),
      searchQuery: searchQuery ?? this.searchQuery,
      kindFilter: clearKindFilter ? null : (kindFilter ?? this.kindFilter),
      activeTab: activeTab ?? this.activeTab,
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
  }) async {
    final results = await Future.wait<Object?>(<Future<Object?>>[
      repo.loadTree(),
      repo.loadFavoritePages(),
      repo.loadSavedItems(kind: base?.kindFilter),
    ]);
    return (base ?? const NotebookV3State()).copyWith(
      tree: results[0]! as NotebookTree,
      favorites: results[1]! as List<NotebookPageSummary>,
      savedItemsPage: results[2]! as NotebookSavedItemsPage,
      isMutating: false,
      clearError: true,
    );
  }

  Future<void> refresh() async {
    final repo = _repo;
    if (repo == null) return;
    final current = state.value ?? const NotebookV3State();
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _loadAll(repo, base: current));
  }

  void selectTab(NotebookV3Tab tab) {
    final current = state.value;
    if (current == null || current.activeTab == tab) return;
    state = AsyncData(current.copyWith(activeTab: tab, clearError: true));
  }

  void clearError() {
    final current = state.value;
    if (current == null || current.error == null) return;
    state = AsyncData(current.copyWith(clearError: true));
  }

  Future<void> openPage(int pageId) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final page = await repo.loadPage(pageId);
      state = AsyncData(
        (state.value ?? current).copyWith(activePage: page, isMutating: false),
      );
    } catch (error) {
      state = AsyncData(
        (state.value ?? current).copyWith(
          isMutating: false,
          error: appErrorMessage(
            error,
            ref.read(appLocalizationsProvider),
          ),
        ),
      );
    }
  }

  void closePage() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(clearActivePage: true));
  }

  Future<bool> createFolder(String name) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null || name.trim().isEmpty) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.createFolder(name.trim());
      state = AsyncData(await _loadAll(repo, base: current));
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<bool> createFile(int? folderId, String name) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null || name.trim().isEmpty) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.createFile(folderId: folderId, name: name.trim());
      state = AsyncData(await _loadAll(repo, base: current));
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<NotebookPageDetail?> createPage(int fileId, String title) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null || title.trim().isEmpty) return null;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final created = await repo.createPage(
        fileId: fileId,
        title: title.trim(),
        contentJson: NotebookContentDocument.encodeParagraphs(''),
      );
      final reloaded = await _loadAll(repo, base: current);
      state = AsyncData(reloaded.copyWith(activePage: created));
      return created;
    } catch (error) {
      _setError(current, error);
      return null;
    }
  }

  Future<bool> savePage({
    required int pageId,
    required String title,
    required String plainText,
    int? expectedRevision,
  }) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null || title.trim().isEmpty) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      final updated = await repo.updatePage(
        pageId,
        title: title.trim(),
        contentJson: NotebookContentDocument.encodeParagraphs(plainText),
        expectedRevision: expectedRevision,
      );
      final reloaded = await _loadAll(repo, base: current);
      state = AsyncData(reloaded.copyWith(activePage: updated));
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
      NotebookPageDetail? refreshedPage = current.activePage;
      if (refreshedPage != null && refreshedPage.id == pageId) {
        refreshedPage = await repo.loadPage(pageId);
      }
      final reloaded = await _loadAll(repo, base: current);
      state = AsyncData(
        reloaded.copyWith(activePage: refreshedPage),
      );
    } catch (error) {
      _setError(current, error);
    }
  }

  Future<void> deletePage(int pageId) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.deletePage(pageId);
      final reloaded = await _loadAll(repo, base: current);
      state = AsyncData(
        reloaded.copyWith(
          clearActivePage: current.activePage?.id == pageId,
        ),
      );
    } catch (error) {
      _setError(current, error);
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

  Future<void> filterSavedKind(String? kind) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    state = AsyncData(
      current.copyWith(
        kindFilter: kind,
        clearKindFilter: kind == null,
        isMutating: true,
        clearError: true,
      ),
    );
    try {
      final items = await repo.loadSavedItems(kind: kind);
      state = AsyncData(
        (state.value ?? current).copyWith(
          kindFilter: kind,
          clearKindFilter: kind == null,
          savedItemsPage: items,
          isMutating: false,
        ),
      );
    } catch (error) {
      _setError(current, error);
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
      NotebookPageDetail? page = current.activePage;
      if (page != null) {
        page = await repo.loadPage(page.id);
      }
      state = AsyncData(refreshed.copyWith(activePage: page));
      if (enrollSrs) {
        ref.invalidate(sidebarCountersProvider);
      }
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  Future<bool> enrollSavedItemToSrs(int noteEntryId) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return false;
    state = AsyncData(current.copyWith(isMutating: true, clearError: true));
    try {
      await repo.enrollEntryToSrs(noteEntryId);
      final reloaded = await _loadAll(repo, base: current);
      NotebookPageDetail? page = current.activePage;
      if (page != null) {
        page = await repo.loadPage(page.id);
      }
      state = AsyncData(reloaded.copyWith(activePage: page));
      ref.invalidate(sidebarCountersProvider);
      return true;
    } catch (error) {
      _setError(current, error);
      return false;
    }
  }

  void _setError(NotebookV3State base, Object error) {
    state = AsyncData(
      base.copyWith(
        isMutating: false,
        error: appErrorMessage(error, ref.read(appLocalizationsProvider)),
      ),
    );
  }
}
