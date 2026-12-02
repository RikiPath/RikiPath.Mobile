import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_attempt_comparison.dart';

class PlacementComparisonCard extends StatelessWidget {
  const PlacementComparisonCard({
    required this.comparison,
    super.key,
  });

  final PlacementAttemptComparison comparison;

  @override
  Widget build(BuildContext context) {
    final delta = comparison.deltaPercent;
    final deltaLabel =
        '${delta > 0 ? '+' : ''}${delta.toStringAsFixed(0)} đpt';
    final deltaColor = delta > 0
        ? AppColors.success
        : delta < 0
        ? AppColors.error
        : AppColors.textSecondary;

    return RikiCard(
      key: const ValueKey<String>('placement_comparison_card'),
      borderColor: AppColors.brandBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.compare_arrows_rounded,
                size: 20,
                color: AppColors.brandStrong,
              ),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(
                  'So sánh Lần 1 vs Lần 2',
                  style: AppTypography.cardTitle,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space2,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandTint,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  deltaLabel,
                  style: AppTypography.metadata.copyWith(
                    color: deltaColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          Row(
            children: [
              Expanded(
                child: _AttemptScorePill(
                  label: 'Lần 1',
                  scorePercent: comparison.firstPercent,
                  correct: comparison.firstCorrect,
                  total: comparison.firstTotal,
                  highlighted: false,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: _AttemptScorePill(
                  label: 'Lần 2',
                  scorePercent: comparison.secondPercent,
                  correct: comparison.secondCorrect,
                  total: comparison.secondTotal,
                  highlighted: true,
                ),
              ),
            ],
          ),
          if (!comparison.comparable) ...[
            const SizedBox(height: AppSpacing.space3),
            Text(
              'Hai lượt chưa có cấp độ và kỹ năng được chấm chung để so sánh chi tiết.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ] else if (comparison.rows.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space3),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.space3),
            for (final row in comparison.rows)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${row.skillName} (${row.levelCode})',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Lần 1: ${row.firstCorrect}/${row.firstTotal} (${row.firstPercent.toStringAsFixed(0)}%)  →  '
                            'Lần 2: ${row.secondCorrect}/${row.secondTotal} (${row.secondPercent.toStringAsFixed(0)}%)',
                            style: AppTypography.metadata.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${row.deltaPercent > 0 ? '+' : ''}${row.deltaPercent.toStringAsFixed(0)} đpt',
                      style: AppTypography.metadata.copyWith(
                        fontWeight: FontWeight.w700,
                        color: row.deltaPercent > 0
                            ? AppColors.success
                            : row.deltaPercent < 0
                            ? AppColors.error
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _AttemptScorePill extends StatelessWidget {
  const _AttemptScorePill({
    required this.label,
    required this.scorePercent,
    required this.correct,
    required this.total,
    required this.highlighted,
  });

  final String label;
  final double scorePercent;
  final int correct;
  final int total;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space3),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.brandTint : AppColors.learnerBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted ? AppColors.brandBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.metadata.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${scorePercent.toStringAsFixed(0)}%',
            style: AppTypography.sectionTitle.copyWith(
              color: highlighted ? AppColors.brandStrong : AppColors.textPrimary,
            ),
          ),
          Text(
            '$correct/$total câu đúng',
            style: AppTypography.metadata.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
