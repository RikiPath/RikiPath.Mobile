import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';

/// Option item for [RikiFilterDropdown].
@immutable
class RikiFilterOption<T> {
  const RikiFilterOption({
    required this.value,
    required this.label,
    this.key,
  });

  final T value;
  final String label;
  final Key? key;
}

/// Compact Sakura-styled dropdown filter replacing overflowing horizontal chip
/// bars across Learner discovery, hub, and library screens.
class RikiFilterDropdown<T> extends StatelessWidget {
  const RikiFilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.isActive = false,
    this.prefixIcon,
    super.key,
  });

  final String label;
  final T value;
  final List<RikiFilterOption<T>> options;
  final ValueChanged<T> onChanged;
  final bool isActive;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final hasCurrent = options.any((o) => o.value == value);
    final T? resolvedValue = hasCurrent
        ? value
        : (options.isNotEmpty ? options.first.value : null);

    final borderColor = isActive
        ? AppColors.brandPrimary
        : AppColors.cardBorderMuted;
    final fillColor = isActive ? AppColors.brandTint : AppColors.surface;

    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTypography.metadata.copyWith(
          color: isActive ? AppColors.brandPrimary : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        filled: true,
        fillColor: fillColor,
        isDense: true,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(
                prefixIcon,
                size: 16,
                color: isActive
                    ? AppColors.brandPrimary
                    : AppColors.textSecondary,
              ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: 6,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(
            color: borderColor,
            width: isActive ? 1.4 : 1.0,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(
            color: AppColors.brandPrimary,
            width: 1.5,
          ),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: resolvedValue,
          isExpanded: true,
          isDense: true,
          borderRadius: BorderRadius.circular(AppRadius.input),
          dropdownColor: AppColors.surface,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: isActive ? AppColors.brandPrimary : AppColors.textSecondary,
          ),
          style: AppTypography.bodySmall.copyWith(
            color: isActive ? AppColors.brandPrimary : AppColors.textPrimary,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
          items: options
              .map(
                (opt) => DropdownMenuItem<T>(
                  key: opt.key,
                  value: opt.value,
                  child: Text(
                    opt.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: (next) {
            if (next is T && next != value) {
              onChanged(next);
            }
          },
        ),
      ),
    );
  }
}

/// Responsive 2-column grid for placing multiple [RikiFilterDropdown] controls
/// cleanly without horizontal overflow on narrow mobile screens.
class RikiFilterGrid extends StatelessWidget {
  const RikiFilterGrid({
    required this.children,
    this.spacing = AppSpacing.space2,
    super.key,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final twoColumnWidth = maxWidth > 260
            ? (maxWidth - spacing) / 2
            : maxWidth;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing + 2,
          children: [
            for (var i = 0; i < children.length; i++)
              SizedBox(
                width:
                    children.length == 1 ||
                        (children.length.isOdd && i == children.length - 1)
                    ? maxWidth
                    : twoColumnWidth,
                child: children[i],
              ),
          ],
        );
      },
    );
  }
}
