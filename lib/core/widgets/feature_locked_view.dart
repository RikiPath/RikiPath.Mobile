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
