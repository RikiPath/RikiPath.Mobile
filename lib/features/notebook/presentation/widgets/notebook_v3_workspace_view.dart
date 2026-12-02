import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_v3_controller.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';

class NotebookV3WorkspaceView extends ConsumerStatefulWidget {
  const NotebookV3WorkspaceView({required this.collectionsBody, super.key});

  final Widget collectionsBody;

  @override
  ConsumerState<NotebookV3WorkspaceView> createState() =>
      _NotebookV3WorkspaceViewState();
}

class _NotebookV3WorkspaceViewState
    extends ConsumerState<NotebookV3WorkspaceView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(notebookV3ControllerProvider);
    final controller = ref.read(notebookV3ControllerProvider.notifier);

    return asyncState.when(
      loading: () => const RikiSectionSkeleton(
        itemCount: 4,
        cardHeight: 88,
        showSearch: true,
        showFilters: false,
      ),
      error: (error, _) => RikiErrorState(
        title: context.l10n.retry,
        message: error.toString(),
        actionLabel: context.l10n.retry,
        onAction: controller.refresh,
      ),
      data: (state) {
        if (state.activeTab == NotebookV3Tab.collections) {
          return Column(
            children: [
              _V3TabBar(
                activeTab: state.activeTab,
                favoritesCount: state.favorites.length,
                savedCount: state.savedItemsPage.totalCount,
                onSelect: controller.selectTab,
              ),
              Expanded(child: widget.collectionsBody),
            ],
          );
        }

        return Column(
          children: [
            if (state.isMutating)
              RikiProgressIndicator(
                key: const ValueKey<String>('notebook_v3_progress'),
                semanticsLabel: context.l10n.processingSemantics,
              ),
            _V3TabBar(
              activeTab: state.activeTab,
              favoritesCount: state.favorites.length,
              savedCount: state.savedItemsPage.totalCount,
              onSelect: controller.selectTab,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                AppSpacing.space2,
                AppSpacing.space4,
                AppSpacing.space2,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey<String>('notebook_v3_search_field'),
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: controller.search,
                      decoration: InputDecoration(
                        hintText: context.l10n.notebookV3SearchHint,
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                        suffixIcon: _searchController.text.isEmpty &&
                                state.searchQuery.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  unawaited(controller.search(''));
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  FilledButton.icon(
                    key: const ValueKey<String>(
                      'notebook_v3_quick_save_button',
                    ),
                    onPressed: () => _openQuickSaveSheet(context, controller),
                    icon: const Icon(Icons.bolt_rounded, size: 18),
                    label: Text(context.l10n.notebookV3QuickSave),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space3,
                        vertical: AppSpacing.space3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space4,
                  vertical: AppSpacing.space1,
                ),
                child: RikiErrorBanner(message: state.error!),
              ),
            Expanded(
              child: state.searchResult != null
                  ? _SearchResultsView(
                      result: state.searchResult!,
                      onOpenPage: (id) =>
                          _openPageEditor(context, controller, id),
                      onEnrollSrs: (id) =>
                          _enrollSrs(context, controller, id),
                    )
                  : switch (state.activeTab) {
                      NotebookV3Tab.workspace => _WorkspaceTreeView(
                        tree: state.tree,
                        onCreateFolder: () =>
                            _promptNameAndRun(
                              context,
                              title: context.l10n.notebookV3NewFolder,
                              onSubmit: controller.createFolder,
                            ),
                        onCreateFile: (folderId) => _promptNameAndRun(
                          context,
                          title: context.l10n.notebookV3NewFile,
                          onSubmit: (name) =>
                              controller.createFile(folderId, name),
                        ),
                        onCreatePage: (fileId) => _promptNameAndRun(
                          context,
                          title: context.l10n.notebookV3NewPage,
                          onSubmit: (title) async {
                            final created = await controller.createPage(
                              fileId,
                              title,
                            );
                            if (created != null && context.mounted) {
                              await _showPageEditorDialog(
                                context,
                                controller,
                                created,
                              );
                            }
                          },
                        ),
                        onOpenPage: (pageId) =>
                            _openPageEditor(context, controller, pageId),
                        onToggleFavorite: (page) => controller
                            .togglePageFavorite(page.id, !page.isFavorite),
                      ),
                      NotebookV3Tab.favorites => _FavoritesView(
                        pages: state.favorites,
                        onOpenPage: (pageId) =>
                            _openPageEditor(context, controller, pageId),
                        onToggleFavorite: (page) => controller
                            .togglePageFavorite(page.id, !page.isFavorite),
                      ),
                      NotebookV3Tab.saved => _SavedItemsView(
                        page: state.savedItemsPage,
                        selectedKind: state.kindFilter,
                        onSelectKind: controller.filterSavedKind,
                        onEnrollSrs: (id) =>
                            _enrollSrs(context, controller, id),
                      ),
                      NotebookV3Tab.collections => widget.collectionsBody,
                    },
            ),
          ],
        );
      },
    );
  }

  Future<void> _openPageEditor(
    BuildContext context,
    NotebookV3Controller controller,
    int pageId,
  ) async {
    await controller.openPage(pageId);
    final activePage = ref.read(notebookV3ControllerProvider).value?.activePage;
    if (!context.mounted || activePage == null) return;
    await _showPageEditorDialog(context, controller, activePage);
    controller.closePage();
  }

  Future<void> _showPageEditorDialog(
    BuildContext context,
    NotebookV3Controller controller,
    NotebookPageDetail initialPage,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PageEditorSheet(
        page: initialPage,
        onSave: (title, plainText) => controller.savePage(
          pageId: initialPage.id,
          title: title,
          plainText: plainText,
          expectedRevision: initialPage.revision,
        ),
        onToggleFavorite: (next) =>
            controller.togglePageFavorite(initialPage.id, next),
        onEnrollSrs: (entryId) => _enrollSrs(context, controller, entryId),
      ),
    );
  }

  Future<void> _openQuickSaveSheet(
    BuildContext context,
    NotebookV3Controller controller,
  ) async {
    final textController = TextEditingController();
    final readingController = TextEditingController();
    final meaningController = TextEditingController();
    var enrollSrs = false;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space2,
            AppSpacing.space4,
            MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.space4,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.notebookV3QuickSave,
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.space3),
                TextField(
                  key: const ValueKey<String>(
                    'notebook_v3_quick_save_text_field',
                  ),
                  controller: textController,
                  decoration: InputDecoration(
                    labelText: context.l10n.japaneseWordRequiredLabel,
                  ),
                ),
                const SizedBox(height: AppSpacing.space3),
                TextField(
                  controller: readingController,
                  decoration: InputDecoration(labelText: context.l10n.reading),
                ),
                const SizedBox(height: AppSpacing.space3),
                TextField(
                  key: const ValueKey<String>(
                    'notebook_v3_quick_save_meaning_field',
                  ),
                  controller: meaningController,
                  decoration: InputDecoration(labelText: context.l10n.meaning),
                ),
                const SizedBox(height: AppSpacing.space2),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: enrollSrs,
                  onChanged: (v) => setModalState(() => enrollSrs = v),
                  title: Text(context.l10n.srsAddToReview),
                ),
                const SizedBox(height: AppSpacing.space3),
                RikiPrimaryButton(
                  key: const ValueKey<String>(
                    'notebook_v3_quick_save_submit_button',
                  ),
                  label: context.l10n.notebookV3QuickSave,
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (confirmed == true && textController.text.trim().isNotEmpty) {
      final ok = await controller.quickSave(
        text: textController.text,
        reading: readingController.text,
        meaning: meaningController.text,
        enrollSrs: enrollSrs,
      );
      if (ok && context.mounted) {
        ref
            .read(rikiToastServiceProvider.notifier)
            .success(title: context.l10n.wordAddedToNotebook);
      }
    }
    textController.dispose();
    readingController.dispose();
    meaningController.dispose();
  }

  Future<void> _promptNameAndRun(
    BuildContext context, {
    required String title,
    required Future<void> Function(String value) onSubmit,
  }) async {
    final textController = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: InputDecoration(hintText: title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(textController.text.trim()),
            child: Text(context.l10n.saveChanges),
          ),
        ],
      ),
    );
    textController.dispose();
    if (submitted == null || submitted.isEmpty) return;
    await onSubmit(submitted);
  }

  Future<void> _enrollSrs(
    BuildContext context,
    NotebookV3Controller controller,
    int noteEntryId,
  ) async {
    final ok = await controller.enrollSavedItemToSrs(noteEntryId);
    if (ok && context.mounted) {
      ref
          .read(rikiToastServiceProvider.notifier)
          .success(title: context.l10n.srsAddedToReview);
    }
  }
}

class _V3TabBar extends StatelessWidget {
  const _V3TabBar({
    required this.activeTab,
    required this.favoritesCount,
    required this.savedCount,
    required this.onSelect,
  });

  final NotebookV3Tab activeTab;
  final int favoritesCount;
  final int savedCount;
  final ValueChanged<NotebookV3Tab> onSelect;

  @override
  Widget build(BuildContext context) {
    final items = <(NotebookV3Tab, String)>[
      (NotebookV3Tab.workspace, context.l10n.notebookV3WorkspaceTab),
      (
        NotebookV3Tab.favorites,
        favoritesCount > 0
            ? '${context.l10n.notebookV3FavoritesTab} ($favoritesCount)'
            : context.l10n.notebookV3FavoritesTab,
      ),
      (
        NotebookV3Tab.saved,
        savedCount > 0
            ? '${context.l10n.notebookV3SavedTab} ($savedCount)'
            : context.l10n.notebookV3SavedTab,
      ),
      (NotebookV3Tab.collections, context.l10n.notebookV3CollectionsTab),
    ];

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
          for (final entry in items) ...[
            ChoiceChip(
              key: ValueKey<String>('notebook_v3_tab_${entry.$1.name}'),
              selected: activeTab == entry.$1,
              label: Text(entry.$2),
              selectedColor: AppColors.brandTint,
              labelStyle: AppTypography.bodySmall.copyWith(
                color: activeTab == entry.$1
                    ? AppColors.brandStrong
                    : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
              side: BorderSide(
                color: activeTab == entry.$1
                    ? AppColors.brandBorder
                    : AppColors.border,
              ),
              onSelected: (_) => onSelect(entry.$1),
            ),
            const SizedBox(width: AppSpacing.space2),
          ],
        ],
      ),
    );
  }
}

class _WorkspaceTreeView extends StatelessWidget {
  const _WorkspaceTreeView({
    required this.tree,
    required this.onCreateFolder,
    required this.onCreateFile,
    required this.onCreatePage,
    required this.onOpenPage,
    required this.onToggleFavorite,
  });

  final NotebookTree tree;
  final VoidCallback onCreateFolder;
  final ValueChanged<int> onCreateFile;
  final ValueChanged<int> onCreatePage;
  final ValueChanged<int> onOpenPage;
  final ValueChanged<NotebookPageSummary> onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey<String>('notebook_v3_tree_view'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space2,
        AppSpacing.space4,
        AppSpacing.space8,
      ),
      children: [
        RikiCard(
          borderColor: AppColors.brandBorder,
          backgroundColor: AppColors.brandTint.withValues(alpha: 0.4),
          child: Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${tree.stats.totalFolders} thư mục • ${tree.stats.totalFiles} tệp • ${tree.stats.totalPages} trang • ${tree.stats.totalSavedItems} mục',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.brandStrong,
                  fontWeight: FontWeight.w700,
                ),
              ),
              OutlinedButton.icon(
                key: const ValueKey<String>('notebook_v3_new_folder_button'),
                onPressed: onCreateFolder,
                icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                label: Text(context.l10n.notebookV3NewFolder),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        for (final folder in tree.folders) ...[
          RikiCard(
            borderColor: AppColors.cardBorderMuted,
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.folder_outlined,
                      color: AppColors.brandPrimary,
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Expanded(
                      child: Text(folder.name, style: AppTypography.cardTitle),
                    ),
                    IconButton(
                      tooltip: context.l10n.notebookV3NewFile,
                      onPressed: () => onCreateFile(folder.id),
                      icon: const Icon(Icons.note_add_outlined, size: 20),
                    ),
                  ],
                ),
                for (final file in folder.files) ...[
                  const Divider(height: AppSpacing.space3),
                  Row(
                    children: [
                      const SizedBox(width: AppSpacing.space2),
                      const Icon(
                        Icons.description_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Expanded(
                        child: Text(
                          file.name,
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => onCreatePage(file.id),
                        icon: const Icon(Icons.add, size: 16),
                        label: Text(context.l10n.notebookV3NewPage),
                      ),
                    ],
                  ),
                  for (final page in file.pages)
                    Material(
                      type: MaterialType.transparency,
                      child: ListTile(
                        key: ValueKey<String>('notebook_v3_page_${page.id}'),
                        contentPadding: const EdgeInsets.only(
                          left: AppSpacing.space5,
                          right: 0,
                        ),
                        dense: true,
                        leading: const Icon(Icons.article_outlined, size: 18),
                        title: Text(page.title),
                        subtitle: page.excerpt.isNotEmpty
                            ? Text(
                                page.excerpt,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        trailing: IconButton(
                          onPressed: () => onToggleFavorite(page),
                          icon: Icon(
                            page.isFavorite
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: page.isFavorite
                                ? AppColors.warningText
                                : AppColors.textMuted,
                          ),
                        ),
                        onTap: () => onOpenPage(page.id),
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
        ],
      ],
    );
  }
}

class _FavoritesView extends StatelessWidget {
  const _FavoritesView({
    required this.pages,
    required this.onOpenPage,
    required this.onToggleFavorite,
  });

  final List<NotebookPageSummary> pages;
  final ValueChanged<int> onOpenPage;
  final ValueChanged<NotebookPageSummary> onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    if (pages.isEmpty) {
      return Center(
        key: const ValueKey<String>('notebook_v3_favorites_empty'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space6),
          child: RikiEmptyState(
            icon: Icons.star_border_rounded,
            title: context.l10n.notebookV3FavoritesTab,
            message: 'Đánh dấu sao cho trang ghi chú để mở nhanh tại đây.',
            compact: true,
          ),
        ),
      );
    }
    return ListView.separated(
      key: const ValueKey<String>('notebook_v3_favorites_view'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      itemCount: pages.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space3),
      itemBuilder: (context, index) {
        final page = pages[index];
        return RikiCard(
          onTap: () => onOpenPage(page.id),
          child: Material(
            type: MaterialType.transparency,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(page.title, style: AppTypography.cardTitle),
              subtitle: Text('${page.folderName} • ${page.fileName}'),
              trailing: IconButton(
                onPressed: () => onToggleFavorite(page),
                icon: const Icon(
                  Icons.star_rounded,
                  color: AppColors.warningText,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SavedItemsView extends StatelessWidget {
  const _SavedItemsView({
    required this.page,
    required this.selectedKind,
    required this.onSelectKind,
    required this.onEnrollSrs,
  });

  final NotebookSavedItemsPage page;
  final String? selectedKind;
  final ValueChanged<String?> onSelectKind;
  final ValueChanged<int> onEnrollSrs;

  @override
  Widget build(BuildContext context) {
    const kinds = <(String?, String)>[
      (null, 'Tất cả'),
      ('vocabulary', 'Từ vựng'),
      ('kanji', 'Kanji'),
      ('grammar', 'Ngữ pháp'),
      ('highlight', 'Highlight'),
      ('manual', 'Ghi chú'),
    ];
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space4,
            vertical: AppSpacing.space1,
          ),
          child: Row(
            children: [
              for (final k in kinds) ...[
                FilterChip(
                  selected: selectedKind == k.$1,
                  label: Text(k.$2),
                  onSelected: (_) => onSelectKind(k.$1),
                ),
                const SizedBox(width: AppSpacing.space2),
              ],
            ],
          ),
        ),
        Expanded(
          child: page.items.isEmpty
              ? const Center(
                  child: Text('Chưa có mục nào phù hợp.', style: AppTypography.bodySmall),
                )
              : ListView.separated(
                  key: const ValueKey<String>('notebook_v3_saved_items_list'),
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  itemCount: page.items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.space3),
                  itemBuilder: (context, index) => _SavedItemCard(
                    item: page.items[index],
                    onEnrollSrs: () =>
                        onEnrollSrs(page.items[index].noteEntryId),
                  ),
                ),
        ),
      ],
    );
  }
}

class _SearchResultsView extends StatelessWidget {
  const _SearchResultsView({
    required this.result,
    required this.onOpenPage,
    required this.onEnrollSrs,
  });

  final NotebookSearchResult result;
  final ValueChanged<int> onOpenPage;
  final ValueChanged<int> onEnrollSrs;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey<String>('notebook_v3_search_results'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      children: [
        for (final p in result.pages) ...[
          RikiCard(
            onTap: () => onOpenPage(p.id),
            child: Material(
              type: MaterialType.transparency,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.article_outlined),
                title: Text(p.title),
                subtitle: Text('${p.folderName} • ${p.fileName}'),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
        ],
        for (final item in result.savedItems) ...[
          _SavedItemCard(
            item: item,
            onEnrollSrs: () => onEnrollSrs(item.noteEntryId),
          ),
          const SizedBox(height: AppSpacing.space2),
        ],
      ],
    );
  }
}

class _SavedItemCard extends StatelessWidget {
  const _SavedItemCard({required this.item, required this.onEnrollSrs});

  final NotebookSavedItem item;
  final VoidCallback onEnrollSrs;

  @override
  Widget build(BuildContext context) {
    return RikiCard(
      borderColor: AppColors.cardBorderMuted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.reading != null)
                      Text(
                        item.reading!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    Text(item.term, style: AppTypography.cardTitle),
                  ],
                ),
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
                  onPressed: onEnrollSrs,
                  icon: const Icon(Icons.style_outlined, size: 16),
                  label: Text(context.l10n.srsAddToReview),
                ),
            ],
          ),
          if (item.meaning.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space1),
            Text(item.meaning, style: AppTypography.body),
          ],
          if (item.note != null) ...[
            const SizedBox(height: AppSpacing.space1),
            Text(item.note!, style: AppTypography.bodySmall),
          ],
          if (item.notebookPageTitle != null) ...[
            const SizedBox(height: AppSpacing.space2),
            Text(
              item.notebookPageTitle!,
              style: AppTypography.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _PageEditorSheet extends StatefulWidget {
  const _PageEditorSheet({
    required this.page,
    required this.onSave,
    required this.onToggleFavorite,
    required this.onEnrollSrs,
  });

  final NotebookPageDetail page;
  final Future<bool> Function(String title, String plainText) onSave;
  final Future<void> Function(bool isFavorite) onToggleFavorite;
  final Future<void> Function(int entryId) onEnrollSrs;

  @override
  State<_PageEditorSheet> createState() => _PageEditorSheetState();
}

class _PageEditorSheetState extends State<_PageEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late bool _isFavorite;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.page.title);
    _bodyController = TextEditingController(
      text: NotebookContentDocument.extractPlainText(widget.page),
    );
    _isFavorite = widget.page.isFavorite;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space2,
        AppSpacing.space4,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.space4,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${widget.page.folderName} • ${widget.page.fileName}',
                    style: AppTypography.bodySmall,
                  ),
                ),
                IconButton(
                  key: const ValueKey<String>('notebook_v3_page_favorite_btn'),
                  onPressed: () async {
                    final next = !_isFavorite;
                    setState(() => _isFavorite = next);
                    await widget.onToggleFavorite(next);
                  },
                  icon: Icon(
                    _isFavorite
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: _isFavorite
                        ? AppColors.warningText
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
            TextField(
              key: const ValueKey<String>('notebook_v3_page_title_field'),
              controller: _titleController,
              style: AppTypography.sectionTitle,
            ),
            const SizedBox(height: AppSpacing.space3),
            TextField(
              key: const ValueKey<String>('notebook_v3_page_body_field'),
              controller: _bodyController,
              maxLines: 8,
              minLines: 4,
              decoration: const InputDecoration(
                hintText: 'Nhập ghi chú hoặc checklist (- [ ] ...)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            RikiPrimaryButton(
              key: const ValueKey<String>('notebook_v3_page_save_button'),
              label: context.l10n.saveChanges,
              isLoading: _saving,
              onPressed: () async {
                setState(() => _saving = true);
                final ok = await widget.onSave(
                  _titleController.text,
                  _bodyController.text,
                );
                if (!context.mounted) return;
                setState(() => _saving = false);
                if (ok) Navigator.of(context).pop();
              },
            ),
            if (widget.page.savedItems.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space4),
              Text(
                'Mục đã lưu trên trang (${widget.page.savedItems.length})',
                style: AppTypography.cardTitle,
              ),
              const SizedBox(height: AppSpacing.space2),
              for (final item in widget.page.savedItems) ...[
                _SavedItemCard(
                  item: item,
                  onEnrollSrs: () => widget.onEnrollSrs(item.noteEntryId),
                ),
                const SizedBox(height: AppSpacing.space2),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
