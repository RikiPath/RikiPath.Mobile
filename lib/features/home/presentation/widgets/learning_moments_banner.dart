import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/home/application/learning_moments_controller.dart';
import 'package:rikipath_mobile/features/home/domain/learning_moment.dart';

/// Non-blocking celebration card shown on Home when the server reports an
/// unclaimed [LearningMoment]. Atomically claims on tap before navigating.
class LearningMomentsBanner extends StatefulWidget {
  const LearningMomentsBanner({
    required this.moment,
    required this.onClaimAndOpen,
    required this.onDismiss,
    super.key,
  });

  final LearningMoment moment;
  final Future<void> Function(LearningMoment moment) onClaimAndOpen;
  final Future<void> Function(LearningMoment moment) onDismiss;

  @override
  State<LearningMomentsBanner> createState() => _LearningMomentsBannerState();
}

class _LearningMomentsBannerState extends State<LearningMomentsBanner> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final descriptor = describeLearningMoment(widget.moment);
    if (descriptor == null) return const SizedBox.shrink();

    return Container(
      key: ValueKey<String>('learning_moment_card_${widget.moment.occurrenceKey}'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        gradient: AppColors.sakuraHeroGradient,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.brandBorder, width: 1.2),
        boxShadow: AppShadows.sakuraSubtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: const Icon(
                  Icons.celebration_rounded,
                  color: AppColors.brandStrong,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      descriptor.eyebrow,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.brandStrong,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      descriptor.title,
                      style: AppTypography.cardTitle.copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Để sau',
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        try {
                          await widget.onDismiss(widget.moment);
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            descriptor.description,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (descriptor.chips.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space1,
              children: descriptor.chips
                  .map(
                    (chip) => RikiStatusBadge(
                      label: chip,
                      tone: RikiStatusTone.brand,
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          const SizedBox(height: AppSpacing.space3),
          RikiPrimaryButton(
            label: descriptor.ctaLabel,
            trailingIcon: Icons.arrow_forward_rounded,
            isLoading: _busy,
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    try {
                      await widget.onClaimAndOpen(widget.moment);
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
          ),
        ],
      ),
    );
  }
}
