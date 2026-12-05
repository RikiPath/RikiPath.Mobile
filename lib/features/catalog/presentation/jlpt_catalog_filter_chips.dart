import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/jlpt_badge.dart';
import 'package:rikipath_mobile/core/widgets/riki_filter_dropdown.dart';
import 'package:rikipath_mobile/core/widgets/sakura_loading.dart';
import 'package:rikipath_mobile/features/catalog/domain/jlpt_level_catalog.dart';

class JlptCatalogFilterChips extends StatelessWidget {
  const JlptCatalogFilterChips({
    required this.catalog,
    required this.selected,
    required this.onSelected,
    required this.onRetry,
    required this.keyPrefix,
    this.includeJlptPrefix = true,
    super.key,
  });

  final AsyncValue<List<JlptLevelCatalogItem>> catalog;
  final JlptLevelCatalogItem? selected;
  final ValueChanged<JlptLevelCatalogItem?> onSelected;
  final VoidCallback onRetry;
  final String keyPrefix;
  final bool includeJlptPrefix;

  @override
  Widget build(BuildContext context) {
    return catalog.when(
      loading: () => SizedBox(
        key: ValueKey<String>('${keyPrefix}_loading'),
        height: 40,
        child: const Center(
          child: SakuraLoadingIndicator(size: 20),
        ),
      ),
      error: (_, _) => Padding(
        key: ValueKey<String>('${keyPrefix}_error'),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.jlptCatalogLoadFailed,
                style: AppTypography.metadata.copyWith(color: AppColors.error),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ),
      ),
      data: (levels) {
        final supportedLevels = levels
            .where((level) => level.level != JlptLevel.n1)
            .toList(growable: false);
        if (supportedLevels.isEmpty) {
          return Padding(
            key: ValueKey<String>('${keyPrefix}_empty'),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
            child: Text(
              context.l10n.jlptCatalogEmpty,
              style: AppTypography.metadata,
            ),
          );
        }
        return Padding(
          key: ValueKey<String>('${keyPrefix}_loaded'),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: RikiFilterDropdown<int?>(
            key: ValueKey<String>('${keyPrefix}_dropdown'),
            label: Localizations.localeOf(context).languageCode == 'ja'
                ? 'JLPTレベル'
                : 'Cấp độ JLPT',
            value: selected?.id,
            isActive: selected != null,
            options: <RikiFilterOption<int?>>[
              RikiFilterOption<int?>(
                key: ValueKey<String>('${keyPrefix}_all'),
                value: null,
                label: context.l10n.all,
              ),
              for (final level in supportedLevels)
                RikiFilterOption<int?>(
                  key: ValueKey<String>(
                    '${keyPrefix}_${level.code.toLowerCase()}',
                  ),
                  value: level.id,
                  label: includeJlptPrefix ? 'JLPT ${level.code}' : level.code,
                ),
            ],
            onChanged: (levelId) {
              if (levelId == null) {
                onSelected(null);
                return;
              }
              final match = supportedLevels
                  .where((item) => item.id == levelId)
                  .firstOrNull;
              onSelected(match);
            },
          ),
        );
      },
    );
  }
}
