import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/riki_filter_dropdown.dart';

/// Ngưỡng phân nhánh lớp hiển thị: `< 768` là giao diện điện thoại một tay;
/// `>= 768` giữ nguyên bố cục hiện có (máy tính bảng/màn hình lớn).
abstract final class RikiBreakpoints {
  static const double compactMaxWidth = 768;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compactMaxWidth;
}

/// Kích thước công thái học dùng chung cho các primitive di động.
abstract final class RikiMobileMetrics {
  /// Vùng chạm tối thiểu cho mọi điều khiển.
  static const double minTouchTarget = 44;

  /// Lề ngang màn hình.
  static const double screenGutter = 16;

  /// Khoảng cách giữa các thẻ.
  static const double cardGap = 12;

  /// Khoảng cách trong nhóm chip.
  static const double chipGap = 8;

  /// Chiều cao hiển thị của chip lọc (vùng chạm vẫn là 44).
  static const double chipHeight = 36;
}

/// Một lựa chọn trong [RikiFilterChipRow].
@immutable
class RikiChipItem<T> {
  const RikiChipItem({
    required this.value,
    required this.label,
    this.key,
    this.icon,
  }) : onPressed = null;

  /// Chip hành động (không giữ trạng thái chọn), ví dụ "Ghi nhanh".
  const RikiChipItem.action({
    required this.label,
    required VoidCallback this.onPressed,
    this.key,
    this.icon,
  }) : value = null;

  final T? value;
  final String label;
  final Key? key;
  final IconData? icon;
  final VoidCallback? onPressed;

  bool get isAction => onPressed != null;
}

/// MobileFilterChipRow — bộ lọc một tiêu chí dạng hàng chip cuộn ngang.
class RikiFilterChipRow<T> extends StatelessWidget {
  const RikiFilterChipRow({
    required this.items,
    required this.selected,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(
      horizontal: RikiMobileMetrics.screenGutter,
    ),
    super.key,
  });

  final List<RikiChipItem<T>> items;
  final T? selected;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: RikiMobileMetrics.minTouchTarget,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: items.length,
        separatorBuilder: (_, _) =>
            const SizedBox(width: RikiMobileMetrics.chipGap),
        itemBuilder: (context, index) {
          final item = items[index];
          final isSelected = !item.isAction && item.value == selected;
          return RikiSelectableChip(
            key: item.key,
            label: item.label,
            icon: item.icon,
            selected: isSelected,
            onTap: item.isAction
                ? item.onPressed!
                : () => onSelected(item.value as T),
          );
        },
      ),
    );
  }
}

/// Chip chọn được với vùng chạm 44px; dùng chung cho hàng chip và bottom sheet.
class RikiSelectableChip extends StatelessWidget {
  const RikiSelectableChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.height = RikiMobileMetrics.chipHeight,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? AppColors.brandPrimaryPressed
        : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: RikiMobileMetrics.minTouchTarget,
          minWidth: RikiMobileMetrics.minTouchTarget,
        ),
        child: Center(
          child: Material(
            color: selected ? AppColors.brandSoft : AppColors.surface,
            shape: StadiumBorder(
              side: BorderSide(
                color: selected
                    ? AppColors.brandPrimaryPressed
                    : AppColors.border,
              ),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: height,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 16, color: foreground),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      maxLines: 1,
                      style: AppTypography.bodySmall.copyWith(
                        color: foreground,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Điều kiện lọc đang bật (khác mặc định) hiển thị dưới thanh tìm kiếm.
@immutable
class RikiActiveFilterTag {
  const RikiActiveFilterTag({
    required this.label,
    required this.onRemove,
    this.key,
  });

  final String label;
  final VoidCallback onRemove;
  final Key? key;
}

/// MobileSearchAndFilterBar — đúng một hàng: ô tìm kiếm bo tròn + nút "Lọc".
class RikiSearchFilterBar extends StatelessWidget {
  const RikiSearchFilterBar({
    required this.controller,
    required this.hintText,
    required this.onOpenFilters,
    this.onChanged,
    this.activeFilterCount = 0,
    this.activeTags = const <RikiActiveFilterTag>[],
    this.searchFieldKey,
    this.filterButtonKey,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final TextEditingController controller;
  final String hintText;
  final VoidCallback onOpenFilters;
  final ValueChanged<String>? onChanged;
  final int activeFilterCount;
  final List<RikiActiveFilterTag> activeTags;
  final Key? searchFieldKey;
  final Key? filterButtonKey;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final hasActive = activeFilterCount > 0;
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: RikiMobileMetrics.minTouchTarget,
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) => TextField(
                      key: searchFieldKey,
                      controller: controller,
                      onChanged: onChanged,
                      textInputAction: TextInputAction.search,
                      style: AppTypography.bodySmall,
                      decoration: InputDecoration(
                        hintText: hintText,
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        suffixIcon: value.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Xóa tìm kiếm',
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  controller.clear();
                                  onChanged?.call('');
                                },
                              ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          borderSide: const BorderSide(
                            color: AppColors.brandPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: RikiMobileMetrics.chipGap),
              SizedBox(
                height: RikiMobileMetrics.minTouchTarget,
                child: OutlinedButton.icon(
                  key: filterButtonKey,
                  onPressed: onOpenFilters,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(
                      RikiMobileMetrics.minTouchTarget,
                      RikiMobileMetrics.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    foregroundColor: hasActive
                        ? AppColors.brandPrimaryPressed
                        : AppColors.textSecondary,
                    backgroundColor: hasActive
                        ? AppColors.brandSoft
                        : AppColors.surface,
                    side: BorderSide(
                      color: hasActive
                          ? AppColors.brandPrimaryPressed
                          : AppColors.border,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: Text(
                    hasActive ? 'Lọc ($activeFilterCount)' : 'Lọc',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
          if (activeTags.isNotEmpty) ...[
            const SizedBox(height: RikiMobileMetrics.chipGap),
            Wrap(
              spacing: RikiMobileMetrics.chipGap,
              runSpacing: 4,
              children: [
                for (final tag in activeTags)
                  _ActiveFilterTagChip(key: tag.key, tag: tag),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActiveFilterTagChip extends StatelessWidget {
  const _ActiveFilterTagChip({required this.tag, super.key});

  final RikiActiveFilterTag tag;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Bỏ lọc ${tag.label}',
      excludeSemantics: true,
      child: InkWell(
        onTap: tag.onRemove,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: RikiMobileMetrics.minTouchTarget,
          ),
          child: Center(
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
              decoration: BoxDecoration(
                color: AppColors.brandTint,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.brandBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tag.label,
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.brandStrong,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: AppColors.brandStrong,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet chuẩn di động: thanh kéo, tiêu đề + nút đóng, vùng cuộn nội
/// bộ, chân cố định tùy chọn và tôn trọng safe-area.
Future<T?> showRikiMobileSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  WidgetBuilder? footerBuilder,
  double maxHeightFactor = 0.88,
  bool useRootNavigator = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    useRootNavigator: useRootNavigator,
    backgroundColor: AppColors.surface,
    builder: (sheetContext) => RikiMobileSheetFrame(
      title: title,
      maxHeightFactor: maxHeightFactor,
      footer: footerBuilder?.call(sheetContext),
      child: builder(sheetContext),
    ),
  );
}

/// Khung nội dung của [showRikiMobileSheet]; dùng lại được trong sheet tùy biến.
class RikiMobileSheetFrame extends StatelessWidget {
  const RikiMobileSheetFrame({
    required this.title,
    required this.child,
    this.footer,
    this.maxHeightFactor = 0.88,
    super.key,
  });

  final String title;
  final Widget child;
  final Widget? footer;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * maxHeightFactor;
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RikiMobileMetrics.screenGutter,
                0,
                4,
                4,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTypography.sectionTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Đóng',
                    constraints: const BoxConstraints(
                      minWidth: RikiMobileMetrics.minTouchTarget,
                      minHeight: RikiMobileMetrics.minTouchTarget,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(child: child),
            if (footer != null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      RikiMobileMetrics.screenGutter,
                      12,
                      RikiMobileMetrics.screenGutter,
                      4,
                    ),
                    child: footer,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Một nhóm tiêu chí trong [showRikiFilterSheet].
@immutable
class RikiFilterSection<T> {
  const RikiFilterSection({
    required this.id,
    required this.title,
    required this.options,
    required this.value,
    required this.resetValue,
  });

  final String id;
  final String title;
  final List<RikiFilterOption<T>> options;
  final T value;
  final T resetValue;

  bool isSelected(Object? candidate, Object? option) => candidate == option;
}

/// FilterBottomSheet — các nhóm tiêu chí dạng chip to rõ, chân cố định
/// "Đặt lại" + "Xem kết quả". Trả về giá trị đã chọn theo `section.id`,
/// hoặc `null` khi người dùng đóng sheet mà không áp dụng.
Future<Map<String, Object?>?> showRikiFilterSheet({
  required BuildContext context,
  required List<RikiFilterSection<Object?>> sections,
  String title = 'Bộ lọc',
  Key? applyButtonKey,
  Key? resetButtonKey,
}) {
  return showModalBottomSheet<Map<String, Object?>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    useRootNavigator: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _RikiFilterSheet(
      title: title,
      sections: sections,
      applyButtonKey: applyButtonKey,
      resetButtonKey: resetButtonKey,
    ),
  );
}

class _RikiFilterSheet extends StatefulWidget {
  const _RikiFilterSheet({
    required this.title,
    required this.sections,
    this.applyButtonKey,
    this.resetButtonKey,
  });

  final String title;
  final List<RikiFilterSection<Object?>> sections;
  final Key? applyButtonKey;
  final Key? resetButtonKey;

  @override
  State<_RikiFilterSheet> createState() => _RikiFilterSheetState();
}

class _RikiFilterSheetState extends State<_RikiFilterSheet> {
  late final Map<String, Object?> _draft = <String, Object?>{
    for (final section in widget.sections) section.id: section.value,
  };

  @override
  Widget build(BuildContext context) {
    return RikiMobileSheetFrame(
      title: widget.title,
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: widget.resetButtonKey,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, RikiMobileMetrics.minTouchTarget),
              ),
              onPressed: () => setState(() {
                for (final section in widget.sections) {
                  _draft[section.id] = section.resetValue;
                }
              }),
              child: const Text('Đặt lại'),
            ),
          ),
          const SizedBox(width: RikiMobileMetrics.cardGap),
          Expanded(
            child: FilledButton(
              key: widget.applyButtonKey,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, RikiMobileMetrics.minTouchTarget),
              ),
              onPressed: () => Navigator.of(
                context,
              ).pop(Map<String, Object?>.of(_draft)),
              child: const Text('Xem kết quả'),
            ),
          ),
        ],
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          RikiMobileMetrics.screenGutter,
          4,
          RikiMobileMetrics.screenGutter,
          16,
        ),
        children: [
          for (final section in widget.sections) ...[
            Text(
              section.title,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: RikiMobileMetrics.chipGap,
              children: [
                for (final option in section.options)
                  RikiSelectableChip(
                    key: option.key,
                    label: option.label,
                    height: 40,
                    selected: _draft[section.id] == option.value,
                    onTap: () =>
                        setState(() => _draft[section.id] = option.value),
                  ),
              ],
            ),
            const SizedBox(height: RikiMobileMetrics.cardGap),
          ],
        ],
      ),
    );
  }
}

/// Segmented control 2–4 mục, chiều cao 44px.
class RikiSegmentedControl<T> extends StatelessWidget {
  const RikiSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<RikiChipItem<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: RikiMobileMetrics.minTouchTarget + 4,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          for (final segment in segments)
            Expanded(
              child: Semantics(
                button: true,
                selected: segment.value == selected,
                child: GestureDetector(
                  key: segment.key,
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(segment.value as T),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: segment.value == selected
                          ? AppColors.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.card - 2),
                      boxShadow: segment.value == selected
                          ? const [
                              BoxShadow(
                                color: AppColors.neutralShadow,
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      segment.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: segment.value == selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: segment.value == selected
                            ? AppColors.brandPrimaryPressed
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Khối thu/mở nhẹ (accordion) với tiêu đề chạm được 44px.
class RikiDisclosure extends StatefulWidget {
  const RikiDisclosure({
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.expandSignal = 0,
    this.leading,
    this.trailingLabel,
    this.headerKey,
    this.titleStyle,
    this.onExpansionChanged,
    this.headerPadding = const EdgeInsets.symmetric(vertical: 4),
    this.titleMaxLines,
    super.key,
  });

  final String title;
  final Widget child;
  final bool initiallyExpanded;
  final int expandSignal;
  final Widget? leading;
  final String? trailingLabel;
  final Key? headerKey;
  final TextStyle? titleStyle;
  final ValueChanged<bool>? onExpansionChanged;
  final EdgeInsetsGeometry headerPadding;

  /// Giới hạn số dòng tiêu đề (ví dụ banner một dòng); `null` = tự xuống dòng.
  final int? titleMaxLines;

  @override
  State<RikiDisclosure> createState() => _RikiDisclosureState();
}

class _RikiDisclosureState extends State<RikiDisclosure>
    with TickerProviderStateMixin {
  late bool _expanded = widget.initiallyExpanded;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: _expanded ? 1.0 : 0.0,
  )..addStatusListener((_) {
      if (mounted) setState(() {});
    });
  late final CurvedAnimation _sizeAnimation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void didUpdateWidget(covariant RikiDisclosure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expandSignal != oldWidget.expandSignal &&
        widget.initiallyExpanded &&
        !_expanded) {
      setState(() => _expanded = true);
      _animateExpansion(context);
    }
  }

  void _animateExpansion(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    _controller.duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    if (_expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _sizeAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          expanded: _expanded,
          child: InkWell(
            key: widget.headerKey,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            onTap: () {
              setState(() => _expanded = !_expanded);
              _animateExpansion(context);
              widget.onExpansionChanged?.call(_expanded);
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: RikiMobileMetrics.minTouchTarget,
              ),
              child: Padding(
                padding: widget.headerPadding,
                child: Row(
                  children: [
                    if (widget.leading != null) ...[
                      widget.leading!,
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: widget.titleMaxLines,
                        overflow: widget.titleMaxLines == null
                            ? null
                            : TextOverflow.ellipsis,
                        style:
                            widget.titleStyle ??
                            AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                      ),
                    ),
                    if (widget.trailingLabel != null) ...[
                      Text(
                        widget.trailingLabel!,
                        style: AppTypography.metadata.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_expanded || !_controller.isDismissed)
          ClipRect(
            child: SizeTransition(
              sizeFactor: _sizeAnimation,
              alignment: Alignment.topCenter,
              child: widget.child,
            ),
          )
        else
          const SizedBox(width: double.infinity),
      ],
    );
  }
}

/// Một nút trong [RikiCompactFormattingToolbar].
@immutable
class RikiFormattingAction {
  const RikiFormattingAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Key? key;
}

/// Thanh công cụ định dạng mảnh (icon + nhãn tiếng Việt) bám trên bàn phím.
class RikiCompactFormattingToolbar extends StatelessWidget {
  const RikiCompactFormattingToolbar({required this.actions, super.key});

  final List<RikiFormattingAction> actions;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        height: RikiMobileMetrics.minTouchTarget + 4,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            for (final action in actions)
              TextButton.icon(
                key: action.key,
                onPressed: action.onPressed,
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    RikiMobileMetrics.minTouchTarget,
                    RikiMobileMetrics.minTouchTarget,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  foregroundColor: AppColors.textSecondary,
                  textStyle: AppTypography.metadata.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                icon: Icon(action.icon, size: 18),
                label: Text(action.label),
              ),
          ],
        ),
      ),
    );
  }
}
