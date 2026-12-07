import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_v3_controller.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';
import 'package:rikipath_mobile/features/notebook/presentation/widgets/notebook_v3_modals.dart';

/// [onSelectPage] (tùy chọn) thay việc chọn trang tại chỗ — giao diện điện
/// thoại dùng nó để mở trình soạn toàn màn hình sau khi sheet đã đóng.
Future<void> showNotebookV3NavTreeSheet(
  BuildContext context, {
  ValueChanged<String>? onSubmitSearch,
  ValueChanged<int>? onSelectPage,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.88,
      child: _NotebookV3NavTreeSheet(
        onSubmitSearch: onSubmitSearch,
        onSelectPage: onSelectPage,
      ),
    ),
  );
}

class _NotebookV3NavTreeSheet extends ConsumerStatefulWidget {
  const _NotebookV3NavTreeSheet({this.onSubmitSearch, this.onSelectPage});

  final ValueChanged<String>? onSubmitSearch;
  final ValueChanged<int>? onSelectPage;

  @override
  ConsumerState<_NotebookV3NavTreeSheet> createState() =>
      _NotebookV3NavTreeSheetState();
}

class _NotebookV3NavTreeSheetState
    extends ConsumerState<_NotebookV3NavTreeSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectAndClose(
    NotebookV3Controller controller,
    NotebookV3ViewKind view, {
    int? id,
  }) {
    Navigator.of(context).pop();
    final onSelectPage = widget.onSelectPage;
    if (view == NotebookV3ViewKind.page && id != null && onSelectPage != null) {
      onSelectPage(id);
      return;
    }
    unawaited(controller.selectView(view, id: id));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notebookV3ControllerProvider).value;
    if (state == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final controller = ref.read(notebookV3ControllerProvider.notifier);
    final toast = ref.read(rikiToastServiceProvider.notifier);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            0,
            AppSpacing.space3,
            AppSpacing.space2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Chọn thư mục',
                  style: AppTypography.sectionTitle,
                ),
              ),
              IconButton(
                key: const ValueKey<String>('notebook_v3_tree_new_folder_btn'),
                tooltip: 'Tạo thư mục mới',
                onPressed: () => showNotebookCreateSheet(
                  context,
                  state: state,
                  controller: controller,
                  toast: toast,
                  initialKind: 'folder',
                ),
                icon: const Icon(Icons.create_new_folder_outlined),
              ),
              IconButton(
                tooltip: 'Đóng',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: TextField(
            key: const ValueKey<String>('notebook_v3_tree_search_field'),
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (query) {
              Navigator.of(context).pop();
              widget.onSubmitSearch?.call(query);
              unawaited(controller.search(query));
            },
            decoration: InputDecoration(
              hintText: 'Tìm kiếm trong sổ tay…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Tìm kiếm',
                onPressed: () {
                  final query = _searchController.text;
                  Navigator.of(context).pop();
                  widget.onSubmitSearch?.call(query);
                  unawaited(controller.search(query));
                },
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: Column(
            children: [
              _SmartViewTile(
                key: const ValueKey<String>('notebook_v3_tree_all_items'),
                icon: Icons.bookmark_outline_rounded,
                iconColor: AppColors.brandStrong,
                label: 'Tất cả mục đã lưu',
                count: state.tree.stats.totalSavedItems,
                selected: state.selection.view == NotebookV3ViewKind.allItems,
                onTap: () =>
                    _selectAndClose(controller, NotebookV3ViewKind.allItems),
              ),
              const SizedBox(height: AppSpacing.space1),
              _SmartViewTile(
                key: const ValueKey<String>('notebook_v3_tree_favorites'),
                icon: Icons.star_rounded,
                iconColor: AppColors.warningAccent,
                label: 'Trang yêu thích',
                count: state.tree.stats.favoritePagesCount,
                selected: state.selection.view == NotebookV3ViewKind.favorites,
                onTap: () =>
                    _selectAndClose(controller, NotebookV3ViewKind.favorites),
              ),
            ],
          ),
        ),
        const Divider(height: AppSpacing.space4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'THƯ MỤC & GHI CHÚ',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => showNotebookCreateSheet(
                  context,
                  state: state,
                  controller: controller,
                  toast: toast,
                  initialKind: 'folder',
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Thư mục'),
              ),
            ],
          ),
        ),
        Expanded(
          child: state.tree.folders.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space5),
                    child: RikiCard(
                      borderColor: AppColors.border,
                      backgroundColor: AppColors.surfaceMuted,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Chưa có thư mục nào.',
                            style: AppTypography.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.space3),
                          OutlinedButton.icon(
                            style: notebookCompactOutlinedStyle(),
                            onPressed: () => showNotebookCreateSheet(
                              context,
                              state: state,
                              controller: controller,
                              toast: toast,
                              initialKind: 'folder',
                            ),
                            icon: const Icon(
                              Icons.create_new_folder_outlined,
                              size: 18,
                            ),
                            label: const Text('Tạo thư mục'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space3,
                    AppSpacing.space1,
                    AppSpacing.space3,
                    AppSpacing.space6,
                  ),
                  children: [
                    for (final folder in state.tree.folders)
                      _FolderTreeSection(
                        folder: folder,
                        state: state,
                        onToggleFolder: () =>
                            controller.toggleFolderExpanded(folder.id),
                        onSelectFolder: () => _selectAndClose(
                          controller,
                          NotebookV3ViewKind.folder,
                          id: folder.id,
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
                        onToggleFile: controller.toggleFileExpanded,
                        onSelectFile: (fileId) => _selectAndClose(
                          controller,
                          NotebookV3ViewKind.file,
                          id: fileId,
                        ),
                        onCreatePage: (fileId) => showNotebookCreateSheet(
                          context,
                          state: state,
                          controller: controller,
                          toast: toast,
                          initialKind: 'page',
                          initialFolderId: folder.id,
                          initialFileId: fileId,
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
                        onSelectPage: (pageId) => _selectAndClose(
                          controller,
                          NotebookV3ViewKind.page,
                          id: pageId,
                        ),
                        onRenameMovePage: (page, fileId) =>
                            showNotebookRenameMoveSheet(
                              context,
                              state: state,
                              controller: controller,
                              toast: toast,
                              kind: 'page',
                              id: page.id,
                              initialName: page.title,
                              initialParentId: fileId,
                              revision: page.revision,
                            ),
                        onDeletePage: (page) => confirmDeleteNotebookPage(
                          context,
                          controller: controller,
                          toast: toast,
                          pageId: page.id,
                          title: page.title,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _SmartViewTile extends StatelessWidget {
  const _SmartViewTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.compact),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space2,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandTint : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.compact),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: AppSpacing.space2),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodySmall.copyWith(
                  color: selected ? AppColors.brandStrong : AppColors.textPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$count',
              style: AppTypography.caption.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FolderTreeSection extends StatelessWidget {
  const _FolderTreeSection({
    required this.folder,
    required this.state,
    required this.onToggleFolder,
    required this.onSelectFolder,
    required this.onCreateFile,
    required this.onRenameFolder,
    required this.onDeleteFolder,
    required this.onToggleFile,
    required this.onSelectFile,
    required this.onCreatePage,
    required this.onRenameMoveFile,
    required this.onDeleteFile,
    required this.onSelectPage,
    required this.onRenameMovePage,
    required this.onDeletePage,
  });

  final NotebookFolderTree folder;
  final NotebookV3State state;
  final VoidCallback onToggleFolder;
  final VoidCallback onSelectFolder;
  final VoidCallback onCreateFile;
  final VoidCallback onRenameFolder;
  final VoidCallback onDeleteFolder;
  final ValueChanged<int> onToggleFile;
  final ValueChanged<int> onSelectFile;
  final ValueChanged<int> onCreatePage;
  final ValueChanged<NotebookFileTree> onRenameMoveFile;
  final ValueChanged<NotebookFileTree> onDeleteFile;
  final ValueChanged<int> onSelectPage;
  final void Function(NotebookPageSummary page, int fileId) onRenameMovePage;
  final ValueChanged<NotebookPageSummary> onDeletePage;

  @override
  Widget build(BuildContext context) {
    final isExpanded = state.isFolderExpanded(folder.id);
    final isSelected =
        state.selection.view == NotebookV3ViewKind.folder &&
        state.selection.id == folder.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brandTint : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.compact),
          ),
          child: Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onToggleFolder,
                icon: Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_down_rounded
                      : Icons.keyboard_arrow_right_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ),
              Expanded(
                child: InkWell(
                  key: ValueKey<String>('notebook_v3_folder_${folder.id}'),
                  onTap: onSelectFolder,
                  borderRadius: BorderRadius.circular(AppRadius.compact),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.space2,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isExpanded
                              ? Icons.folder_open_outlined
                              : Icons.folder_outlined,
                          size: 18,
                          color: AppColors.brandPrimaryPressed,
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Expanded(
                          child: Text(
                            folder.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.brandStrong
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                onSelected: (action) {
                  if (action == 'add_file') onCreateFile();
                  if (action == 'rename') onRenameFolder();
                  if (action == 'delete') onDeleteFolder();
                },
                itemBuilder: (_) => const <PopupMenuEntry<String>>[
                  PopupMenuItem(
                    value: 'add_file',
                    child: Text('Tạo tệp ghi chú'),
                  ),
                  PopupMenuItem(value: 'rename', child: Text('Đổi tên thư mục')),
                  PopupMenuItem(value: 'delete', child: Text('Xóa thư mục')),
                ],
              ),
            ],
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (folder.files.isEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 34),
                      ),
                      onPressed: onCreateFile,
                      icon: const Icon(Icons.add, size: 15),
                      label: const Text('Tạo tệp đầu tiên'),
                    ),
                  ),
                for (final file in folder.files)
                  _FileTreeBranch(
                    file: file,
                    state: state,
                    onToggleFile: () => onToggleFile(file.id),
                    onSelectFile: () => onSelectFile(file.id),
                    onCreatePage: () => onCreatePage(file.id),
                    onRenameMoveFile: () => onRenameMoveFile(file),
                    onDeleteFile: () => onDeleteFile(file),
                    onSelectPage: onSelectPage,
                    onRenameMovePage: (page) =>
                        onRenameMovePage(page, file.id),
                    onDeletePage: onDeletePage,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FileTreeBranch extends StatelessWidget {
  const _FileTreeBranch({
    required this.file,
    required this.state,
    required this.onToggleFile,
    required this.onSelectFile,
    required this.onCreatePage,
    required this.onRenameMoveFile,
    required this.onDeleteFile,
    required this.onSelectPage,
    required this.onRenameMovePage,
    required this.onDeletePage,
  });

  final NotebookFileTree file;
  final NotebookV3State state;
  final VoidCallback onToggleFile;
  final VoidCallback onSelectFile;
  final VoidCallback onCreatePage;
  final VoidCallback onRenameMoveFile;
  final VoidCallback onDeleteFile;
  final ValueChanged<int> onSelectPage;
  final ValueChanged<NotebookPageSummary> onRenameMovePage;
  final ValueChanged<NotebookPageSummary> onDeletePage;

  @override
  Widget build(BuildContext context) {
    final isExpanded = state.isFileExpanded(file.id);
    final isSelected =
        state.selection.view == NotebookV3ViewKind.file &&
        state.selection.id == file.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brandTint : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.compact),
          ),
          child: Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onToggleFile,
                icon: Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_down_rounded
                      : Icons.keyboard_arrow_right_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
              Expanded(
                child: InkWell(
                  key: ValueKey<String>('notebook_v3_file_${file.id}'),
                  onTap: onSelectFile,
                  borderRadius: BorderRadius.circular(AppRadius.compact),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.space2,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.description_outlined,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Expanded(
                          child: Text(
                            file.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.brandStrong
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                onSelected: (action) {
                  if (action == 'add_page') onCreatePage();
                  if (action == 'rename') onRenameMoveFile();
                  if (action == 'delete') onDeleteFile();
                },
                itemBuilder: (_) => const <PopupMenuEntry<String>>[
                  PopupMenuItem(
                    value: 'add_page',
                    child: Text('Tạo trang mới'),
                  ),
                  PopupMenuItem(
                    value: 'rename',
                    child: Text('Đổi tên / Di chuyển'),
                  ),
                  PopupMenuItem(value: 'delete', child: Text('Xóa tệp')),
                ],
              ),
            ],
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.space5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (file.pages.isEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 32),
                      ),
                      onPressed: onCreatePage,
                      icon: const Icon(Icons.add, size: 15),
                      label: const Text('Thêm trang'),
                    ),
                  ),
                for (final page in file.pages)
                  _PageTreeRow(
                    page: page,
                    selected:
                        state.selection.view == NotebookV3ViewKind.page &&
                        state.selection.id == page.id,
                    onTap: () => onSelectPage(page.id),
                    onRename: () => onRenameMovePage(page),
                    onDelete: () => onDeletePage(page),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PageTreeRow extends StatelessWidget {
  const _PageTreeRow({
    required this.page,
    required this.selected,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final NotebookPageSummary page;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: selected ? AppColors.brandTint : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.compact),
        border: selected
            ? const Border(
                left: BorderSide(
                  color: AppColors.brandPrimaryPressed,
                  width: 2.5,
                ),
              )
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: ValueKey<String>('notebook_v3_tree_page_${page.id}'),
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.compact),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space2,
                  vertical: AppSpacing.space2,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_note_rounded,
                      size: 16,
                      color: selected
                          ? AppColors.brandPrimaryPressed
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: AppSpacing.space1),
                    Expanded(
                      child: Text(
                        page.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: selected
                              ? AppColors.brandStrong
                              : AppColors.textSecondary,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (page.isFavorite) ...[
                      const SizedBox(width: AppSpacing.space1),
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.warningAccent,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_horiz,
              size: 16,
              color: AppColors.textMuted,
            ),
            onSelected: (action) {
              if (action == 'rename') onRename();
              if (action == 'delete') onDelete();
            },
            itemBuilder: (_) => const <PopupMenuEntry<String>>[
              PopupMenuItem(value: 'rename', child: Text('Đổi tên')),
              PopupMenuItem(value: 'delete', child: Text('Xóa trang')),
            ],
          ),
        ],
      ),
    );
  }
}
