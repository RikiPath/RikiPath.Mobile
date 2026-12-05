import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_v3_controller.dart';
import 'package:rikipath_mobile/features/notebook/domain/notebook_v3.dart';

typedef NotebookHighlightStyle = ({
  String id,
  String label,
  Color dot,
  Color bg,
  Color border,
});

const List<NotebookHighlightStyle> notebookHighlightStyles =
    <NotebookHighlightStyle>[
      (
        id: 'yellow',
        label: 'Vàng',
        dot: Color(0xFFF6D56D),
        bg: Color(0xFFFFF7DC),
        border: Color(0xFFD4A72C),
      ),
      (
        id: 'mint',
        label: 'Xanh Mint',
        dot: Color(0xFF8EDAC4),
        bg: Color(0xFFE6F8EF),
        border: Color(0xFF3EAB8D),
      ),
      (
        id: 'sakura',
        label: 'Hồng Sakura',
        dot: Color(0xFFF5A9C4),
        bg: Color(0xFFFCE8EF),
        border: Color(0xFFDB6B93),
      ),
    ];

NotebookHighlightStyle? resolveNotebookHighlightStyle(String? colorId) {
  final raw = (colorId ?? '').trim().toLowerCase();
  if (raw.isEmpty) return null;
  final mapped = switch (raw) {
    'amber' => 'yellow',
    'rose' || 'pink' => 'sakura',
    'sky' || 'green' => 'mint',
    _ => raw,
  };
  for (final item in notebookHighlightStyles) {
    if (item.id == mapped) return item;
  }
  return notebookHighlightStyles.first;
}

const List<({String id, String label})> notebookContentKinds =
    <({String id, String label})>[
      (id: 'all', label: 'Tất cả'),
      (id: 'vocabulary', label: 'Từ vựng'),
      (id: 'grammar', label: 'Ngữ pháp'),
      (id: 'kanji', label: 'Hán tự'),
      (id: 'highlight', label: 'Highlight'),
      (id: 'note', label: 'Ghi chú'),
      (id: 'manual', label: 'Tự ghi'),
    ];

String notebookKindLabel(String kind) {
  final clean = kind.trim().toLowerCase();
  for (final k in notebookContentKinds) {
    if (k.id == clean) return k.label;
  }
  return 'Ghi chú';
}

ButtonStyle notebookCompactPrimaryStyle({double minHeight = 40}) =>
    FilledButton.styleFrom(
      minimumSize: Size(0, minHeight),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: AppColors.brandPrimary,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space2,
      ),
    );

ButtonStyle notebookCompactOutlinedStyle({
  double minHeight = 40,
  Color? foregroundColor,
  Color? borderColor,
}) => OutlinedButton.styleFrom(
  minimumSize: Size(0, minHeight),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  backgroundColor: AppColors.surface,
  foregroundColor: foregroundColor ?? AppColors.textPrimary,
  side: BorderSide(color: borderColor ?? AppColors.borderStrong),
  padding: const EdgeInsets.symmetric(
    horizontal: AppSpacing.space3,
    vertical: AppSpacing.space2,
  ),
);

Future<bool> confirmDeleteNotebookFolder(
  BuildContext context, {
  required NotebookV3Controller controller,
  required RikiToastService toast,
  required NotebookFolderTree folder,
}) async {
  final fileCount = folder.fileCount > 0 ? folder.fileCount : folder.files.length;
  final confirmed = await showRikiConfirmationDialog(
    context: context,
    title: 'Xóa thư mục này?',
    message: fileCount > 0
        ? 'Thư mục "${folder.name}" đang chứa $fileCount tệp ghi chú. Toàn bộ tệp và trang bên trong sẽ bị xóa khỏi sổ tay (thẻ SRS vẫn giữ nguyên).'
        : 'Thư mục trống "${folder.name}" sẽ bị xóa khỏi sổ tay cá nhân của bạn.',
    confirmLabel: 'Xóa thư mục',
    cancelLabel: 'Giữ lại',
    icon: Icons.folder_delete_outlined,
    destructive: true,
  );
  if (!confirmed || !context.mounted) return false;
  final ok = await controller.deleteFolder(folder.id, cascade: fileCount > 0);
  if (ok && context.mounted) {
    toast.success(title: 'Đã xóa thư mục');
  }
  return ok;
}

Future<bool> confirmDeleteNotebookFile(
  BuildContext context, {
  required NotebookV3Controller controller,
  required RikiToastService toast,
  required NotebookFileTree file,
}) async {
  final pageCount = file.pageCount > 0 ? file.pageCount : file.pages.length;
  final confirmed = await showRikiConfirmationDialog(
    context: context,
    title: 'Xóa tệp ghi chú này?',
    message: pageCount > 0
        ? 'Tệp "${file.name}" đang có $pageCount trang ghi chú. Thẻ SRS đã tạo vẫn được giữ nguyên.'
        : 'Tệp "${file.name}" sẽ bị xóa khỏi sổ tay cá nhân của bạn.',
    confirmLabel: 'Xóa tệp',
    cancelLabel: 'Giữ lại',
    icon: Icons.delete_sweep_outlined,
    destructive: true,
  );
  if (!confirmed || !context.mounted) return false;
  final ok = await controller.deleteFile(file.id, cascade: pageCount > 0);
  if (ok && context.mounted) {
    toast.success(title: 'Đã xóa tệp ghi chú');
  }
  return ok;
}

Future<bool> confirmDeleteNotebookPage(
  BuildContext context, {
  required NotebookV3Controller controller,
  required RikiToastService toast,
  required int pageId,
  required String title,
}) async {
  final confirmed = await showRikiConfirmationDialog(
    context: context,
    title: 'Xóa trang ghi chú này?',
    message:
        'Trang "$title" và các mục đã lưu trong trang sẽ bị xóa khỏi sổ tay. Các thẻ ôn tập SRS đã tạo vẫn được giữ nguyên.',
    confirmLabel: 'Xóa trang',
    cancelLabel: 'Giữ lại',
    icon: Icons.note_alt_outlined,
    destructive: true,
  );
  if (!confirmed || !context.mounted) return false;
  final ok = await controller.deletePage(pageId);
  if (ok && context.mounted) {
    toast.success(title: 'Đã xóa trang ghi chú');
  }
  return ok;
}

Future<void> showNotebookCreateSheet(
  BuildContext context, {
  required NotebookV3State state,
  required NotebookV3Controller controller,
  required RikiToastService toast,
  String initialKind = 'page',
  int? initialFolderId,
  int? initialFileId,
  int? initialPageId,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _NotebookCreateSheet(
      state: state,
      controller: controller,
      toast: toast,
      initialKind: initialKind,
      initialFolderId: initialFolderId,
      initialFileId: initialFileId,
      initialPageId: initialPageId,
    ),
  );
}

class _NotebookCreateSheet extends StatefulWidget {
  const _NotebookCreateSheet({
    required this.state,
    required this.controller,
    required this.toast,
    required this.initialKind,
    this.initialFolderId,
    this.initialFileId,
    this.initialPageId,
  });

  final NotebookV3State state;
  final NotebookV3Controller controller;
  final RikiToastService toast;
  final String initialKind;
  final int? initialFolderId;
  final int? initialFileId;
  final int? initialPageId;

  @override
  State<_NotebookCreateSheet> createState() => _NotebookCreateSheetState();
}

class _NotebookCreateSheetState extends State<_NotebookCreateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _readingController = TextEditingController();
  final _meaningController = TextEditingController();
  final _noteController = TextEditingController();

  late String _kind;
  int? _folderId;
  int? _fileId;
  int? _pageId;
  String _itemKind = 'vocabulary';
  bool _enrollSrs = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind;
    final folders = widget.state.tree.folders;
    final allFiles = widget.state.allFiles;
    final allPages = widget.state.allPages;

    _folderId =
        widget.initialFolderId ??
        folders.where((f) => f.isDefault).firstOrNull?.id ??
        folders.firstOrNull?.id;
    _fileId =
        widget.initialFileId ??
        allFiles.where((f) => f.isDefault).firstOrNull?.id ??
        allFiles.firstOrNull?.id;
    _pageId =
        widget.initialPageId ??
        allPages.where((p) => p.isDefault).firstOrNull?.id ??
        allPages.firstOrNull?.id;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _readingController.dispose();
    _meaningController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (_kind == 'page' && widget.state.allFiles.isEmpty) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    var ok = false;
    final name = _nameController.text.trim();
    if (_kind == 'folder') {
      ok = await widget.controller.createFolder(name);
      if (ok) widget.toast.success(title: 'Đã tạo thư mục mới');
    } else if (_kind == 'file') {
      ok = await widget.controller.createFile(
        folderId: _folderId,
        name: name,
        description: _descController.text.trim(),
      );
      if (ok) widget.toast.success(title: 'Đã tạo tệp ghi chú mới');
    } else if (_kind == 'page') {
      if (_fileId != null) {
        final created = await widget.controller.createPage(_fileId!, name);
        ok = created != null;
        if (ok) widget.toast.success(title: 'Đã tạo trang ghi chú mới');
      }
    } else {
      final created = await widget.controller.addSavedItem(
        notebookPageId: _pageId,
        word: name,
        reading: _readingController.text.trim(),
        meaning: _meaningController.text.trim(),
        note: _noteController.text.trim(),
        itemKind: _itemKind,
        enrollSrs: _enrollSrs,
      );
      ok = created != null;
      if (ok) {
        widget.toast.success(
          title: _enrollSrs
              ? 'Đã thêm mục vào trang & SRS'
              : 'Đã thêm mục vào trang',
        );
      }
    }

    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final folders = widget.state.tree.folders;
    final allFiles = widget.state.allFiles;
    final allPages = widget.state.allPages;
    final pageBlocked = _kind == 'page' && allFiles.isEmpty;

    final kinds = <(String, String)>[
      ('folder', 'Thư mục'),
      ('file', 'Tệp ghi chú'),
      ('page', 'Trang'),
      ('item', 'Mục đã lưu'),
    ];

    final submitLabel = switch (_kind) {
      'folder' => 'Tạo thư mục',
      'file' => 'Tạo tệp ghi chú',
      'page' => 'Tạo trang',
      _ => 'Thêm mục',
    };

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.space4,
        0,
        AppSpacing.space4,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.space4,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(submitLabel, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.space3),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final k in kinds) ...[
                    ChoiceChip(
                      key: ValueKey<String>('notebook_v3_create_kind_${k.$1}'),
                      selected: _kind == k.$1,
                      label: Text(k.$2),
                      onSelected: _submitting
                          ? null
                          : (_) => setState(() => _kind = k.$1),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            if (_kind == 'file' && folders.isNotEmpty) ...[
              DropdownButtonFormField<int?>(
                isExpanded: true,
                initialValue: folders.any((f) => f.id == _folderId)
                    ? _folderId
                    : folders.first.id,
                decoration: const InputDecoration(labelText: 'Thư mục'),
                items: [
                  for (final f in folders)
                    DropdownMenuItem<int?>(
                      value: f.id,
                      child: Text(f.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: _submitting
                    ? null
                    : (val) => setState(() => _folderId = val),
              ),
              const SizedBox(height: AppSpacing.space3),
            ],
            if (_kind == 'page' && !pageBlocked) ...[
              DropdownButtonFormField<int?>(
                isExpanded: true,
                initialValue: allFiles.any((f) => f.id == _fileId)
                    ? _fileId
                    : allFiles.first.id,
                decoration: const InputDecoration(labelText: 'Tệp ghi chú'),
                items: [
                  for (final f in allFiles)
                    DropdownMenuItem<int?>(
                      value: f.id,
                      child: Text(
                        f.folderName.isNotEmpty
                            ? '${f.folderName} › ${f.name}'
                            : f.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _submitting
                    ? null
                    : (val) => setState(() => _fileId = val),
              ),
              const SizedBox(height: AppSpacing.space3),
            ],
            if (pageBlocked) ...[
              RikiCard(
                borderColor: AppColors.brandBorder,
                backgroundColor: AppColors.brandTint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hãy mở hoặc tạo một tệp ghi chú trước khi thêm trang.',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    OutlinedButton.icon(
                      style: notebookCompactOutlinedStyle(minHeight: 38),
                      onPressed: () => setState(() => _kind = 'file'),
                      icon: const Icon(Icons.note_add_outlined, size: 16),
                      label: const Text('Tạo tệp ghi chú'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space3),
            ],
            if (_kind == 'item' && allPages.isNotEmpty) ...[
              DropdownButtonFormField<int?>(
                isExpanded: true,
                initialValue: allPages.any((p) => p.id == _pageId)
                    ? _pageId
                    : allPages.first.id,
                decoration: const InputDecoration(labelText: 'Trang lưu trữ'),
                items: [
                  for (final p in allPages)
                    DropdownMenuItem<int?>(
                      value: p.id,
                      child: Text(
                        '${p.fileName} › ${p.title}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _submitting
                    ? null
                    : (val) => setState(() => _pageId = val),
              ),
              const SizedBox(height: AppSpacing.space3),
            ],
            if (!pageBlocked) ...[
              TextFormField(
                key: const ValueKey<String>('notebook_v3_create_name_field'),
                controller: _nameController,
                autofocus: true,
                maxLength: _kind == 'folder' ? 120 : 200,
                decoration: InputDecoration(
                  labelText: switch (_kind) {
                    'folder' => 'Tên thư mục *',
                    'file' => 'Tên tệp ghi chú *',
                    'page' => 'Tiêu đề trang *',
                    _ => 'Từ / Cụm từ / Kanji *',
                  },
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Vui lòng nhập nội dung.'
                    : null,
              ),
              if (_kind == 'file') ...[
                const SizedBox(height: AppSpacing.space2),
                TextFormField(
                  controller: _descController,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả ngắn (tùy chọn)',
                  ),
                ),
              ],
              if (_kind == 'item') ...[
                const SizedBox(height: AppSpacing.space2),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _itemKind,
                  decoration: const InputDecoration(labelText: 'Loại nội dung'),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem(value: 'vocabulary', child: Text('Từ vựng')),
                    DropdownMenuItem(value: 'kanji', child: Text('Hán tự')),
                    DropdownMenuItem(value: 'grammar', child: Text('Ngữ pháp')),
                    DropdownMenuItem(value: 'note', child: Text('Ghi chú')),
                  ],
                  onChanged: _submitting
                      ? null
                      : (val) {
                          if (val != null) setState(() => _itemKind = val);
                        },
                ),
                const SizedBox(height: AppSpacing.space3),
                TextFormField(
                  key: const ValueKey<String>(
                    'notebook_v3_create_reading_field',
                  ),
                  controller: _readingController,
                  maxLength: 200,
                  decoration: const InputDecoration(labelText: 'Cách đọc'),
                ),
                const SizedBox(height: AppSpacing.space2),
                TextFormField(
                  key: const ValueKey<String>(
                    'notebook_v3_create_meaning_field',
                  ),
                  controller: _meaningController,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    labelText: 'Nghĩa / Giải thích *',
                  ),
                  validator: (val) =>
                      _kind == 'item' && (val == null || val.trim().isEmpty)
                      ? 'Vui lòng nhập nghĩa hoặc giải thích.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.space2),
                TextFormField(
                  controller: _noteController,
                  maxLines: 2,
                  maxLength: 2000,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú cá nhân (tùy chọn)',
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _enrollSrs,
                  onChanged: _submitting
                      ? null
                      : (val) => setState(() => _enrollSrs = val),
                  title: Text(context.l10n.srsAddToReview),
                ),
              ],
              const SizedBox(height: AppSpacing.space3),
              RikiPrimaryButton(
                key: const ValueKey<String>('notebook_v3_create_submit_button'),
                label: submitLabel,
                isLoading: _submitting,
                onPressed: _submit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> showNotebookRenameMoveSheet(
  BuildContext context, {
  required NotebookV3State state,
  required NotebookV3Controller controller,
  required RikiToastService toast,
  required String kind,
  required int id,
  required String initialName,
  String? initialDescription,
  int? initialParentId,
  int? revision,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _NotebookRenameMoveSheet(
      state: state,
      controller: controller,
      toast: toast,
      kind: kind,
      id: id,
      initialName: initialName,
      initialDescription: initialDescription,
      initialParentId: initialParentId,
      revision: revision,
    ),
  );
}

class _NotebookRenameMoveSheet extends StatefulWidget {
  const _NotebookRenameMoveSheet({
    required this.state,
    required this.controller,
    required this.toast,
    required this.kind,
    required this.id,
    required this.initialName,
    this.initialDescription,
    this.initialParentId,
    this.revision,
  });

  final NotebookV3State state;
  final NotebookV3Controller controller;
  final RikiToastService toast;
  final String kind;
  final int id;
  final String initialName;
  final String? initialDescription;
  final int? initialParentId;
  final int? revision;

  @override
  State<_NotebookRenameMoveSheet> createState() =>
      _NotebookRenameMoveSheetState();
}

class _NotebookRenameMoveSheetState extends State<_NotebookRenameMoveSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  int? _parentId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _descController = TextEditingController(
      text: widget.initialDescription ?? '',
    );
    _parentId = widget.initialParentId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    var ok = false;
    final clean = _nameController.text.trim();
    if (widget.kind == 'folder') {
      ok = await widget.controller.renameFolder(
        widget.id,
        clean,
        expectedRevision: widget.revision,
      );
    } else if (widget.kind == 'file') {
      ok = await widget.controller.updateFile(
        widget.id,
        name: clean,
        description: _descController.text.trim(),
        folderId: _parentId,
        expectedRevision: widget.revision,
      );
    } else {
      ok = await widget.controller.renameOrMovePage(
        pageId: widget.id,
        title: clean,
        fileId: _parentId,
        expectedRevision: widget.revision,
      );
    }

    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      widget.toast.success(title: 'Đã lưu thay đổi');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final folders = widget.state.tree.folders;
    final allFiles = widget.state.allFiles;

    final sheetTitle = switch (widget.kind) {
      'folder' => 'Đổi tên thư mục',
      'file' => 'Cập nhật tệp ghi chú',
      _ => 'Cập nhật trang ghi chú',
    };

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.space4,
        0,
        AppSpacing.space4,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.space4,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(sheetTitle, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.space3),
            TextFormField(
              key: const ValueKey<String>('notebook_v3_rename_field'),
              controller: _nameController,
              autofocus: true,
              maxLength: widget.kind == 'folder' ? 120 : 200,
              decoration: InputDecoration(
                labelText: widget.kind == 'page' ? 'Tiêu đề trang' : 'Tên',
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Tên không được để trống.'
                  : null,
            ),
            if (widget.kind == 'file') ...[
              const SizedBox(height: AppSpacing.space2),
              TextFormField(
                controller: _descController,
                maxLength: 1000,
                decoration: const InputDecoration(labelText: 'Mô tả'),
              ),
              if (folders.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space2),
                DropdownButtonFormField<int?>(
                  isExpanded: true,
                  initialValue: folders.any((f) => f.id == _parentId)
                      ? _parentId
                      : null,
                  decoration: const InputDecoration(labelText: 'Thư mục'),
                  items: [
                    for (final f in folders)
                      DropdownMenuItem<int?>(
                        value: f.id,
                        child: Text(f.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) => setState(() => _parentId = v),
                ),
              ],
            ],
            if (widget.kind == 'page' && allFiles.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space2),
              DropdownButtonFormField<int?>(
                isExpanded: true,
                initialValue: allFiles.any((f) => f.id == _parentId)
                    ? _parentId
                    : null,
                decoration: const InputDecoration(labelText: 'Tệp ghi chú'),
                items: [
                  for (final f in allFiles)
                    DropdownMenuItem<int?>(
                      value: f.id,
                      child: Text(
                        f.folderName.isNotEmpty
                            ? '${f.folderName} › ${f.name}'
                            : f.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _saving
                    ? null
                    : (v) => setState(() => _parentId = v),
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            RikiPrimaryButton(
              key: const ValueKey<String>('notebook_v3_rename_save_button'),
              label: context.l10n.saveChanges,
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showSavedItemDetailSheet(
  BuildContext context, {
  required NotebookV3State state,
  required NotebookV3Controller controller,
  required RikiToastService toast,
  required NotebookSavedItem item,
  ValueChanged<int>? onOpenPage,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SavedItemDetailSheet(
      state: state,
      controller: controller,
      toast: toast,
      initialItem: item,
      onOpenPage: onOpenPage,
    ),
  );
}

class _SavedItemDetailSheet extends StatefulWidget {
  const _SavedItemDetailSheet({
    required this.state,
    required this.controller,
    required this.toast,
    required this.initialItem,
    this.onOpenPage,
  });

  final NotebookV3State state;
  final NotebookV3Controller controller;
  final RikiToastService toast;
  final NotebookSavedItem initialItem;
  final ValueChanged<int>? onOpenPage;

  @override
  State<_SavedItemDetailSheet> createState() => _SavedItemDetailSheetState();
}

class _SavedItemDetailSheetState extends State<_SavedItemDetailSheet> {
  final _formKey = GlobalKey<FormState>();
  late NotebookSavedItem _item;
  late final TextEditingController _wordController;
  late final TextEditingController _readingController;
  late final TextEditingController _meaningController;
  late final TextEditingController _noteController;
  late final TextEditingController _exampleController;
  int? _targetPageId;
  late String _highlightColor;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _item = widget.initialItem;
    _wordController = TextEditingController(text: _item.term);
    _readingController = TextEditingController(text: _item.reading ?? '');
    _meaningController = TextEditingController(text: _item.meaning);
    _noteController = TextEditingController(text: _item.note ?? '');
    _exampleController = TextEditingController(
      text: _item.exampleSentence ?? '',
    );
    _targetPageId = _item.notebookPageId;
    _highlightColor = _item.highlightColor ?? '';
  }

  @override
  void dispose() {
    _wordController.dispose();
    _readingController.dispose();
    _meaningController.dispose();
    _noteController.dispose();
    _exampleController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final updated = await widget.controller.updateSavedItem(
      _item.noteEntryId,
      notebookPageId: _targetPageId ?? _item.notebookPageId,
      word: _item.isBankLinked ? null : _wordController.text.trim(),
      reading: _item.isBankLinked ? null : _readingController.text.trim(),
      meaning: _item.isBankLinked ? null : _meaningController.text.trim(),
      note: _noteController.text.trim(),
      exampleSentence: _exampleController.text.trim(),
      highlightColor: _highlightColor,
      expectedRevision: _item.revision,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (updated != null) {
      widget.toast.success(title: 'Đã lưu thay đổi mục ghi chú');
      Navigator.of(context).pop();
    }
  }

  Future<void> _enrollSrs() async {
    if (_busy || _item.isEnrolledInSrs) return;
    setState(() => _busy = true);
    final updated = await widget.controller.enrollSavedItemToSrs(
      _item.noteEntryId,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (updated != null) _item = updated;
    });
    if (updated != null) {
      widget.toast.success(title: context.l10n.srsAddedToReview);
    }
  }

  Future<void> _deleteItem() async {
    if (_busy) return;
    final confirmed = await showRikiConfirmationDialog(
      context: context,
      title: 'Xóa mục này khỏi sổ tay?',
      message: _item.isEnrolledInSrs
          ? '"${_item.term}" sẽ bị xóa khỏi sổ tay. Các thẻ ôn tập SRS đã tạo vẫn được giữ nguyên.'
          : '"${_item.term}" sẽ bị xóa khỏi sổ tay cá nhân của bạn.',
      confirmLabel: 'Xóa mục',
      cancelLabel: 'Giữ lại',
      icon: Icons.bookmark_remove_outlined,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    final ok = await widget.controller.deleteSavedItem(_item.noteEntryId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      widget.toast.success(title: 'Đã xóa mục khỏi sổ tay');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final allPages = widget.state.allPages;
    final locationParts = <String>[
      if ((_item.folderName ?? '').isNotEmpty) _item.folderName!,
      if (_item.fileName.isNotEmpty) _item.fileName,
      if ((_item.notebookPageTitle ?? '').isNotEmpty) _item.notebookPageTitle!,
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.space4,
        0,
        AppSpacing.space4,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.space4,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_item.term, style: AppTypography.sectionTitle),
                      if (locationParts.isNotEmpty)
                        Text(
                          locationParts.join(' › '),
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                RikiStatusBadge(
                  label: notebookKindLabel(_item.itemKind),
                  tone: RikiStatusTone.brand,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                if (_item.isEnrolledInSrs)
                  ActionChip(
                    avatar: const Icon(
                      Icons.repeat_rounded,
                      size: 16,
                      color: AppColors.success,
                    ),
                    label: const Text('Đã thêm SRS · Ôn tập'),
                    backgroundColor: AppColors.successBackground,
                    side: const BorderSide(color: AppColors.successBorder),
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.push(AppRoutes.dailyReview);
                    },
                  )
                else
                  OutlinedButton.icon(
                    key: const ValueKey<String>(
                      'notebook_v3_detail_enroll_srs',
                    ),
                    style: notebookCompactOutlinedStyle(minHeight: 38),
                    onPressed: _busy ? null : _enrollSrs,
                    icon: const Icon(Icons.repeat_rounded, size: 16),
                    label: Text(context.l10n.srsAddToReview),
                  ),
                if (_item.notebookPageId != null && widget.onOpenPage != null)
                  OutlinedButton.icon(
                    style: notebookCompactOutlinedStyle(minHeight: 38),
                    onPressed: () {
                      final pid = _item.notebookPageId!;
                      Navigator.of(context).pop();
                      widget.onOpenPage!(pid);
                    },
                    icon: const Icon(Icons.article_outlined, size: 16),
                    label: const Text('Mở trang chứa mục'),
                  ),
                if (_item.vocabularyId != null)
                  OutlinedButton.icon(
                    style: notebookCompactOutlinedStyle(minHeight: 38),
                    onPressed: () {
                      final vid = _item.vocabularyId!;
                      Navigator.of(context).pop();
                      context.push(
                        AppRoutes.notebookVocabularyDetail('remote-$vid'),
                      );
                    },
                    icon: const Icon(Icons.menu_book_outlined, size: 16),
                    label: const Text('Xem từ điển'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            if (_item.isBankLinked)
              RikiCard(
                backgroundColor: AppColors.surfaceMuted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _item.term,
                            style: AppTypography.cardTitle,
                          ),
                        ),
                        if ((_item.reading ?? '').isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.space2),
                          Flexible(
                            child: Text(
                              _item.reading!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.brandStrong,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Text(_item.meaning, style: AppTypography.body),
                  ],
                ),
              )
            else ...[
              TextFormField(
                key: const ValueKey<String>('notebook_v3_detail_word_field'),
                controller: _wordController,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Từ / Cụm kiến thức *',
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Vui lòng nhập từ hoặc nội dung chính.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.space2),
              TextFormField(
                controller: _readingController,
                maxLength: 200,
                decoration: const InputDecoration(labelText: 'Cách đọc'),
              ),
              const SizedBox(height: AppSpacing.space2),
              TextFormField(
                key: const ValueKey<String>('notebook_v3_detail_meaning_field'),
                controller: _meaningController,
                maxLines: 2,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Nghĩa / Giải thích *',
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Vui lòng nhập nghĩa hoặc giải thích.'
                    : null,
              ),
            ],
            const SizedBox(height: AppSpacing.space2),
            TextFormField(
              key: const ValueKey<String>('notebook_v3_detail_note_field'),
              controller: _noteController,
              maxLines: 3,
              maxLength: 2000,
              decoration: const InputDecoration(
                labelText: 'Ghi chú cá nhân',
                hintText: 'Mẹo ghi nhớ, lưu ý ngữ cảnh, cách dùng…',
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            TextFormField(
              controller: _exampleController,
              maxLines: 2,
              maxLength: 500,
              decoration: const InputDecoration(labelText: 'Câu ví dụ'),
            ),
            if ((_item.contextSnippet ?? '').isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space2),
              RikiCard(
                backgroundColor: AppColors.surfaceMuted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ngữ cảnh đã lưu',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Text(_item.contextSnippet!, style: AppTypography.bodySmall),
                  ],
                ),
              ),
            ],
            if (allPages.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space3),
              DropdownButtonFormField<int?>(
                isExpanded: true,
                initialValue: allPages.any((p) => p.id == _targetPageId)
                    ? _targetPageId
                    : null,
                decoration: const InputDecoration(labelText: 'Trang lưu trữ'),
                items: [
                  for (final p in allPages)
                    DropdownMenuItem<int?>(
                      value: p.id,
                      child: Text(
                        '${p.fileName} › ${p.title}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _busy
                    ? null
                    : (val) => setState(() => _targetPageId = val),
              ),
            ],
            const SizedBox(height: AppSpacing.space3),
            Text(
              'Nhãn màu thẻ (tùy chọn)',
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.space1),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space1,
              children: [
                ChoiceChip(
                  label: const Text('Mặc định'),
                  selected: _highlightColor.isEmpty,
                  onSelected: _busy
                      ? null
                      : (_) => setState(() => _highlightColor = ''),
                ),
                for (final c in notebookHighlightStyles)
                  ChoiceChip(
                    avatar: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: c.dot,
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: Text(c.label),
                    selected: _highlightColor == c.id,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _highlightColor = c.id),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.space4),
            Row(
              children: [
                OutlinedButton.icon(
                  key: const ValueKey<String>('notebook_v3_detail_delete_btn'),
                  style: notebookCompactOutlinedStyle(
                    minHeight: 48,
                    foregroundColor: AppColors.errorText,
                    borderColor: AppColors.errorBorder,
                  ),
                  onPressed: _busy ? null : _deleteItem,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Xóa mục'),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: RikiPrimaryButton(
                    key: const ValueKey<String>('notebook_v3_detail_save_btn'),
                    label: context.l10n.saveChanges,
                    isLoading: _busy,
                    onPressed: _saveChanges,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
