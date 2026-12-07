import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/utils/student_display_formatters.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_v3_controller.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';
import 'package:rikipath_mobile/features/notebook/presentation/widgets/notebook_v3_modals.dart';
import 'package:rikipath_mobile/features/notebook/presentation/widgets/notebook_v3_nav_tree_sheet.dart';

part 'notebook_v3_mobile_views.dart';

class NotebookV3WorkspaceView extends ConsumerStatefulWidget {
  const NotebookV3WorkspaceView({this.collectionsBody, super.key});

  /// Kept optional for backward compatibility with callers; Notebook V3
  /// renders the unified Web workspace directly.
  final Widget? collectionsBody;

  @override
  ConsumerState<NotebookV3WorkspaceView> createState() =>
      _NotebookV3WorkspaceViewState();
}

class _NotebookV3WorkspaceViewState
    extends ConsumerState<NotebookV3WorkspaceView> {
  final TextEditingController _globalSearchController = TextEditingController();
  bool _searchBarExpanded = false;
  bool _editorOpen = false;

  /// Điện thoại: chọn trang rồi đẩy trình soạn toàn màn hình lên navigator
  /// gốc để che cả thanh điều hướng lẫn header.
  Future<void> _openMobileEditor(int pageId) async {
    if (_editorOpen || !mounted) return;
    _editorOpen = true;
    unawaited(
      ref
          .read(notebookV3ControllerProvider.notifier)
          .selectView(NotebookV3ViewKind.page, id: pageId),
    );
    try {
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => _MobileNoteEditorScreen(pageId: pageId),
        ),
      );
    } finally {
      _editorOpen = false;
    }
  }

  /// Nút "Viết ghi chú": mở sheet tạo mới; nếu vừa tạo một trang thì mở
  /// ngay trình soạn cho trang đó.
  Future<void> _openMobileCreateSheet(
    NotebookV3State state,
    NotebookV3Controller controller,
    RikiToastService toast,
  ) async {
    final before = ref.read(notebookV3ControllerProvider).value;
    final knownPageIds = <int>{
      for (final page in before?.allPages ?? state.allPages) page.id,
    };
    await showNotebookCreateSheet(
      context,
      state: state,
      controller: controller,
      toast: toast,
      initialKind: state.tree.folders.isEmpty ? 'folder' : 'page',
      initialFolderId: state.activeFile?.folderId ?? state.activeFolder?.id,
      initialFileId: state.activeFile?.id,
    );
    if (!mounted) return;
    final after = ref.read(notebookV3ControllerProvider).value;
    final selected = after?.selection;
    if (selected != null &&
        selected.view == NotebookV3ViewKind.page &&
        selected.id != null &&
        !knownPageIds.contains(selected.id)) {
      await _openMobileEditor(selected.id!);
    }
  }

  void _toggleSearch(NotebookV3State state, NotebookV3Controller controller) {
    setState(() {
      _searchBarExpanded = !_searchBarExpanded;
      if (!_searchBarExpanded && state.searchQuery.isNotEmpty) {
        _globalSearchController.clear();
        unawaited(controller.search(''));
      }
    });
  }

  void _onTreeSearchSubmitted(String query) {
    _globalSearchController.text = query;
    setState(() => _searchBarExpanded = query.trim().isNotEmpty);
  }

  String _mobileFolderLabel(NotebookV3State state) {
    final raw = switch (state.selection.view) {
      NotebookV3ViewKind.folder => state.activeFolder?.name,
      NotebookV3ViewKind.file => state.activeFile?.folderName,
      _ => null,
    };
    if (raw == null || raw.trim().isEmpty) return 'Tất cả thư mục';
    return StudentDisplayFormatters.sanitizeStudentLabel(raw);
  }

  @override
  void dispose() {
    _globalSearchController.dispose();
    super.dispose();
  }

  Future<void> _openContextCreateSheet(
    NotebookV3State state,
    NotebookV3Controller controller,
    RikiToastService toast,
  ) async {
    switch (state.selection.view) {
      case NotebookV3ViewKind.folder:
        await showNotebookCreateSheet(
          context,
          state: state,
          controller: controller,
          toast: toast,
          initialKind: 'file',
          initialFolderId: state.selection.id,
        );
      case NotebookV3ViewKind.file:
        await showNotebookCreateSheet(
          context,
          state: state,
          controller: controller,
          toast: toast,
          initialKind: 'page',
          initialFolderId: state.activeFile?.folderId,
          initialFileId: state.selection.id,
        );
      case NotebookV3ViewKind.page:
        await showNotebookCreateSheet(
          context,
          state: state,
          controller: controller,
          toast: toast,
          initialKind: 'item',
          initialFolderId: state.activePage?.folderId,
          initialFileId: state.activePage?.fileId,
          initialPageId: state.selection.id,
        );
      case NotebookV3ViewKind.allItems:
      case NotebookV3ViewKind.favorites:
        await showNotebookCreateSheet(
          context,
          state: state,
          controller: controller,
          toast: toast,
          initialKind: state.tree.folders.isEmpty ? 'folder' : 'page',
          initialPageId: state.allPages.firstOrNull?.id,
        );
    }
  }

  Future<void> _enrollSrs(
    NotebookV3Controller controller,
    RikiToastService toast,
    int noteEntryId,
  ) async {
    final updated = await controller.enrollSavedItemToSrs(noteEntryId);
    if (updated != null && mounted) {
      toast.success(title: context.l10n.srsAddedToReview);
    }
  }

  String _contextLabel(NotebookV3State state) {
    if (state.searchResult != null) {
      return 'Tìm: "${state.searchQuery}"';
    }
    return switch (state.selection.view) {
      NotebookV3ViewKind.page =>
        state.activePageSummary != null
            ? '${state.activePageSummary!.folderName} › ${state.activePageSummary!.fileName}'
            : (state.activePage?.title ?? 'Trang ghi chú'),
      NotebookV3ViewKind.file =>
        state.activeFile != null
            ? '${state.activeFile!.folderName} › ${state.activeFile!.name}'
            : 'Tệp ghi chú',
      NotebookV3ViewKind.folder => state.activeFolder?.name ?? 'Thư mục',
      NotebookV3ViewKind.favorites => 'Trang yêu thích',
      NotebookV3ViewKind.allItems => 'Tất cả mục đã lưu',
    };
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(notebookV3ControllerProvider);
    final controller = ref.read(notebookV3ControllerProvider.notifier);
    final toast = ref.read(rikiToastServiceProvider.notifier);

    return asyncState.when(
      loading: () => const RikiSectionSkeleton(
        key: ValueKey<String>('notebook_v3_loading'),
        itemCount: 4,
        cardHeight: 92,
        showSearch: true,
        showFilters: true,
      ),
      error: (error, _) => RikiErrorState(
        key: const ValueKey<String>('notebook_v3_error'),
        title: 'Chưa tải được Sổ tay cá nhân',
        message: error.toString(),
        actionLabel: context.l10n.retry,
        onAction: controller.refresh,
      ),
      data: (state) {
        if (RikiBreakpoints.isCompact(context)) {
          return _buildCompactWorkspace(state, controller, toast);
        }
        final inTreeWorkspace =
            state.selection.view == NotebookV3ViewKind.page ||
            state.selection.view == NotebookV3ViewKind.file ||
            state.selection.view == NotebookV3ViewKind.folder;

        return Column(
          children: [
            if (state.isMutating)
              RikiProgressIndicator(
                key: const ValueKey<String>('notebook_v3_progress'),
                semanticsLabel: context.l10n.processingSemantics,
              ),
            _WorkspaceTopBar(
              contextLabel: _contextLabel(state),
              searchExpanded:
                  _searchBarExpanded || state.searchQuery.isNotEmpty,
              onOpenTree: () => showNotebookV3NavTreeSheet(
                context,
                onSubmitSearch: _onTreeSearchSubmitted,
              ),
              onToggleSearch: () => _toggleSearch(state, controller),
              onCreateNew: () =>
                  _openContextCreateSheet(state, controller, toast),
            ),
            _QuickStripBar(
              state: state,
              inTreeWorkspace: inTreeWorkspace,
              onSelectWorkspace: () {
                final defaultPage = state.allPages.firstOrNull;
                final defaultFile = state.allFiles.firstOrNull;
                final defaultFolder = state.tree.folders.firstOrNull;
                if (defaultPage != null) {
                  unawaited(
                    controller.selectView(
                      NotebookV3ViewKind.page,
                      id: defaultPage.id,
                    ),
                  );
                } else if (defaultFile != null) {
                  unawaited(
                    controller.selectView(
                      NotebookV3ViewKind.file,
                      id: defaultFile.id,
                    ),
                  );
                } else if (defaultFolder != null) {
                  unawaited(
                    controller.selectView(
                      NotebookV3ViewKind.folder,
                      id: defaultFolder.id,
                    ),
                  );
                } else {
                  unawaited(showNotebookV3NavTreeSheet(context));
                }
              },
              onSelectFavorites: () => unawaited(
                controller.selectView(NotebookV3ViewKind.favorites),
              ),
              onSelectAllSaved: () => unawaited(
                controller.selectView(NotebookV3ViewKind.allItems),
              ),
              onQuickSave: () => showNotebookCreateSheet(
                context,
                state: state,
                controller: controller,
                toast: toast,
                initialKind: 'item',
                initialPageId:
                    state.activePage?.id ?? state.allPages.firstOrNull?.id,
              ),
            ),
            if (_searchBarExpanded || state.searchQuery.isNotEmpty)
              _buildSearchField(state, controller),
            if (state.error != null && !state.pageRevisionConflict)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space4,
                  AppSpacing.space1,
                  AppSpacing.space4,
                  AppSpacing.space1,
                ),
                child: RikiErrorBanner(message: state.error!),
              ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.brandPrimary,
                onRefresh: controller.refresh,
                child: _buildMainPane(state, controller, toast),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchField(
    NotebookV3State state,
    NotebookV3Controller controller,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space1,
        AppSpacing.space4,
        AppSpacing.space2,
      ),
      child: TextField(
        key: const ValueKey<String>('notebook_v3_search_field'),
        controller: _globalSearchController,
        textInputAction: TextInputAction.search,
        onSubmitted: controller.search,
        decoration: InputDecoration(
          hintText: context.l10n.notebookV3SearchHint,
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_globalSearchController.text.isNotEmpty ||
                  state.searchQuery.isNotEmpty)
                IconButton(
                  tooltip: context.l10n.clearSearch,
                  onPressed: () {
                    _globalSearchController.clear();
                    setState(() => _searchBarExpanded = false);
                    unawaited(controller.search(''));
                  },
                  icon: const Icon(Icons.close, size: 18),
                ),
              IconButton(
                tooltip: 'Tìm',
                onPressed: () => unawaited(
                  controller.search(_globalSearchController.text),
                ),
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactWorkspace(
    NotebookV3State state,
    NotebookV3Controller controller,
    RikiToastService toast,
  ) {
    final searchOpen = _searchBarExpanded || state.searchQuery.isNotEmpty;
    final favCount = state.tree.stats.favoritePagesCount;
    final savedCount = state.tree.stats.totalSavedItems;
    final selectedTab = state.searchQuery.isNotEmpty
        ? null
        : switch (state.selection.view) {
            NotebookV3ViewKind.favorites => _MobileNotebookTab.favorites,
            NotebookV3ViewKind.allItems => _MobileNotebookTab.saved,
            NotebookV3ViewKind.page => _MobileNotebookTab.all,
            NotebookV3ViewKind.folder || NotebookV3ViewKind.file => null,
          };

    void selectTab(_MobileNotebookTab tab) {
      switch (tab) {
        case _MobileNotebookTab.all:
          final pageId = state.activePage?.id ?? state.allPages.firstOrNull?.id;
          if (pageId != null) {
            unawaited(
              controller.selectView(NotebookV3ViewKind.page, id: pageId),
            );
          } else if (state.tree.folders.isNotEmpty) {
            unawaited(
              controller.selectView(
                NotebookV3ViewKind.folder,
                id: state.tree.folders.first.id,
              ),
            );
          } else {
            unawaited(
              showNotebookV3NavTreeSheet(
                context,
                onSubmitSearch: _onTreeSearchSubmitted,
                onSelectPage: (pid) => unawaited(_openMobileEditor(pid)),
              ),
            );
          }
        case _MobileNotebookTab.favorites:
          unawaited(controller.selectView(NotebookV3ViewKind.favorites));
        case _MobileNotebookTab.saved:
          unawaited(controller.selectView(NotebookV3ViewKind.allItems));
      }
    }

    return Stack(
      children: [
        Column(
          children: [
            if (state.isMutating)
              RikiProgressIndicator(
                key: const ValueKey<String>('notebook_v3_progress'),
                semanticsLabel: context.l10n.processingSemantics,
              ),
            _MobileNotebookHeader(
              folderLabel: _mobileFolderLabel(state),
              searchExpanded: searchOpen,
              onOpenFolders: () => showNotebookV3NavTreeSheet(
                context,
                onSubmitSearch: _onTreeSearchSubmitted,
                onSelectPage: (pid) => unawaited(_openMobileEditor(pid)),
              ),
              onToggleSearch: () => _toggleSearch(state, controller),
            ),
            if (searchOpen) _buildSearchField(state, controller),
            RikiFilterChipRow<_MobileNotebookTab>(
              items: <RikiChipItem<_MobileNotebookTab>>[
                RikiChipItem(
                  value: _MobileNotebookTab.all,
                  label: context.l10n.notebookV3WorkspaceTab,
                  key: const ValueKey<String>('notebook_v3_tab_workspace'),
                ),
                RikiChipItem(
                  value: _MobileNotebookTab.favorites,
                  label: favCount > 0
                      ? '${context.l10n.notebookV3FavoritesTab} ($favCount)'
                      : context.l10n.notebookV3FavoritesTab,
                  key: const ValueKey<String>('notebook_v3_tab_favorites'),
                ),
                RikiChipItem(
                  value: _MobileNotebookTab.saved,
                  label: savedCount > 0
                      ? '${context.l10n.notebookV3SavedTab} ($savedCount)'
                      : context.l10n.notebookV3SavedTab,
                  key: const ValueKey<String>('notebook_v3_tab_saved'),
                ),
                RikiChipItem.action(
                  label: context.l10n.notebookV3QuickSave,
                  icon: Icons.bolt_rounded,
                  key: const ValueKey<String>('notebook_v3_quick_save_button'),
                  onPressed: () => showNotebookCreateSheet(
                    context,
                    state: state,
                    controller: controller,
                    toast: toast,
                    initialKind: 'item',
                    initialPageId:
                        state.activePage?.id ?? state.allPages.firstOrNull?.id,
                  ),
                ),
              ],
              selected: selectedTab,
              onSelected: selectTab,
            ),
            const SizedBox(height: AppSpacing.space1),
            if (state.error != null && !state.pageRevisionConflict)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  RikiMobileMetrics.screenGutter,
                  AppSpacing.space1,
                  RikiMobileMetrics.screenGutter,
                  AppSpacing.space1,
                ),
                child: RikiErrorBanner(message: state.error!),
              ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.brandPrimary,
                onRefresh: controller.refresh,
                child: _buildMainPane(state, controller, toast, compact: true),
              ),
            ),
          ],
        ),
        Positioned(
          right: RikiMobileMetrics.screenGutter,
          bottom: RikiMobileMetrics.screenGutter,
          child: FloatingActionButton.extended(
            key: const ValueKey<String>('notebook_v3_create_button'),
            heroTag: 'notebook_v3_create_fab',
            backgroundColor: AppColors.brandPrimary,
            foregroundColor: AppColors.surfacePrimary,
            elevation: 2,
            onPressed: () =>
                unawaited(_openMobileCreateSheet(state, controller, toast)),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Viết ghi chú'),
          ),
        ),
      ],
    );
  }

  Widget _buildMainPane(
    NotebookV3State state,
    NotebookV3Controller controller,
    RikiToastService toast, {
    bool compact = false,
  }) {
    // Trên điện thoại, mở trang ghi chú = đẩy trình soạn toàn màn hình.
    void openPage(int pid) => compact
        ? unawaited(_openMobileEditor(pid))
        : unawaited(controller.selectView(NotebookV3ViewKind.page, id: pid));

    if (state.searchResult != null && state.searchQuery.isNotEmpty) {
      return _GlobalSearchView(
        result: state.searchResult!,
        onClear: () {
          _globalSearchController.clear();
          setState(() => _searchBarExpanded = false);
          unawaited(controller.search(''));
        },
        onSelectFolder: (fid) =>
            unawaited(controller.selectView(NotebookV3ViewKind.folder, id: fid)),
        onSelectFile: (flId) =>
            unawaited(controller.selectView(NotebookV3ViewKind.file, id: flId)),
        onSelectPage: (pid) =>
            openPage(pid),
        onOpenItemDetail: (item) => showSavedItemDetailSheet(
          context,
          state: state,
          controller: controller,
          toast: toast,
          item: item,
          onOpenPage: (pid) =>
              openPage(pid),
        ),
        onEnrollSrs: (entryId) => _enrollSrs(controller, toast, entryId),
      );
    }

    switch (state.selection.view) {
      case NotebookV3ViewKind.favorites:
        return _FavoritePagesView(
          pages: state.favorites,
          onSelectPage: (pid) => openPage(pid),
          onRemoveFavorite: (pid) =>
              unawaited(controller.togglePageFavorite(pid, false)),
        );

      case NotebookV3ViewKind.folder:
        final folder = state.activeFolder;
        if (folder != null) {
          return _FolderContextView(
            folder: folder,
            onSelectFile: (flId) => unawaited(
              controller.selectView(NotebookV3ViewKind.file, id: flId),
            ),
            onCreateFile: () => showNotebookCreateSheet(
              context,
              state: state,
              controller: controller,
              toast: toast,
              initialKind: 'file',
              initialFolderId: folder.id,
            ),
            onRenameFolder: () => showNotebookRenameMoveSheet(
              context,
              state: state,
              controller: controller,
              toast: toast,
              kind: 'folder',
              id: folder.id,
              initialName: folder.name,
              revision: folder.revision,
            ),
            onDeleteFolder: () => confirmDeleteNotebookFolder(
              context,
              controller: controller,
              toast: toast,
              folder: folder,
            ),
            onRenameMoveFile: (file) => showNotebookRenameMoveSheet(
              context,
              state: state,
              controller: controller,
              toast: toast,
              kind: 'file',
              id: file.id,
              initialName: file.name,
              initialDescription: file.description,
              initialParentId: file.folderId ?? folder.id,
              revision: file.revision,
            ),
            onDeleteFile: (file) => confirmDeleteNotebookFile(
              context,
              controller: controller,
              toast: toast,
              file: file,
            ),
          );
        }

      case NotebookV3ViewKind.file:
        final file = state.activeFile;
        if (file != null) {
          return _FileContextView(
            file: file,
            onSelectFolder: (fid) => unawaited(
              controller.selectView(NotebookV3ViewKind.folder, id: fid),
            ),
            onSelectPage: (pid) => openPage(pid),
            onCreatePage: () => showNotebookCreateSheet(
              context,
              state: state,
              controller: controller,
              toast: toast,
              initialKind: 'page',
              initialFolderId: file.folderId,
              initialFileId: file.id,
            ),
            onRenameMoveFile: () => showNotebookRenameMoveSheet(
              context,
              state: state,
              controller: controller,
              toast: toast,
              kind: 'file',
              id: file.id,
              initialName: file.name,
              initialDescription: file.description,
              initialParentId: file.folderId,
              revision: file.revision,
            ),
            onDeleteFile: () => confirmDeleteNotebookFile(
              context,
              controller: controller,
              toast: toast,
              file: file,
            ),
            onTogglePageFavorite: (pid, next) =>
                unawaited(controller.togglePageFavorite(pid, next)),
            onDeletePage: (page) => confirmDeleteNotebookPage(
              context,
              controller: controller,
              toast: toast,
              pageId: page.id,
              title: page.title,
            ),
          );
        }

      case NotebookV3ViewKind.page:
        if (compact) {
          return _MobileNoteListView(
            pages: state.allPages,
            onOpenPage: openPage,
            onToggleFavorite: (pid, next) =>
                unawaited(controller.togglePageFavorite(pid, next)),
            onCreatePage: () => _openMobileCreateSheet(state, controller, toast),
          );
        }
        if (state.isLoadingPage && state.activePage == null) {
          return const RikiSectionSkeleton(
            itemCount: 3,
            cardHeight: 88,
            showSearch: false,
            showFilters: false,
          );
        }
        if (state.pageError != null && state.activePage == null) {
          return RikiErrorState(
            title: 'Chưa tải được trang ghi chú',
            message: state.pageError!,
            actionLabel: context.l10n.retry,
            onAction: controller.reloadActivePage,
          );
        }
        if (state.activePage != null) {
          final page = state.activePage!;
          return _ActivePageEditorPane(
            key: ValueKey<String>(
              'notebook_v3_editor_${page.id}_${page.revision}',
            ),
            page: page,
            isMutating: state.isMutating,
            hasRevisionConflict: state.pageRevisionConflict,
            onReloadLatest: controller.reloadActivePage,
            onSelectFolder: (fid) => unawaited(
              controller.selectView(NotebookV3ViewKind.folder, id: fid),
            ),
            onSelectFile: (flId) => unawaited(
              controller.selectView(NotebookV3ViewKind.file, id: flId),
            ),
            onSaveDocument: (title, docJson) async {
              final updated = await controller.savePage(
                pageId: page.id,
                title: title,
                contentJson: docJson,
                expectedRevision: page.revision,
              );
              if (updated != null && mounted) {
                toast.success(title: 'Đã lưu trang ghi chú');
                return true;
              }
              return false;
            },
            onToggleFavorite: () => unawaited(
              controller.togglePageFavorite(page.id, !page.isFavorite),
            ),
            onRenameMovePage: () => showNotebookRenameMoveSheet(
              context,
              state: state,
              controller: controller,
              toast: toast,
              kind: 'page',
              id: page.id,
              initialName: page.title,
              initialParentId: page.fileId,
              revision: page.revision,
            ),
            onDeletePage: () => confirmDeleteNotebookPage(
              context,
              controller: controller,
              toast: toast,
              pageId: page.id,
              title: page.title,
            ),
            onAddSavedItem: () => showNotebookCreateSheet(
              context,
              state: state,
              controller: controller,
              toast: toast,
              initialKind: 'item',
              initialFolderId: page.folderId,
              initialFileId: page.fileId,
              initialPageId: page.id,
            ),
            onOpenItemDetail: (item) => showSavedItemDetailSheet(
              context,
              state: state,
              controller: controller,
              toast: toast,
              item: item,
              onOpenPage: (pid) => openPage(pid),
            ),
            onEnrollSrs: (entryId) => _enrollSrs(controller, toast, entryId),
          );
        }

      case NotebookV3ViewKind.allItems:
        break;
    }

    return _AllSavedItemsView(
      state: state,
      onAddItem: () => showNotebookCreateSheet(
        context,
        state: state,
        controller: controller,
        toast: toast,
        initialKind: 'item',
        initialPageId: state.allPages.firstOrNull?.id,
      ),
      onCreateStarter: () => showNotebookCreateSheet(
        context,
        state: state,
        controller: controller,
        toast: toast,
        initialKind: state.tree.folders.isEmpty ? 'folder' : 'page',
      ),
      onSearchChanged: (query) => unawaited(
        controller.loadSavedItems(search: query, page: 1),
      ),
      onKindChanged: (kind) => unawaited(
        controller.loadSavedItems(kind: kind, page: 1),
      ),
      onSortChanged: (sort) => unawaited(
        controller.loadSavedItems(sortBy: sort, page: 1),
      ),
      onPageChanged: (page) => unawaited(
        controller.loadSavedItems(page: page),
      ),
      onSelectPage: (pid) => openPage(pid),
      onOpenItemDetail: (item) => showSavedItemDetailSheet(
        context,
        state: state,
        controller: controller,
        toast: toast,
        item: item,
        onOpenPage: (pid) => openPage(pid),
      ),
      onEnrollSrs: (entryId) => _enrollSrs(controller, toast, entryId),
    );
  }
}

class _WorkspaceTopBar extends StatelessWidget {
  const _WorkspaceTopBar({
    required this.contextLabel,
    required this.searchExpanded,
    required this.onOpenTree,
    required this.onToggleSearch,
    required this.onCreateNew,
  });

  final String contextLabel;
  final bool searchExpanded;
  final VoidCallback onOpenTree;
  final VoidCallback onToggleSearch;
  final VoidCallback onCreateNew;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space2,
        AppSpacing.space4,
        AppSpacing.space2,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    key: const ValueKey<String>(
                      'notebook_v3_open_tree_button',
                    ),
                    style: notebookCompactOutlinedStyle(minHeight: 38),
                    onPressed: onOpenTree,
                    icon: const Icon(Icons.account_tree_outlined, size: 17),
                    label: const Text(
                      'Cây sổ tay',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              IconButton(
                key: const ValueKey<String>(
                  'notebook_v3_toggle_search_button',
                ),
                tooltip: 'Tìm kiếm',
                visualDensity: VisualDensity.compact,
                onPressed: onToggleSearch,
                icon: Icon(
                  searchExpanded ? Icons.search_off_rounded : Icons.search_rounded,
                  color: searchExpanded
                      ? AppColors.brandPrimary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.space1),
              FilledButton.icon(
                key: const ValueKey<String>('notebook_v3_create_button'),
                style: notebookCompactPrimaryStyle(minHeight: 38),
                onPressed: onCreateNew,
                icon: const Icon(Icons.add, size: 17),
                label: const Text(
                  'Tạo mới',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space1),
          Text(
            contextLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStripBar extends StatelessWidget {
  const _QuickStripBar({
    required this.state,
    required this.inTreeWorkspace,
    required this.onSelectWorkspace,
    required this.onSelectFavorites,
    required this.onSelectAllSaved,
    required this.onQuickSave,
  });

  final NotebookV3State state;
  final bool inTreeWorkspace;
  final VoidCallback onSelectWorkspace;
  final VoidCallback onSelectFavorites;
  final VoidCallback onSelectAllSaved;
  final VoidCallback onQuickSave;

  @override
  Widget build(BuildContext context) {
    final favCount = state.tree.stats.favoritePagesCount;
    final savedCount = state.tree.stats.totalSavedItems;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space2,
        AppSpacing.space4,
        AppSpacing.space1,
      ),
      child: Row(
        children: [
          ChoiceChip(
            key: const ValueKey<String>('notebook_v3_tab_workspace'),
            selected: inTreeWorkspace && state.searchQuery.isEmpty,
            label: Text(context.l10n.notebookV3WorkspaceTab),
            onSelected: (_) => onSelectWorkspace(),
          ),
          const SizedBox(width: AppSpacing.space2),
          ChoiceChip(
            key: const ValueKey<String>('notebook_v3_tab_favorites'),
            selected:
                state.selection.view == NotebookV3ViewKind.favorites &&
                state.searchQuery.isEmpty,
            label: Text(
              favCount > 0
                  ? '${context.l10n.notebookV3FavoritesTab} ($favCount)'
                  : context.l10n.notebookV3FavoritesTab,
            ),
            onSelected: (_) => onSelectFavorites(),
          ),
          const SizedBox(width: AppSpacing.space2),
          ChoiceChip(
            key: const ValueKey<String>('notebook_v3_tab_saved'),
            selected:
                state.selection.view == NotebookV3ViewKind.allItems &&
                state.searchQuery.isEmpty,
            label: Text(
              savedCount > 0
                  ? '${context.l10n.notebookV3SavedTab} ($savedCount)'
                  : context.l10n.notebookV3SavedTab,
            ),
            onSelected: (_) => onSelectAllSaved(),
          ),
          const SizedBox(width: AppSpacing.space2),
          ActionChip(
            key: const ValueKey<String>('notebook_v3_quick_save_button'),
            avatar: const Icon(
              Icons.bolt_rounded,
              size: 16,
              color: AppColors.brandPrimary,
            ),
            label: Text(context.l10n.notebookV3QuickSave),
            onPressed: onQuickSave,
          ),
        ],
      ),
    );
  }
}

class _ActivePageEditorPane extends StatefulWidget {
  const _ActivePageEditorPane({
    required this.page,
    required this.isMutating,
    required this.hasRevisionConflict,
    required this.onReloadLatest,
    required this.onSelectFolder,
    required this.onSelectFile,
    required this.onSaveDocument,
    required this.onToggleFavorite,
    required this.onRenameMovePage,
    required this.onDeletePage,
    required this.onAddSavedItem,
    required this.onOpenItemDetail,
    required this.onEnrollSrs,
    super.key,
  });

  final NotebookPageDetail page;
  final bool isMutating;
  final bool hasRevisionConflict;
  final VoidCallback onReloadLatest;
  final ValueChanged<int> onSelectFolder;
  final ValueChanged<int> onSelectFile;
  final Future<bool> Function(String title, String contentJson) onSaveDocument;
  final VoidCallback onToggleFavorite;
  final VoidCallback onRenameMovePage;
  final VoidCallback onDeletePage;
  final VoidCallback onAddSavedItem;
  final ValueChanged<NotebookSavedItem> onOpenItemDetail;
  final ValueChanged<int> onEnrollSrs;

  @override
  State<_ActivePageEditorPane> createState() => _ActivePageEditorPaneState();
}

class _ActivePageEditorPaneState extends State<_ActivePageEditorPane> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  bool _previewMode = false;
  bool _savedItemsExpanded = true;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.page.title);
    _bodyController = TextEditingController(
      text: NotebookContentDocument.extractPlainText(widget.page),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _insertLinePrefix(String prefix) {
    final text = _bodyController.text;
    final insertion = text.isEmpty || text.endsWith('\n')
        ? prefix
        : '\n$prefix';
    _bodyController.text = '$text$insertion';
    _bodyController.selection = TextSelection.collapsed(
      offset: _bodyController.text.length,
    );
    setState(() => _dirty = true);
  }

  Future<void> _saveCurrent() async {
    if (_saving || _titleController.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final docJson = NotebookContentDocument.encodeParagraphs(
      _bodyController.text,
    );
    final ok = await widget.onSaveDocument(_titleController.text.trim(), docJson);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) _dirty = false;
    });
  }

  Future<void> _toggleChecklistBlock(
    NotebookRichDocument doc,
    int blockIndex,
  ) async {
    final updatedBlocks = List<NotebookRichBlock>.of(doc.blocks);
    final target = updatedBlocks[blockIndex];
    updatedBlocks[blockIndex] = target.copyWith(checked: !target.checked);
    final nextDoc = NotebookRichDocument(blocks: updatedBlocks);
    final nextText = NotebookContentDocument.documentToEditableText(nextDoc);
    _bodyController.text = nextText;
    setState(() => _saving = true);
    final ok = await widget.onSaveDocument(
      _titleController.text.trim().isNotEmpty
          ? _titleController.text.trim()
          : widget.page.title,
      NotebookContentDocument.encodeDocument(nextDoc),
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) _dirty = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final parsedDoc = NotebookContentDocument.parseDocument(
      _dirty
          ? NotebookContentDocument.encodeParagraphs(_bodyController.text)
          : widget.page.contentJson,
      fallbackPlainText: _bodyController.text,
    );
    final checklist = NotebookContentDocument.countChecklist(parsedDoc);

    return Column(
      children: [
        if (widget.hasRevisionConflict)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space4,
              AppSpacing.space1,
            ),
            child: RikiCard(
              borderColor: AppColors.warningBorder,
              backgroundColor: AppColors.warningBackground,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Trang này vừa được cập nhật từ nơi khác. Tải bản mới nhất để tránh ghi đè.',
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  OutlinedButton(
                    key: const ValueKey<String>(
                      'notebook_v3_reload_conflict_btn',
                    ),
                    style: notebookCompactOutlinedStyle(minHeight: 36),
                    onPressed: widget.onReloadLatest,
                    child: const Text('Tải bản mới nhất'),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: ListView(
            key: const ValueKey<String>('notebook_v3_tree_view'),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space3,
              AppSpacing.space4,
              AppSpacing.space8,
            ),
            children: [
              RikiCard(
          borderColor: AppColors.cardBorderMuted,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space1,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.page.folderId != null)
                        InkWell(
                          onTap: () =>
                              widget.onSelectFolder(widget.page.folderId!),
                          child: Text(
                            widget.page.folderName,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else
                        Text(
                          widget.page.folderName,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      Text(
                        ' › ',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      InkWell(
                        onTap: () => widget.onSelectFile(widget.page.fileId),
                        child: Text(
                          widget.page.fileName,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.brandStrong,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RikiStatusBadge(
                        label: _saving
                            ? 'Đang lưu…'
                            : (_dirty ? 'Chưa lưu…' : 'Đã lưu'),
                        tone: _saving
                            ? RikiStatusTone.info
                            : (_dirty
                                  ? RikiStatusTone.warning
                                  : RikiStatusTone.success),
                      ),
                      if (checklist.total > 0) ...[
                        const SizedBox(width: AppSpacing.space1),
                        RikiStatusBadge(
                          label: '${checklist.completed}/${checklist.total}',
                          tone: checklist.completed == checklist.total
                              ? RikiStatusTone.success
                              : RikiStatusTone.brand,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey<String>(
                        'notebook_v3_page_title_field',
                      ),
                      controller: _titleController,
                      maxLength: 200,
                      style: AppTypography.sectionTitle,
                      onChanged: (_) => setState(() => _dirty = true),
                      decoration: const InputDecoration(
                        hintText: 'Tiêu đề trang…',
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space1),
                  IconButton(
                    key: const ValueKey<String>(
                      'notebook_v3_page_favorite_btn',
                    ),
                    tooltip: widget.page.isFavorite
                        ? 'Bỏ yêu thích'
                        : 'Đánh dấu yêu thích',
                    onPressed: widget.onToggleFavorite,
                    icon: Icon(
                      widget.page.isFavorite
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: widget.page.isFavorite
                          ? AppColors.warningAccent
                          : AppColors.textMuted,
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Tùy chọn trang',
                    icon: const Icon(Icons.more_horiz),
                    onSelected: (action) {
                      if (action == 'save') unawaited(_saveCurrent());
                      if (action == 'rename') widget.onRenameMovePage();
                      if (action == 'delete') widget.onDeletePage();
                    },
                    itemBuilder: (_) => const <PopupMenuEntry<String>>[
                      PopupMenuItem(value: 'save', child: Text('Lưu ngay')),
                      PopupMenuItem(
                        value: 'rename',
                        child: Text('Đổi tên / Di chuyển trang'),
                      ),
                      PopupMenuItem(value: 'delete', child: Text('Xóa trang')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              Row(
                children: [
                  ChoiceChip(
                    key: const ValueKey<String>('notebook_v3_mode_write'),
                    selected: !_previewMode,
                    label: const Text('Soạn'),
                    onSelected: (_) => setState(() => _previewMode = false),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  ChoiceChip(
                    key: const ValueKey<String>('notebook_v3_mode_preview'),
                    selected: _previewMode,
                    label: const Text('Xem'),
                    onSelected: (_) => setState(() => _previewMode = true),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              if (_previewMode)
                _RichDocumentPreview(
                  document: parsedDoc,
                  onToggleChecklist: (idx) =>
                      unawaited(_toggleChecklistBlock(parsedDoc, idx)),
                )
              else ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ActionChip(
                        label: const Text('Tiêu đề'),
                        onPressed: () => _insertLinePrefix('## '),
                      ),
                      const SizedBox(width: AppSpacing.space1),
                      ActionChip(
                        label: const Text('Việc cần làm'),
                        onPressed: () => _insertLinePrefix('- [ ] '),
                      ),
                      const SizedBox(width: AppSpacing.space1),
                      ActionChip(
                        label: const Text('Danh sách'),
                        onPressed: () => _insertLinePrefix('- '),
                      ),
                      const SizedBox(width: AppSpacing.space1),
                      ActionChip(
                        label: const Text('Trích dẫn'),
                        onPressed: () => _insertLinePrefix('> '),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space2),
                TextField(
                  key: const ValueKey<String>('notebook_v3_page_body_field'),
                  controller: _bodyController,
                  minLines: 6,
                  maxLines: 14,
                  onChanged: (_) => setState(() => _dirty = true),
                  decoration: const InputDecoration(
                    hintText:
                        'Nhập ghi chú, tiêu đề (## ...) hoặc việc cần làm (- [ ] ...)',
                  ),
                ),
                const SizedBox(height: AppSpacing.space3),
                RikiPrimaryButton(
                  key: const ValueKey<String>('notebook_v3_page_save_button'),
                  label: context.l10n.saveChanges,
                  isLoading: _saving || widget.isMutating,
                  onPressed: _saveCurrent,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        RikiCard(
          borderColor: AppColors.cardBorderMuted,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(
                        () => _savedItemsExpanded = !_savedItemsExpanded,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _savedItemsExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.space1),
                          Flexible(
                            child: Text(
                              'Mục đã lưu (${widget.page.savedItems.length})',
                              style: AppTypography.cardTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey<String>('notebook_v3_page_add_item_btn'),
                    style: notebookCompactOutlinedStyle(minHeight: 36),
                    onPressed: widget.onAddSavedItem,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Thêm mục'),
                  ),
                ],
              ),
              if (_savedItemsExpanded) ...[
                const SizedBox(height: AppSpacing.space3),
                if (widget.page.savedItems.isEmpty)
                  const Text(
                    'Trang này chưa có mục đã lưu nào. Bấm "+ Thêm mục" để lưu từ vựng, Kanji, ngữ pháp hoặc ghi chú.',
                    style: AppTypography.bodySmall,
                  )
                else
                  for (final item in widget.page.savedItems) ...[
                    _SavedItemCard(
                      item: item,
                      onOpenDetail: () => widget.onOpenItemDetail(item),
                      onEnrollSrs: () => widget.onEnrollSrs(item.noteEntryId),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                  ],
              ],
            ],
          ),
        ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RichDocumentPreview extends StatelessWidget {
  const _RichDocumentPreview({
    required this.document,
    required this.onToggleChecklist,
  });

  final NotebookRichDocument document;
  final ValueChanged<int> onToggleChecklist;

  @override
  Widget build(BuildContext context) {
    if (document.blocks.isEmpty ||
        document.blocks.every((b) => b.plainText.trim().isEmpty)) {
      return RikiCard(
        backgroundColor: AppColors.surfaceMuted,
        child: const Text(
          'Trang chưa có nội dung. Chuyển sang chế độ "Soạn" để bắt đầu ghi chú.',
          style: AppTypography.bodySmall,
        ),
      );
    }

    var orderedIndex = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < document.blocks.length; i++)
          Builder(
            builder: (context) {
              final block = document.blocks[i];
              if (block.type == 'ordered_item') {
                orderedIndex += 1;
              } else {
                orderedIndex = 0;
              }

              if (block.type == 'checklist_item') {
                return Material(
                  type: MaterialType.transparency,
                  child: CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: block.checked,
                    onChanged: (_) => onToggleChecklist(i),
                    title: _buildRunsText(
                      block.runs,
                      baseStyle: AppTypography.body.copyWith(
                        decoration: block.checked
                            ? TextDecoration.lineThrough
                            : null,
                        color: block.checked
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              }

              if (block.type == 'heading') {
                final style = switch (block.level) {
                  1 => AppTypography.pageTitle,
                  2 => AppTypography.sectionTitle,
                  _ => AppTypography.cardTitle,
                };
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                  child: _buildRunsText(block.runs, baseStyle: style),
                );
              }

              if (block.type == 'quote') {
                return Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.space2),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space3,
                    AppSpacing.space2,
                    AppSpacing.space2,
                    AppSpacing.space2,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceMuted,
                    border: Border(
                      left: BorderSide(color: AppColors.brandPrimary, width: 3),
                    ),
                  ),
                  child: _buildRunsText(
                    block.runs,
                    baseStyle: AppTypography.body.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                );
              }

              if (block.type == 'bullet_item' || block.type == 'ordered_item') {
                final prefix =
                    block.type == 'bullet_item' ? '• ' : '$orderedIndex. ';
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space1),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(prefix, style: AppTypography.body),
                      Expanded(
                        child: _buildRunsText(
                          block.runs,
                          baseStyle: AppTypography.body,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (block.plainText.isEmpty) {
                return const SizedBox(height: AppSpacing.space2);
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                child: _buildRunsText(block.runs, baseStyle: AppTypography.body),
              );
            },
          ),
      ],
    );
  }

  Widget _buildRunsText(
    List<NotebookRichRun> runs, {
    required TextStyle baseStyle,
  }) {
    if (runs.isEmpty) {
      return Text('', style: baseStyle);
    }
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          for (final run in runs)
            TextSpan(
              text: run.text,
              style: baseStyle.copyWith(
                fontWeight: run.bold ? FontWeight.w700 : baseStyle.fontWeight,
                fontStyle:
                    run.italic ? FontStyle.italic : baseStyle.fontStyle,
                backgroundColor: resolveNotebookHighlightStyle(
                  run.highlight,
                )?.bg,
              ),
            ),
        ],
      ),
    );
  }
}

class _FolderContextView extends StatelessWidget {
  const _FolderContextView({
    required this.folder,
    required this.onSelectFile,
    required this.onCreateFile,
    required this.onRenameFolder,
    required this.onDeleteFolder,
    required this.onRenameMoveFile,
    required this.onDeleteFile,
  });

  final NotebookFolderTree folder;
  final ValueChanged<int> onSelectFile;
  final VoidCallback onCreateFile;
  final VoidCallback onRenameFolder;
  final VoidCallback onDeleteFolder;
  final ValueChanged<NotebookFileTree> onRenameMoveFile;
  final ValueChanged<NotebookFileTree> onDeleteFile;

  @override
  Widget build(BuildContext context) {
    final fileCount =
        folder.fileCount > 0 ? folder.fileCount : folder.files.length;
    return ListView(
      key: ValueKey<String>('notebook_v3_folder_view_${folder.id}'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space3,
        AppSpacing.space4,
        AppSpacing.space8,
      ),
      children: [
        RikiCard(
          borderColor: AppColors.cardBorderMuted,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.brandTint,
                      borderRadius: BorderRadius.circular(AppRadius.compact),
                      border: Border.all(color: AppColors.brandBorder),
                    ),
                    child: const Icon(
                      Icons.folder_open_outlined,
                      color: AppColors.brandPrimaryPressed,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(folder.name, style: AppTypography.sectionTitle),
                        Text(
                          '$fileCount tệp · ${folder.pageCount} trang · ${folder.savedItemCount} mục',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  OutlinedButton.icon(
                    style: notebookCompactOutlinedStyle(minHeight: 38),
                    onPressed: onRenameFolder,
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Đổi tên'),
                  ),
                  OutlinedButton.icon(
                    style: notebookCompactOutlinedStyle(
                      minHeight: 38,
                      foregroundColor: AppColors.errorText,
                      borderColor: AppColors.errorBorder,
                    ),
                    onPressed: onDeleteFolder,
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Xóa'),
                  ),
                  FilledButton.icon(
                    style: notebookCompactPrimaryStyle(minHeight: 38),
                    onPressed: onCreateFile,
                    icon: const Icon(Icons.note_add_outlined, size: 16),
                    label: const Text('Tạo tệp'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        if (folder.files.isEmpty)
          RikiEmptyState(
            icon: Icons.description_outlined,
            title: 'Thư mục này chưa có tệp ghi chú',
            message:
                'Mỗi tệp ghi chú chứa các trang học tập theo chủ đề hoặc giáo trình của bạn.',
            actionLabel: 'Tạo tệp đầu tiên',
            onAction: onCreateFile,
            compact: true,
          )
        else
          for (final file in folder.files) ...[
            RikiCard(
              borderColor: AppColors.cardBorderMuted,
              onTap: () => onSelectFile(file.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        size: 20,
                        color: AppColors.brandPrimaryPressed,
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Expanded(
                        child: Text(file.name, style: AppTypography.cardTitle),
                      ),
                      IconButton(
                        tooltip: 'Đổi tên / Di chuyển',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onRenameMoveFile(file),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                      ),
                      IconButton(
                        tooltip: 'Xóa tệp',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onDeleteFile(file),
                        icon: const Icon(Icons.delete_outline, size: 18),
                      ),
                    ],
                  ),
                  if ((file.description ?? '').isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      file.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    '${file.pageCount > 0 ? file.pageCount : file.pages.length} trang · ${file.savedItemCount} mục',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
      ],
    );
  }
}

class _FileContextView extends StatelessWidget {
  const _FileContextView({
    required this.file,
    required this.onSelectFolder,
    required this.onSelectPage,
    required this.onCreatePage,
    required this.onRenameMoveFile,
    required this.onDeleteFile,
    required this.onTogglePageFavorite,
    required this.onDeletePage,
  });

  final NotebookFileTree file;
  final ValueChanged<int> onSelectFolder;
  final ValueChanged<int> onSelectPage;
  final VoidCallback onCreatePage;
  final VoidCallback onRenameMoveFile;
  final VoidCallback onDeleteFile;
  final void Function(int pageId, bool next) onTogglePageFavorite;
  final ValueChanged<NotebookPageSummary> onDeletePage;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: ValueKey<String>('notebook_v3_file_view_${file.id}'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space3,
        AppSpacing.space4,
        AppSpacing.space8,
      ),
      children: [
        RikiCard(
          borderColor: AppColors.cardBorderMuted,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (file.folderName.isNotEmpty)
                InkWell(
                  onTap: file.folderId != null
                      ? () => onSelectFolder(file.folderId!)
                      : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.folder_outlined,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: AppSpacing.space1),
                      Text(
                        '${file.folderName} / Tệp ghi chú',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.space1),
              Text(file.name, style: AppTypography.sectionTitle),
              Text(
                '${file.pages.length} trang · ${file.savedItemCount} mục đã lưu',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  OutlinedButton.icon(
                    style: notebookCompactOutlinedStyle(minHeight: 38),
                    onPressed: onRenameMoveFile,
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Đổi tên / Di chuyển'),
                  ),
                  OutlinedButton.icon(
                    style: notebookCompactOutlinedStyle(
                      minHeight: 38,
                      foregroundColor: AppColors.errorText,
                      borderColor: AppColors.errorBorder,
                    ),
                    onPressed: onDeleteFile,
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Xóa tệp'),
                  ),
                  FilledButton.icon(
                    style: notebookCompactPrimaryStyle(minHeight: 38),
                    onPressed: onCreatePage,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Tạo trang'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        if (file.pages.isEmpty)
          RikiEmptyState(
            icon: Icons.article_outlined,
            title: 'Tệp ghi chú này chưa có trang nào',
            message:
                'Hãy tạo trang đầu tiên để bắt đầu viết ghi chú và lưu từ vựng.',
            actionLabel: 'Tạo trang đầu tiên',
            onAction: onCreatePage,
            compact: true,
          )
        else
          for (final page in file.pages) ...[
            RikiCard(
              key: ValueKey<String>('notebook_v3_page_${page.id}'),
              borderColor: AppColors.cardBorderMuted,
              onTap: () => onSelectPage(page.id),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.edit_note_rounded,
                      color: AppColors.brandPrimaryPressed,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(page.title, style: AppTypography.cardTitle),
                        const SizedBox(height: 2),
                        Text(
                          page.excerpt.isNotEmpty
                              ? page.excerpt
                              : 'Trang trống — bấm để bắt đầu soạn thảo.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Wrap(
                          spacing: AppSpacing.space2,
                          runSpacing: AppSpacing.space1,
                          children: [
                            Text(
                              '${page.savedItemCount} mục đã lưu',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                            if (page.checklistTotalCount > 0)
                              RikiStatusBadge(
                                label:
                                    '${page.checklistCompletedCount}/${page.checklistTotalCount}',
                                tone: RikiStatusTone.brand,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: page.isFavorite
                        ? 'Bỏ yêu thích'
                        : 'Đánh dấu yêu thích',
                    onPressed: () =>
                        onTogglePageFavorite(page.id, !page.isFavorite),
                    icon: Icon(
                      page.isFavorite
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: page.isFavorite
                          ? AppColors.warningAccent
                          : AppColors.textMuted,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Xóa trang',
                    onPressed: () => onDeletePage(page),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
      ],
    );
  }
}

class _FavoritePagesView extends StatelessWidget {
  const _FavoritePagesView({
    required this.pages,
    required this.onSelectPage,
    required this.onRemoveFavorite,
  });

  final List<NotebookPageSummary> pages;
  final ValueChanged<int> onSelectPage;
  final ValueChanged<int> onRemoveFavorite;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey<String>('notebook_v3_favorites_view'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space3,
        AppSpacing.space4,
        AppSpacing.space8,
      ),
      children: [
        RikiCard(
          borderColor: AppColors.cardBorderMuted,
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.warningBackground,
                  borderRadius: BorderRadius.circular(AppRadius.compact),
                  border: Border.all(color: AppColors.warningBorder),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: AppColors.warningAccent,
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.notebookV3FavoritesTab,
                      style: AppTypography.cardTitle,
                    ),
                    const Text(
                      'Mở nhanh các trang ghi chú đã gắn sao.',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        if (pages.isEmpty)
          RikiEmptyState(
            key: const ValueKey<String>('notebook_v3_favorites_empty'),
            icon: Icons.star_border_rounded,
            title: 'Chưa có trang yêu thích nào',
            message:
                'Nhấn biểu tượng ngôi sao ở đầu trang ghi chú để ghim trang quan trọng tại đây.',
            compact: true,
          )
        else
          for (final page in pages) ...[
            RikiCard(
              borderColor: AppColors.cardBorderMuted,
              onTap: () => onSelectPage(page.id),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${page.folderName} › ${page.fileName}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(page.title, style: AppTypography.cardTitle),
                        if (page.excerpt.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            page.excerpt,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bỏ khỏi yêu thích',
                    onPressed: () => onRemoveFavorite(page.id),
                    icon: const Icon(
                      Icons.star_rounded,
                      color: AppColors.warningAccent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
      ],
    );
  }
}

class _AllSavedItemsView extends StatefulWidget {
  const _AllSavedItemsView({
    required this.state,
    required this.onAddItem,
    required this.onCreateStarter,
    required this.onSearchChanged,
    required this.onKindChanged,
    required this.onSortChanged,
    required this.onPageChanged,
    required this.onSelectPage,
    required this.onOpenItemDetail,
    required this.onEnrollSrs,
  });

  final NotebookV3State state;
  final VoidCallback onAddItem;
  final VoidCallback onCreateStarter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onKindChanged;
  final ValueChanged<String> onSortChanged;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onSelectPage;
  final ValueChanged<NotebookSavedItem> onOpenItemDetail;
  final ValueChanged<int> onEnrollSrs;

  @override
  State<_AllSavedItemsView> createState() => _AllSavedItemsViewState();
}

class _AllSavedItemsViewState extends State<_AllSavedItemsView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.state.savedSearchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.state.savedItemsPage;
    final hasAnyNotebook =
        widget.state.tree.folders.isNotEmpty ||
        page.totalCount > 0 ||
        widget.state.savedSearchQuery.isNotEmpty ||
        widget.state.savedKindFilter != 'all';

    return ListView(
      key: const ValueKey<String>('notebook_v3_saved_items_view'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space3,
        AppSpacing.space4,
        AppSpacing.space8,
      ),
      children: [
        if (!hasAnyNotebook) ...[
          RikiEmptyState(
            key: const ValueKey<String>('notebook_v3_welcome_empty'),
            icon: Icons.book_outlined,
            title: 'Bắt đầu cuốn sổ tay đầu tiên của bạn',
            message:
                'Tạo thư mục, tệp ghi chú và trang mới để viết bài học hoặc lưu kiến thức trọng tâm.',
            actionLabel: 'Tạo mới',
            onAction: widget.onCreateStarter,
          ),
        ] else ...[
          RikiCard(
            borderColor: AppColors.cardBorderMuted,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tất cả mục đã lưu',
                            style: AppTypography.sectionTitle,
                          ),
                          Text(
                            'Tổng hợp từ vựng, Hán tự, ngữ pháp và ghi chú từ mọi trang.',
                            style: AppTypography.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    FilledButton.icon(
                      key: const ValueKey<String>(
                        'notebook_v3_all_items_add_btn',
                      ),
                      style: notebookCompactPrimaryStyle(minHeight: 38),
                      onPressed: widget.onAddItem,
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text('Thêm mục'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space3),
                TextField(
                  key: const ValueKey<String>('notebook_v3_saved_search_field'),
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: widget.onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Tìm từ, cách đọc, nghĩa hoặc ghi chú…',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    suffixIcon: _searchController.text.isEmpty &&
                            widget.state.savedSearchQuery.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              widget.onSearchChanged('');
                            },
                            icon: const Icon(Icons.close, size: 18),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
          RikiFilterGrid(
            children: [
              RikiFilterDropdown<String>(
                key: const ValueKey<String>('notebook_v3_kind_filter'),
                label: 'Loại mục',
                value: widget.state.savedKindFilter,
                isActive: widget.state.savedKindFilter != 'all',
                options: [
                  for (final k in notebookContentKinds)
                    RikiFilterOption<String>(
                      key: ValueKey<String>('notebook_v3_kind_${k.id}'),
                      value: k.id,
                      label: k.label,
                    ),
                ],
                onChanged: widget.onKindChanged,
              ),
              RikiFilterDropdown<String>(
                key: const ValueKey<String>('notebook_v3_sort_filter'),
                label: 'Sắp xếp',
                value: widget.state.savedSortBy,
                isActive: widget.state.savedSortBy != 'recent',
                options: const <RikiFilterOption<String>>[
                  RikiFilterOption<String>(
                    key: ValueKey<String>('notebook_v3_sort_recent'),
                    value: 'recent',
                    label: 'Mới cập nhật',
                  ),
                  RikiFilterOption<String>(
                    key: ValueKey<String>('notebook_v3_sort_alpha'),
                    value: 'alpha',
                    label: 'Theo bảng chữ cái',
                  ),
                  RikiFilterOption<String>(
                    key: ValueKey<String>('notebook_v3_sort_srs'),
                    value: 'srs',
                    label: 'Ưu tiên có thẻ SRS',
                  ),
                ],
                onChanged: widget.onSortChanged,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          if (widget.state.isLoadingSavedItems)
            const RikiSectionSkeleton(
              itemCount: 3,
              cardHeight: 84,
              showSearch: false,
              showFilters: false,
            )
          else if (widget.state.savedItemsError != null)
            RikiErrorState(
              title: 'Chưa tải được mục đã lưu',
              message: widget.state.savedItemsError!,
              actionLabel: context.l10n.retry,
              onAction: () => widget.onPageChanged(page.page),
              compact: true,
            )
          else if (page.items.isEmpty)
            RikiEmptyState(
              icon: Icons.bookmark_border_rounded,
              title: widget.state.savedSearchQuery.isNotEmpty ||
                      widget.state.savedKindFilter != 'all'
                  ? 'Không tìm thấy mục nào phù hợp'
                  : 'Chưa có mục đã lưu nào',
              message:
                  'Thêm mục mới ngay trong trang ghi chú hoặc bấm "+ Thêm mục".',
              actionLabel: 'Thêm mục đầu tiên',
              onAction: widget.onAddItem,
              compact: true,
            )
          else ...[
            Column(
              key: const ValueKey<String>('notebook_v3_saved_items_list'),
              children: [
                for (final item in page.items) ...[
                  _SavedItemCard(
                    item: item,
                    showLocationBreadcrumb: true,
                    onOpenPage: item.notebookPageId != null
                        ? () => widget.onSelectPage(item.notebookPageId!)
                        : null,
                    onOpenDetail: () => widget.onOpenItemDetail(item),
                    onEnrollSrs: () => widget.onEnrollSrs(item.noteEntryId),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                ],
              ],
            ),
            if (page.totalPages > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    style: notebookCompactOutlinedStyle(minHeight: 36),
                    onPressed: page.page > 1
                        ? () => widget.onPageChanged(page.page - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left, size: 18),
                    label: const Text('Trước'),
                  ),
                  Text(
                    'Trang ${page.page}/${page.totalPages}',
                    style: AppTypography.bodySmall,
                  ),
                  OutlinedButton.icon(
                    style: notebookCompactOutlinedStyle(minHeight: 36),
                    onPressed: page.page < page.totalPages
                        ? () => widget.onPageChanged(page.page + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right, size: 18),
                    label: const Text('Sau'),
                  ),
                ],
              ),
          ],
        ],
      ],
    );
  }
}

class _GlobalSearchView extends StatelessWidget {
  const _GlobalSearchView({
    required this.result,
    required this.onClear,
    required this.onSelectFolder,
    required this.onSelectFile,
    required this.onSelectPage,
    required this.onOpenItemDetail,
    required this.onEnrollSrs,
  });

  final NotebookSearchResult result;
  final VoidCallback onClear;
  final ValueChanged<int> onSelectFolder;
  final ValueChanged<int> onSelectFile;
  final ValueChanged<int> onSelectPage;
  final ValueChanged<NotebookSavedItem> onOpenItemDetail;
  final ValueChanged<int> onEnrollSrs;

  @override
  Widget build(BuildContext context) {
    final totalHits =
        result.folders.length +
        result.files.length +
        result.pages.length +
        result.savedItems.length;

    return ListView(
      key: const ValueKey<String>('notebook_v3_search_results'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space3,
        AppSpacing.space4,
        AppSpacing.space8,
      ),
      children: [
        RikiCard(
          borderColor: AppColors.cardBorderMuted,
          child: Row(
            children: [
              const Icon(Icons.search, color: AppColors.brandPrimary),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kết quả cho "${result.query}"',
                      style: AppTypography.cardTitle,
                    ),
                    Text(
                      '$totalHits kết quả khớp',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                style: notebookCompactOutlinedStyle(minHeight: 34),
                onPressed: onClear,
                child: const Text('Xóa tìm kiếm'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        if (totalHits == 0)
          RikiEmptyState(
            icon: Icons.search_off_rounded,
            title: 'Không tìm thấy nội dung phù hợp',
            message: 'Thử từ khóa ngắn hơn hoặc tìm bằng tiếng Nhật / nghĩa.',
            actionLabel: 'Quay lại sổ tay',
            onAction: onClear,
            compact: true,
          )
        else ...[
          if (result.pages.isNotEmpty) ...[
            Text(
              'Trang ghi chú (${result.pages.length})',
              style: AppTypography.sectionTitle,
            ),
            const SizedBox(height: AppSpacing.space2),
            for (final p in result.pages) ...[
              RikiCard(
                borderColor: AppColors.cardBorderMuted,
                onTap: () => onSelectPage(p.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${p.folderName} › ${p.fileName}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(p.title, style: AppTypography.cardTitle),
                    if (p.excerpt.isNotEmpty)
                      Text(
                        p.excerpt,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
          ],
          if (result.savedItems.isNotEmpty) ...[
            Text(
              'Mục đã lưu (${result.savedItems.length})',
              style: AppTypography.sectionTitle,
            ),
            const SizedBox(height: AppSpacing.space2),
            for (final item in result.savedItems) ...[
              _SavedItemCard(
                item: item,
                showLocationBreadcrumb: true,
                onOpenDetail: () => onOpenItemDetail(item),
                onEnrollSrs: () => onEnrollSrs(item.noteEntryId),
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
          ],
          if (result.folders.isNotEmpty || result.files.isNotEmpty) ...[
            const Text(
              'Thư mục & Tệp ghi chú',
              style: AppTypography.sectionTitle,
            ),
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                for (final f in result.folders)
                  ActionChip(
                    avatar: const Icon(
                      Icons.folder_outlined,
                      size: 16,
                      color: AppColors.brandPrimaryPressed,
                    ),
                    label: Text(f.name),
                    onPressed: () => onSelectFolder(f.id),
                  ),
                for (final fl in result.files)
                  ActionChip(
                    avatar: const Icon(Icons.description_outlined, size: 16),
                    label: Text(
                      fl.folderName.isNotEmpty
                          ? '${fl.folderName} › ${fl.name}'
                          : fl.name,
                    ),
                    onPressed: () => onSelectFile(fl.id),
                  ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

class _SavedItemCard extends StatelessWidget {
  const _SavedItemCard({
    required this.item,
    required this.onOpenDetail,
    required this.onEnrollSrs,
    this.showLocationBreadcrumb = false,
    this.onOpenPage,
  });

  final NotebookSavedItem item;
  final VoidCallback onOpenDetail;
  final VoidCallback onEnrollSrs;
  final bool showLocationBreadcrumb;
  final VoidCallback? onOpenPage;

  @override
  Widget build(BuildContext context) {
    final highlight = resolveNotebookHighlightStyle(item.highlightColor);

    return RikiCard(
      key: ValueKey<String>('notebook_v3_saved_card_${item.noteEntryId}'),
      borderColor: AppColors.cardBorderMuted,
      onTap: onOpenDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((item.reading ?? '').isNotEmpty)
                      Text(
                        item.reading!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.brandStrong,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(item.term, style: AppTypography.cardTitle),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              if (highlight != null) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: highlight.dot,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space1),
              ],
              RikiStatusBadge(
                label: notebookKindLabel(item.itemKind),
                tone: RikiStatusTone.neutral,
              ),
            ],
          ),
          if (item.meaning.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space1),
            Text(
              item.meaning,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body,
            ),
          ],
          const SizedBox(height: AppSpacing.space2),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space1,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (showLocationBreadcrumb &&
                  (item.fileName.isNotEmpty ||
                      (item.notebookPageTitle ?? '').isNotEmpty))
                InkWell(
                  onTap: onOpenPage,
                  child: Text(
                    [
                      if (item.fileName.isNotEmpty) item.fileName,
                      if ((item.notebookPageTitle ?? '').isNotEmpty)
                        item.notebookPageTitle!,
                    ].join(' › '),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.vocabularyId != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space2,
                        ),
                      ),
                      onPressed: () => context.push(
                        AppRoutes.notebookVocabularyDetail(
                          'remote-${item.vocabularyId}',
                        ),
                      ),
                      child: const Text('Từ điển'),
                    ),
                  if (item.isEnrolledInSrs)
                    RikiStatusBadge(
                      label: context.l10n.srsAddedToReview,
                      tone: RikiStatusTone.success,
                      icon: Icons.check_circle_outline,
                    )
                  else
                    OutlinedButton.icon(
                      key: ValueKey<String>(
                        'notebook_v3_item_srs_${item.noteEntryId}',
                      ),
                      style: notebookCompactOutlinedStyle(minHeight: 34),
                      onPressed: onEnrollSrs,
                      icon: const Icon(Icons.style_outlined, size: 15),
                      label: Text(context.l10n.srsAddToReview),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
