part of 'notebook_v3_workspace_view.dart';

/// Bộ lọc chip của màn danh sách Sổ tay trên điện thoại (< 768px).
enum _MobileNotebookTab { all, favorites, saved }

/// "Hôm nay, 09:30" / "Hôm qua" / "3 ngày trước" / "12/05/2026".
String _mobileNotebookUpdatedLabel(DateTime? date, {DateTime? now}) {
  if (date == null) return '';
  final local = date.toLocal();
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(local.year, local.month, local.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return 'Hôm nay, ${DateFormat('HH:mm').format(local)}';
  if (diff == 1) return 'Hôm qua';
  if (diff < 7) return '$diff ngày trước';
  return DateFormat('dd/MM/yyyy').format(local);
}

/// Thanh đầu màn danh sách: bộ chọn thư mục "Sổ tay chung ▾" + nút tìm kiếm.
class _MobileNotebookHeader extends StatelessWidget {
  const _MobileNotebookHeader({
    required this.folderLabel,
    required this.searchExpanded,
    required this.onOpenFolders,
    required this.onToggleSearch,
  });

  final String folderLabel;
  final bool searchExpanded;
  final VoidCallback onOpenFolders;
  final VoidCallback onToggleSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space2,
        AppSpacing.space1,
        AppSpacing.space2,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const ValueKey<String>('notebook_v3_open_tree_button'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    RikiMobileMetrics.minTouchTarget,
                    RikiMobileMetrics.minTouchTarget,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space2,
                  ),
                  foregroundColor: AppColors.textPrimary,
                ),
                onPressed: onOpenFolders,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.folder_outlined,
                      size: 20,
                      color: AppColors.brandPrimaryPressed,
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Flexible(
                      child: Text(
                        folderLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            key: const ValueKey<String>('notebook_v3_toggle_search_button'),
            tooltip: searchExpanded ? 'Đóng tìm kiếm' : 'Tìm kiếm',
            constraints: const BoxConstraints(
              minWidth: RikiMobileMetrics.minTouchTarget,
              minHeight: RikiMobileMetrics.minTouchTarget,
            ),
            onPressed: onToggleSearch,
            icon: Icon(
              searchExpanded ? Icons.close_rounded : Icons.search_rounded,
              color: searchExpanded
                  ? AppColors.brandPrimaryPressed
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Danh sách ghi chú (master view) — chạm thẻ để mở trình soạn toàn màn hình.
class _MobileNoteListView extends StatelessWidget {
  const _MobileNoteListView({
    required this.pages,
    required this.onOpenPage,
    required this.onToggleFavorite,
    required this.onCreatePage,
  });

  final List<NotebookPageSummary> pages;
  final ValueChanged<int> onOpenPage;
  final void Function(int pageId, bool nextFavorite) onToggleFavorite;
  final VoidCallback onCreatePage;

  @override
  Widget build(BuildContext context) {
    if (pages.isEmpty) {
      return ListView(
        key: const ValueKey<String>('notebook_v3_notes_list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(RikiMobileMetrics.screenGutter),
        children: [
          RikiEmptyState(
            key: const ValueKey<String>('notebook_v3_notes_empty'),
            icon: Icons.note_alt_outlined,
            title: 'Chưa có ghi chú nào',
            message:
                'Bấm "Viết ghi chú" để lưu lại bài học hay từ vựng đầu tiên của bạn.',
            actionLabel: 'Viết ghi chú',
            onAction: onCreatePage,
          ),
        ],
      );
    }

    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    final sorted = List<NotebookPageSummary>.of(pages)
      ..sort(
        (a, b) => (b.modifiedDate ?? b.createdDate ?? epoch).compareTo(
          a.modifiedDate ?? a.createdDate ?? epoch,
        ),
      );

    return ListView.separated(
      key: const ValueKey<String>('notebook_v3_notes_list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        RikiMobileMetrics.screenGutter,
        AppSpacing.space1,
        RikiMobileMetrics.screenGutter,
        // Chừa chỗ cho nút "Viết ghi chú" nổi phía trên thanh điều hướng.
        96,
      ),
      itemCount: sorted.length,
      separatorBuilder: (_, _) =>
          const SizedBox(height: RikiMobileMetrics.cardGap),
      itemBuilder: (context, index) {
        final page = sorted[index];
        return _MobileNoteCard(
          page: page,
          onTap: () => onOpenPage(page.id),
          onToggleFavorite: () => onToggleFavorite(page.id, !page.isFavorite),
        );
      },
    );
  }
}

class _MobileNoteCard extends StatelessWidget {
  const _MobileNoteCard({
    required this.page,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final NotebookPageSummary page;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final title = StudentDisplayFormatters.sanitizeStudentLabel(page.title);
    final excerpt = page.excerpt.trim();
    final updated = _mobileNotebookUpdatedLabel(
      page.modifiedDate ?? page.createdDate,
    );
    final folder = StudentDisplayFormatters.sanitizeStudentLabel(
      page.folderName.isNotEmpty ? page.folderName : page.fileName,
    );
    final metaStyle = AppTypography.caption.copyWith(
      color: AppColors.textMuted,
    );

    return RikiCard(
      key: ValueKey<String>('notebook_v3_note_card_${page.id}'),
      onTap: onTap,
      borderColor: AppColors.cardBorderMuted,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space3,
        AppSpacing.space1,
        AppSpacing.space3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle,
                ),
                if (excerpt.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.space1),
                  Text(
                    excerpt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.space2),
                Wrap(
                  spacing: AppSpacing.space3,
                  runSpacing: AppSpacing.space1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (folder.isNotEmpty)
                      _MobileNoteMeta(
                        icon: Icons.folder_outlined,
                        label: folder,
                        style: metaStyle,
                      ),
                    if (page.savedItemCount > 0)
                      _MobileNoteMeta(
                        icon: Icons.translate_rounded,
                        label: '${page.savedItemCount} từ vựng',
                        style: metaStyle,
                      ),
                    if (updated.isNotEmpty)
                      _MobileNoteMeta(
                        icon: Icons.schedule_rounded,
                        label: updated,
                        style: metaStyle,
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey<String>('notebook_v3_note_star_${page.id}'),
            tooltip: page.isFavorite ? 'Bỏ yêu thích' : 'Đánh dấu yêu thích',
            constraints: const BoxConstraints(
              minWidth: RikiMobileMetrics.minTouchTarget,
              minHeight: RikiMobileMetrics.minTouchTarget,
            ),
            onPressed: onToggleFavorite,
            icon: Icon(
              page.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
              color: page.isFavorite
                  ? AppColors.warningAccent
                  : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileNoteMeta extends StatelessWidget {
  const _MobileNoteMeta({
    required this.icon,
    required this.label,
    required this.style,
  });

  final IconData icon;
  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.space1),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 160),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

enum _MobileEditorTab { content, items }

/// Trình soạn ghi chú toàn màn hình (detail view) — ẩn thanh điều hướng,
/// tự động lưu sau khi ngừng gõ và lưu nốt khi quay lại.
class _MobileNoteEditorScreen extends ConsumerStatefulWidget {
  const _MobileNoteEditorScreen({required this.pageId});

  final int pageId;

  @override
  ConsumerState<_MobileNoteEditorScreen> createState() =>
      _MobileNoteEditorScreenState();
}

class _MobileNoteEditorScreenState
    extends ConsumerState<_MobileNoteEditorScreen> {
  static const Duration _autosaveDelay = Duration(milliseconds: 1200);

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  final FocusNode _bodyFocus = FocusNode();

  Timer? _debounce;
  bool _initialized = false;
  bool _dirty = false;
  bool _saving = false;
  Future<bool>? _inFlight;
  bool _lastSaveFailed = false;
  bool _leaving = false;
  bool _resetFromServer = false;
  int? _knownRevision;
  _MobileEditorTab _tab = _MobileEditorTab.content;

  @override
  void dispose() {
    _debounce?.cancel();
    _titleController.dispose();
    _bodyController.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  NotebookPageDetail? _pageOf(NotebookV3State? state) {
    final page = state?.activePage;
    return page != null && page.id == widget.pageId ? page : null;
  }

  void _loadFrom(NotebookPageDetail page) {
    _titleController.text = StudentDisplayFormatters.sanitizeStudentLabel(
      page.title,
    );
    _bodyController.text = NotebookContentDocument.extractPlainText(page);
    _knownRevision = page.revision;
    _dirty = false;
    _lastSaveFailed = false;
    _initialized = true;
  }

  void _onEdited() {
    setState(() {
      _dirty = true;
      _lastSaveFailed = false;
    });
    _debounce?.cancel();
    _debounce = Timer(_autosaveDelay, () => unawaited(_save()));
  }

  /// Lưu nội dung hiện tại; trả về `true` khi không còn thay đổi chưa lưu.
  /// Các lần gọi chồng nhau được xếp hàng để không gửi hai bản cùng lúc.
  Future<bool> _save() async {
    _debounce?.cancel();
    while (_inFlight != null) {
      await _inFlight;
      if (!mounted) return false;
    }
    if (!_dirty) return true;
    // Đang xung đột phiên bản: chờ người học tải bản mới nhất, không ghi đè.
    if (ref.read(notebookV3ControllerProvider).value?.pageRevisionConflict ??
        false) {
      return false;
    }
    final run = _performSave();
    _inFlight = run;
    try {
      return await run;
    } finally {
      _inFlight = null;
    }
  }

  Future<bool> _performSave() async {
    final controller = ref.read(notebookV3ControllerProvider.notifier);
    final latest = _pageOf(ref.read(notebookV3ControllerProvider).value);
    final sentBody = _bodyController.text;
    final sentTitle = _titleController.text;
    final title = sentTitle.trim().isNotEmpty
        ? sentTitle.trim()
        : (latest?.title.trim().isNotEmpty ?? false)
        ? latest!.title.trim()
        : 'Ghi chú không tên';
    setState(() => _saving = true);
    final updated = await controller.savePage(
      pageId: widget.pageId,
      title: title,
      contentJson: NotebookContentDocument.encodeParagraphs(sentBody),
      expectedRevision: latest?.revision ?? _knownRevision,
    );
    if (!mounted) return updated != null;
    final unchangedSinceSend =
        _bodyController.text == sentBody && _titleController.text == sentTitle;
    setState(() {
      _saving = false;
      _lastSaveFailed = updated == null;
      if (updated != null) {
        _knownRevision = updated.revision;
        if (unchangedSinceSend) _dirty = false;
      }
    });
    return updated != null && !_dirty;
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    var ok = await _save();
    while (ok && _dirty && mounted) {
      ok = await _save();
    }
    if (!mounted) return;
    final conflict =
        ref.read(notebookV3ControllerProvider).value?.pageRevisionConflict ??
        false;
    if (!ok && conflict) {
      // Giữ người học ở lại để chọn tải bản mới nhất, tránh mất nội dung.
      _leaving = false;
      return;
    }
    Navigator.of(context).pop();
  }

  void _insertLinePrefix(String prefix) {
    final text = _bodyController.text;
    final selection = _bodyController.selection;
    final cursor = selection.isValid ? selection.start : text.length;
    final lineStart = cursor <= 0 ? 0 : text.lastIndexOf('\n', cursor - 1) + 1;
    final atEmptyLine =
        cursor == lineStart &&
        (cursor == text.length || text[cursor] == '\n');
    final insertion = atEmptyLine ? prefix : '\n$prefix';
    final next = text.replaceRange(cursor, cursor, insertion);
    _bodyController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: cursor + insertion.length),
    );
    _bodyFocus.requestFocus();
    _onEdited();
  }

  NotebookRichDocument _currentDocument() =>
      NotebookContentDocument.parseDocument(
        NotebookContentDocument.encodeParagraphs(_bodyController.text),
        fallbackPlainText: _bodyController.text,
      );

  Future<void> _openChecklistSheet() async {
    await showRikiMobileSheet<void>(
      context: context,
      title: 'Việc cần làm',
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final doc = _currentDocument();
          final indexes = <int>[
            for (var i = 0; i < doc.blocks.length; i++)
              if (doc.blocks[i].type == 'checklist_item') i,
          ];
          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(
              RikiMobileMetrics.screenGutter,
              0,
              RikiMobileMetrics.screenGutter,
              RikiMobileMetrics.screenGutter,
            ),
            children: [
              for (final index in indexes)
                CheckboxListTile(
                  key: ValueKey<String>('notebook_v3_checklist_item_$index'),
                  value: doc.blocks[index].checked,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.brandPrimaryPressed,
                  title: Text(
                    doc.blocks[index].plainText,
                    style: AppTypography.body.copyWith(
                      decoration: doc.blocks[index].checked
                          ? TextDecoration.lineThrough
                          : null,
                      color: doc.blocks[index].checked
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                    ),
                  ),
                  onChanged: (_) {
                    final blocks = List<NotebookRichBlock>.of(doc.blocks);
                    blocks[index] = blocks[index].copyWith(
                      checked: !blocks[index].checked,
                    );
                    _bodyController.text =
                        NotebookContentDocument.documentToEditableText(
                          NotebookRichDocument(blocks: blocks),
                        );
                    setSheetState(() {});
                    _onEdited();
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleFavorite(NotebookPageDetail page) async {
    await _save();
    if (!mounted) return;
    await ref
        .read(notebookV3ControllerProvider.notifier)
        .togglePageFavorite(page.id, !page.isFavorite);
  }

  Future<void> _onMenu(String action, NotebookV3State state) async {
    final page = _pageOf(state);
    if (page == null) return;
    final controller = ref.read(notebookV3ControllerProvider.notifier);
    final toast = ref.read(rikiToastServiceProvider.notifier);
    await _save();
    if (!mounted) return;
    final latest = ref.read(notebookV3ControllerProvider).value ?? state;
    final latestPage = _pageOf(latest) ?? page;
    if (action == 'move') {
      await showNotebookRenameMoveSheet(
        context,
        state: latest,
        controller: controller,
        toast: toast,
        kind: 'page',
        id: latestPage.id,
        initialName: latestPage.title,
        initialParentId: latestPage.fileId,
        revision: latestPage.revision,
      );
      if (!mounted) return;
      final refreshed = _pageOf(ref.read(notebookV3ControllerProvider).value);
      if (refreshed != null && !_dirty) {
        setState(() => _loadFrom(refreshed));
      }
    } else if (action == 'delete') {
      _leaving = true;
      final deleted = await confirmDeleteNotebookPage(
        context,
        controller: controller,
        toast: toast,
        pageId: latestPage.id,
        title: latestPage.title,
      );
      if (!mounted) return;
      if (deleted) {
        Navigator.of(context).pop();
      } else {
        _leaving = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<NotebookV3State>>(notebookV3ControllerProvider, (
      previous,
      next,
    ) {
      final state = next.value;
      if (state == null || _leaving) return;
      if (state.selection != NotebookV3Selection.page(widget.pageId)) {
        // Lựa chọn đã rời trang này (bị xóa/di chuyển ở nơi khác) → quay lại.
        _leaving = true;
        _debounce?.cancel();
        Navigator.of(context).pop();
        return;
      }
      final page = _pageOf(state);
      if (page == null || state.isLoadingPage) return;
      if (!_initialized) {
        setState(() => _loadFrom(page));
        return;
      }
      if (_resetFromServer ||
          (page.revision != _knownRevision && !_dirty && !_saving)) {
        setState(() {
          _resetFromServer = false;
          _loadFrom(page);
        });
      }
    });

    final state = ref.watch(notebookV3ControllerProvider).value;
    final page = _pageOf(state);
    if (!_initialized && page != null) {
      // Trang đã có trong bộ nhớ: hiển thị ngay, bản mới (nếu có) sẽ được
      // nạp lại qua ref.listen khi chưa có chỉnh sửa.
      _loadFrom(page);
    }

    final statusLabel = _lastSaveFailed
        ? 'Chưa lưu được'
        : (_saving || _dirty ? 'Đang lưu...' : 'Đã tự động lưu');

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        unawaited(_leave());
      },
      child: Scaffold(
        key: ValueKey<String>('notebook_v3_editor_${widget.pageId}'),
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          shape: const Border(bottom: BorderSide(color: AppColors.border)),
          title: Row(
            children: [
              TextButton.icon(
                key: const ValueKey<String>('notebook_v3_editor_back_button'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    RikiMobileMetrics.minTouchTarget,
                    RikiMobileMetrics.minTouchTarget,
                  ),
                  foregroundColor: AppColors.textPrimary,
                ),
                onPressed: () => unawaited(_leave()),
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                label: const Text('Quay lại'),
              ),
              const SizedBox(width: AppSpacing.space1),
              Flexible(
                child: Text(
                  page == null ? '' : statusLabel,
                  key: const ValueKey<String>('notebook_v3_autosave_status'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: _lastSaveFailed
                        ? AppColors.warningAccent
                        : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            if (page != null) ...[
              IconButton(
                key: const ValueKey<String>('notebook_v3_page_favorite_btn'),
                tooltip: page.isFavorite ? 'Bỏ yêu thích' : 'Đánh dấu yêu thích',
                constraints: const BoxConstraints(
                  minWidth: RikiMobileMetrics.minTouchTarget,
                  minHeight: RikiMobileMetrics.minTouchTarget,
                ),
                onPressed: () => unawaited(_toggleFavorite(page)),
                icon: Icon(
                  page.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: page.isFavorite
                      ? AppColors.warningAccent
                      : AppColors.textSecondary,
                ),
              ),
              PopupMenuButton<String>(
                key: const ValueKey<String>('notebook_v3_editor_more_button'),
                tooltip: 'Tùy chọn khác',
                icon: const Icon(Icons.more_horiz_rounded),
                onSelected: (action) {
                  if (state != null) unawaited(_onMenu(action, state));
                },
                itemBuilder: (_) => const <PopupMenuEntry<String>>[
                  PopupMenuItem(
                    key: ValueKey<String>('notebook_v3_editor_move_action'),
                    value: 'move',
                    child: Text('Đổi thư mục'),
                  ),
                  PopupMenuItem(
                    key: ValueKey<String>('notebook_v3_editor_delete_action'),
                    value: 'delete',
                    child: Text('Xóa ghi chú'),
                  ),
                ],
              ),
            ],
            const SizedBox(width: AppSpacing.space1),
          ],
        ),
        body: SafeArea(
          top: false,
          child: _buildBody(state, page),
        ),
      ),
    );
  }

  Widget _buildBody(NotebookV3State? state, NotebookPageDetail? page) {
    if (page == null) {
      if (state?.pageError != null && !(state?.isLoadingPage ?? false)) {
        return RikiErrorState(
          title: 'Chưa mở được ghi chú',
          message: state!.pageError!,
          actionLabel: context.l10n.retry,
          onAction: ref
              .read(notebookV3ControllerProvider.notifier)
              .reloadActivePage,
        );
      }
      return const RikiSectionSkeleton(
        itemCount: 3,
        cardHeight: 88,
        showSearch: false,
        showFilters: false,
      );
    }

    final checklist = NotebookContentDocument.countChecklist(
      _currentDocument(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state?.pageRevisionConflict ?? false)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RikiMobileMetrics.screenGutter,
              AppSpacing.space2,
              RikiMobileMetrics.screenGutter,
              0,
            ),
            child: RikiCard(
              borderColor: AppColors.warningBorder,
              backgroundColor: AppColors.warningBackground,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ghi chú này vừa được cập nhật ở thiết bị khác. Tải bản mới nhất để tránh ghi đè.',
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  OutlinedButton(
                    key: const ValueKey<String>(
                      'notebook_v3_reload_conflict_btn',
                    ),
                    style: notebookCompactOutlinedStyle(
                      minHeight: RikiMobileMetrics.minTouchTarget,
                    ),
                    onPressed: () {
                      _debounce?.cancel();
                      setState(() {
                        _resetFromServer = true;
                        _dirty = false;
                        _lastSaveFailed = false;
                      });
                      unawaited(
                        ref
                            .read(notebookV3ControllerProvider.notifier)
                            .reloadActivePage(),
                      );
                    },
                    child: const Text('Tải bản mới nhất'),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            RikiMobileMetrics.screenGutter,
            AppSpacing.space2,
            RikiMobileMetrics.screenGutter,
            AppSpacing.space1,
          ),
          child: RikiSegmentedControl<_MobileEditorTab>(
            segments: <RikiChipItem<_MobileEditorTab>>[
              const RikiChipItem(
                value: _MobileEditorTab.content,
                label: 'Nội dung ghi chú',
                key: ValueKey<String>('notebook_v3_editor_tab_content'),
              ),
              RikiChipItem(
                value: _MobileEditorTab.items,
                label: 'Từ vựng lưu kèm (${page.savedItems.length})',
                key: const ValueKey<String>('notebook_v3_editor_tab_items'),
              ),
            ],
            selected: _tab,
            onChanged: (tab) {
              FocusScope.of(context).unfocus();
              setState(() => _tab = tab);
            },
          ),
        ),
        Expanded(
          child: _tab == _MobileEditorTab.content
              ? _buildContentTab(checklist)
              : _buildItemsTab(state, page),
        ),
        if (_tab == _MobileEditorTab.content)
          RikiCompactFormattingToolbar(
            actions: <RikiFormattingAction>[
              RikiFormattingAction(
                key: const ValueKey<String>('notebook_v3_format_heading'),
                icon: Icons.title_rounded,
                label: 'Tiêu đề',
                onPressed: () => _insertLinePrefix('## '),
              ),
              RikiFormattingAction(
                key: const ValueKey<String>('notebook_v3_format_checklist'),
                icon: Icons.check_box_outlined,
                label: 'Việc cần làm',
                onPressed: () => _insertLinePrefix('- [ ] '),
              ),
              RikiFormattingAction(
                key: const ValueKey<String>('notebook_v3_format_bullet'),
                icon: Icons.format_list_bulleted_rounded,
                label: 'Danh sách',
                onPressed: () => _insertLinePrefix('- '),
              ),
              RikiFormattingAction(
                key: const ValueKey<String>('notebook_v3_format_quote'),
                icon: Icons.format_quote_rounded,
                label: 'Trích dẫn',
                onPressed: () => _insertLinePrefix('> '),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildContentTab(({int total, int completed}) checklist) {
    return ListView(
      key: const ValueKey<String>('notebook_v3_editor_content'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
      padding: const EdgeInsets.fromLTRB(
        RikiMobileMetrics.screenGutter,
        AppSpacing.space2,
        RikiMobileMetrics.screenGutter,
        AppSpacing.space6,
      ),
      children: [
        TextField(
          key: const ValueKey<String>('notebook_v3_page_title_field'),
          controller: _titleController,
          maxLength: 200,
          style: AppTypography.sectionTitle,
          textInputAction: TextInputAction.next,
          onChanged: (_) => _onEdited(),
          onSubmitted: (_) => _bodyFocus.requestFocus(),
          decoration: const InputDecoration(
            hintText: 'Tiêu đề ghi chú',
            counterText: '',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.space2),
          ),
        ),
        if (checklist.total > 0)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey<String>('notebook_v3_checklist_button'),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, RikiMobileMetrics.minTouchTarget),
                padding: EdgeInsets.zero,
                foregroundColor: checklist.completed == checklist.total
                    ? AppColors.success
                    : AppColors.brandPrimaryPressed,
              ),
              onPressed: () => unawaited(_openChecklistSheet()),
              icon: const Icon(Icons.checklist_rounded, size: 18),
              label: Text(
                'Việc cần làm ${checklist.completed}/${checklist.total}',
              ),
            ),
          ),
        TextField(
          key: const ValueKey<String>('notebook_v3_page_body_field'),
          controller: _bodyController,
          focusNode: _bodyFocus,
          keyboardType: TextInputType.multiline,
          minLines: 12,
          maxLines: null,
          style: AppTypography.body,
          onChanged: (_) => _onEdited(),
          decoration: const InputDecoration(
            hintText: 'Bắt đầu ghi chú của bạn...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }

  Widget _buildItemsTab(NotebookV3State? state, NotebookPageDetail page) {
    final controller = ref.read(notebookV3ControllerProvider.notifier);
    final toast = ref.read(rikiToastServiceProvider.notifier);
    return ListView(
      key: const ValueKey<String>('notebook_v3_editor_items'),
      padding: const EdgeInsets.fromLTRB(
        RikiMobileMetrics.screenGutter,
        AppSpacing.space2,
        RikiMobileMetrics.screenGutter,
        AppSpacing.space6,
      ),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const ValueKey<String>('notebook_v3_page_add_item_btn'),
            style: notebookCompactOutlinedStyle(
              minHeight: RikiMobileMetrics.minTouchTarget,
            ),
            onPressed: state == null
                ? null
                : () => showNotebookCreateSheet(
                    context,
                    state: state,
                    controller: controller,
                    toast: toast,
                    initialKind: 'item',
                    initialFolderId: page.folderId,
                    initialFileId: page.fileId,
                    initialPageId: page.id,
                  ),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Thêm từ vựng'),
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        if (page.savedItems.isEmpty)
          Text(
            'Ghi chú này chưa có từ vựng nào. Bấm "Thêm từ vựng" để lưu từ mới, Hán tự hoặc mẫu ngữ pháp đi kèm.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else
          for (final item in page.savedItems) ...[
            _SavedItemCard(
              item: item,
              onOpenDetail: state == null
                  ? () {}
                  : () => showSavedItemDetailSheet(
                      context,
                      state: state,
                      controller: controller,
                      toast: toast,
                      item: item,
                    ),
              onEnrollSrs: () => unawaited(() async {
                final updated = await controller.enrollSavedItemToSrs(
                  item.noteEntryId,
                );
                if (updated != null && mounted) {
                  toast.success(title: context.l10n.srsAddedToReview);
                }
              }()),
            ),
            const SizedBox(height: RikiMobileMetrics.cardGap),
          ],
      ],
    );
  }
}
