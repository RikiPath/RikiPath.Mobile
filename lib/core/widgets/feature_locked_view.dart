import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/riki_buttons.dart';
import 'package:rikipath_mobile/core/widgets/riki_card.dart';
import 'package:rikipath_mobile/core/widgets/riki_status_badge.dart';

/// Shared Sakura lock/entitlement view used when a lesson or practice tool
/// requires an active plan or is temporarily unavailable.
class FeatureLockedView extends StatelessWidget {
  const FeatureLockedView({
    required this.title,
    required this.reason,
    required this.onViewPlans,
    this.featureBadge = 'Chưa mở quyền truy cập',
    this.actionLabel = 'Xem gói học',
    this.onSecondaryAction,
    this.secondaryLabel,
    this.isDisabled = false,
    this.compact = false,
    super.key,
  });

  final String title;
  final String reason;
  final String featureBadge;
  final String actionLabel;
  final VoidCallback onViewPlans;
  final VoidCallback? onSecondaryAction;
  final String? secondaryLabel;
  final bool isDisabled;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final card = RikiCard(
      key: const ValueKey<String>('feature_locked_view'),
      backgroundColor: AppColors.cardWarmWhite,
      borderColor: AppColors.warningBorder,
      padding: EdgeInsets.all(
        compact ? AppSpacing.space4 : AppSpacing.space5,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.warningBackground,
                foregroundColor: AppColors.warningText,
                child: Icon(
                  isDisabled
                      ? Icons.pause_circle_outline_rounded
                      : Icons.lock_outline_rounded,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    RikiStatusBadge(
                      label: featureBadge,
                      tone: isDisabled
                          ? RikiStatusTone.neutral
                          : RikiStatusTone.warning,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(title, style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.space2),
          Text(
            reason,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (!isDisabled) ...[
            const SizedBox(height: AppSpacing.space4),
            RikiPrimaryButton(
              key: const ValueKey<String>('feature_locked_view_plans_button'),
              label: actionLabel,
              leadingIcon: Icons.workspace_premium_outlined,
              onPressed: onViewPlans,
            ),
          ],
          if (onSecondaryAction != null && secondaryLabel != null) ...[
            const SizedBox(height: AppSpacing.space2),
            RikiSecondaryButton(
              label: secondaryLabel!,
              onPressed: onSecondaryAction,
            ),
          ],
        ],
      ),
    );

    if (compact) return card;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: card,
        ),
      ),
    );
  }
}

/// Shared dark tooltip with a downward pointer arrow, mirroring Web's `<Tooltip>`
/// for locked actions (triggered on hover and long press).
class RikiArrowTooltip extends StatelessWidget {
  const RikiArrowTooltip({
    required this.message,
    required this.child,
    this.preferBelow = false,
    super.key,
  });

  final String message;
  final Widget child;
  final bool preferBelow;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      preferBelow: preferBelow,
      verticalOffset: 10,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      textStyle: AppTypography.caption.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w500,
        height: 1.35,
      ),
      decoration: const ShapeDecoration(
        color: Color(0xFF2B2229),
        shape: _TooltipArrowShape(),
        shadows: AppShadows.cardSoft,
      ),
      child: child,
    );
  }
}

class _TooltipArrowShape extends ShapeBorder {
  const _TooltipArrowShape();

  static const double _arrowHeight = 6;
  static const double _arrowHalfWidth = 6;
  static const double _radius = 10;

  @override
  EdgeInsetsGeometry get dimensions =>
      const EdgeInsets.only(bottom: _arrowHeight);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final bubbleBottom = rect.bottom - _arrowHeight;
    final bubbleRect = Rect.fromLTRB(
      rect.left,
      rect.top,
      rect.right,
      bubbleBottom > rect.top ? bubbleBottom : rect.bottom,
    );
    final cx = rect.center.dx.clamp(
      bubbleRect.left + _radius + _arrowHalfWidth,
      bubbleRect.right - _radius - _arrowHalfWidth,
    );
    return Path()
      ..addRRect(
        RRect.fromRectAndRadius(bubbleRect, const Radius.circular(_radius)),
      )
      ..moveTo(cx - _arrowHalfWidth, bubbleRect.bottom - 0.5)
      ..lineTo(cx, rect.bottom)
      ..lineTo(cx + _arrowHalfWidth, bubbleRect.bottom - 0.5)
      ..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

const List<(IconData, String)> _creditUnlockBenefits = <(IconData, String)>[
  (Icons.auto_awesome_outlined, 'Chấm bài viết và bài nói bằng AI'),
  (
    Icons.track_changes_outlined,
    'Nhận điểm số và gợi ý sửa chi tiết',
  ),
  (Icons.bolt_rounded, 'Dùng chung ví lượt AI cho mọi kỹ năng'),
  (
    Icons.workspace_premium_outlined,
    'Chọn gói lượt AI phù hợp nhu cầu ôn luyện',
  ),
];

const List<(IconData, String)> _planUnlockBenefits = <(IconData, String)>[
  (Icons.menu_book_outlined, 'Toàn bộ bài học JLPT theo cấp độ'),
  (Icons.headphones_outlined, 'Bài nghe hiểu và đọc hiểu có luyện tập'),
  (Icons.bookmark_border_rounded, 'Lưu tiến độ học tập & đồng bộ ôn tập SRS'),
  (Icons.bolt_rounded, 'Lượt AI đi kèm theo từng gói'),
];

/// Opens the Sakura unlock popup modal matching Web's StudyUnlock modal.
Future<void> showFeatureUnlockDialog({
  required BuildContext context,
  required String featureLabel,
  required VoidCallback onBuyPlan,
  String? description,
  String? detail,
  bool isCreditLock = true,
  bool isDisabled = false,
  String? disabledMessage,
  IconData featureIcon = Icons.auto_awesome_outlined,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => _FeatureUnlockDialog(
      featureLabel: featureLabel,
      onBuyPlan: onBuyPlan,
      description: description,
      detail: detail,
      isCreditLock: isCreditLock,
      isDisabled: isDisabled,
      disabledMessage: disabledMessage,
      featureIcon: featureIcon,
    ),
  );
}

class _FeatureUnlockDialog extends StatelessWidget {
  const _FeatureUnlockDialog({
    required this.featureLabel,
    required this.onBuyPlan,
    required this.isCreditLock,
    required this.isDisabled,
    required this.featureIcon,
    this.description,
    this.detail,
    this.disabledMessage,
  });

  final String featureLabel;
  final VoidCallback onBuyPlan;
  final String? description;
  final String? detail;
  final bool isCreditLock;
  final bool isDisabled;
  final String? disabledMessage;
  final IconData featureIcon;

  @override
  Widget build(BuildContext context) {
    final modalTitle = isDisabled
        ? 'Tính năng đang tạm ngừng cung cấp'
        : isCreditLock
        ? 'Tính năng cần lượt AI'
        : 'Tính năng thuộc gói tự học';
    final badgeText = isDisabled
        ? 'TẠM NGỪNG HỆ THỐNG'
        : isCreditLock
        ? 'YÊU CẦU LƯỢT AI'
        : 'YÊU CẦU GÓI TỰ HỌC';
    final heading = isDisabled ? featureLabel : 'Mở khóa $featureLabel';
    final effectiveDescription = isDisabled
        ? (disabledMessage ??
              'Quản trị viên đã tạm ngừng tính năng này để bảo trì hoặc cập nhật.')
        : (description ??
              (isCreditLock
                  ? 'Bạn cần mua gói lượt AI để sử dụng tính năng này và nhận phản hồi chi tiết.'
                  : 'Bạn cần mua gói tự học để mở khóa tính năng này và bắt đầu học tập.'));
    final effectiveDetail = isDisabled
        ? 'Nội dung học tập của bạn được bảo toàn và sẽ mở lại sau khi hoàn tất cập nhật.'
        : (detail ??
              (isCreditLock
                  ? 'Mỗi lần chấm bài nói hoặc luyện viết đều dùng chung ví lượt AI của bạn.'
                  : 'Kho bài giảng từ vựng, ngữ pháp, đọc hiểu và nghe hiểu theo cấp độ JLPT.'));
    final benefits = isCreditLock ? _creditUnlockBenefits : _planUnlockBenefits;
    final footnote = isCreditLock
        ? 'Lượt AI được cộng vào tài khoản ngay sau khi thanh toán thành công.'
        : 'Quyền truy cập sẽ được kích hoạt ngay sau khi thanh toán thành công.';

    return Dialog(
      key: const ValueKey<String>('feature_unlock_dialog'),
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space5,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space5,
                AppSpacing.space3,
                AppSpacing.space2,
                AppSpacing.space3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(modalTitle, style: AppTypography.cardTitle),
                  ),
                  IconButton(
                    key: const ValueKey<String>('feature_unlock_dialog_close'),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    tooltip: 'Đóng',
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.space5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFFFF4F7),
                                  Color(0xFFFFE5EE),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFF6C6D5),
                              ),
                            ),
                            child: Icon(
                              isDisabled
                                  ? Icons.pause_circle_outline_rounded
                                  : Icons.lock_rounded,
                              size: 32,
                              color: isDisabled
                                  ? AppColors.warningText
                                  : AppColors.brandPrimary,
                            ),
                          ),
                          Positioned(
                            right: -6,
                            bottom: -6,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFF3CED9),
                                ),
                                boxShadow: AppShadows.sakuraSubtle,
                              ),
                              child: Icon(
                                featureIcon,
                                size: 15,
                                color: AppColors.brandPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDisabled
                              ? AppColors.warningBackground
                              : const Color(0xFFFFF0F4),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: isDisabled
                                ? AppColors.warningBorder
                                : const Color(0xFFF7CEDB),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isDisabled
                                  ? Icons.pause_circle_outline_rounded
                                  : Icons.lock_outline_rounded,
                              size: 13,
                              color: isDisabled
                                  ? AppColors.warningText
                                  : AppColors.brandPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              badgeText,
                              style: AppTypography.badgeText.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: isDisabled
                                    ? AppColors.warningText
                                    : AppColors.brandPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Text(heading, style: AppTypography.sectionTitle),
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      effectiveDescription,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      effectiveDetail,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    if (!isDisabled) ...[
                      const SizedBox(height: AppSpacing.space4),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final twoCols = constraints.maxWidth >= 320;
                          final cardWidth = twoCols
                              ? (constraints.maxWidth - 8) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final benefit in benefits)
                                SizedBox(
                                  width: cardWidth,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.cardWarmWhite,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          benefit.$1,
                                          size: 16,
                                          color: AppColors.brandPrimary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            benefit.$2,
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                  height: 1.35,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF7F8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                footnote,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                AppSpacing.space3,
                AppSpacing.space4,
                AppSpacing.space3,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isDisabled)
                    FilledButton(
                      key: const ValueKey<String>('feature_unlock_dialog_ack'),
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brandPrimary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.button),
                        ),
                      ),
                      child: const Text('Đã hiểu'),
                    )
                  else ...[
                    OutlinedButton(
                      key: const ValueKey<String>(
                        'feature_unlock_dialog_cancel',
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.button),
                        ),
                      ),
                      child: const Text('Để sau'),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    FilledButton(
                      key: const ValueKey<String>('feature_unlock_dialog_buy'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        onBuyPlan();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.brandPrimary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.button),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Mua gói ngay'),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
