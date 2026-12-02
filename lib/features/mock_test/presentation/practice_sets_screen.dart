import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/catalog/application/jlpt_catalog_controller.dart';
import 'package:rikipath_mobile/features/mock_test/application/mock_test_controller.dart';
import 'package:rikipath_mobile/features/mock_test/application/mock_test_library_controller.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_v2.dart';

class PracticeSetsScreen extends ConsumerStatefulWidget {
  const PracticeSetsScreen({super.key});

  @override
  ConsumerState<PracticeSetsScreen> createState() => _PracticeSetsScreenState();
}

class _PracticeSetsScreenState extends ConsumerState<PracticeSetsScreen> {
  final TextEditingController _searchController = TextEditingController();
  int? _selectedLevelId;
  String _keyword = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openPracticeSet(PracticeSetSummary item) async {
    try {
      await ref.read(mockTestControllerProvider.future);
    } catch (_) {
      if (mounted) {
        ref
            .read(rikiToastServiceProvider.notifier)
            .error(title: context.l10n.mockLibraryOpenFailed);
      }
      return;
    }
    if (!mounted) return;
    final ok = ref
        .read(mockTestControllerProvider.notifier)
        .selectLibraryTest(item.toLiveSummary());
    if (!ok) {
      ref
          .read(rikiToastServiceProvider.notifier)
          .warning(title: context.l10n.mockLibraryActiveAttempt);
      return;
    }
    await context.push(AppRoutes.mockTest(item.id.toString()));
  }

  Future<void> _showPreview(PracticeSetSummary item) async {
    final repo = ref.read(mockTestV2RepositoryProvider);
    if (repo == null) {
      await _openPracticeSet(item);
      return;
    }
    PracticeSetPreview? preview;
    try {
      preview = await repo.loadPracticeSetPreview(item.id);
    } catch (_) {}
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space2,
          AppSpacing.space4,
          AppSpacing.space6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(preview?.title ?? item.title, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.space2),
            Text(
              '${preview?.jlptLevelName ?? item.jlptLevelName} • ${preview?.questionCount ?? item.questionCount} câu • ${preview?.timeLimitMinutes ?? item.timeLimitMinutes} phút',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.brandPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if ((preview?.description ?? item.description).isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(
                preview?.description ?? item.description,
                style: AppTypography.body,
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            RikiPrimaryButton(
              key: ValueKey<String>('practice_set_start_${item.id}'),
              label: item.activeAttemptId != null
                  ? 'Tiếp tục làm bài'
                  : context.l10n.startMockTest,
              onPressed: () {
                Navigator.of(sheetCtx).pop();
                _openPracticeSet(item);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final levels =
        (ref.watch(jlptCatalogControllerProvider).value ?? const [])
            .where((l) => l.level != JlptLevel.n1)
            .toList(growable: false);
    final filter = (levelId: _selectedLevelId, keyword: _keyword);
    final setsAsync = ref.watch(practiceSetsProvider(filter));

    return Scaffold(
      backgroundColor: AppColors.learnerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.learnerBackground,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => popOrGo(context, AppRoutes.practice),
        ),
        title: Text(context.l10n.practiceSetsTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space4,
              AppSpacing.space2,
            ),
            child: TextField(
              key: const ValueKey<String>('practice_sets_search_field'),
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (v) => setState(() => _keyword = v.trim()),
              decoration: InputDecoration(
                hintText: context.l10n.search,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _keyword = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          if (levels.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
                vertical: AppSpacing.space1,
              ),
              child: Row(
                children: [
                  FilterChip(
                    selected: _selectedLevelId == null,
                    label: Text(context.l10n.writingAll),
                    onSelected: (_) => setState(() => _selectedLevelId = null),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  for (final lvl in levels) ...[
                    FilterChip(
                      selected: _selectedLevelId == lvl.id,
                      label: Text(lvl.level.label),
                      onSelected: (_) =>
                          setState(() => _selectedLevelId = lvl.id),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                  ],
                ],
              ),
            ),
          Expanded(
            child: setsAsync.when(
              loading: () => const RikiSectionSkeleton(
                itemCount: 4,
                cardHeight: 84,
                showSearch: false,
                showFilters: false,
              ),
              error: (_, _) => RikiErrorState(
                title: context.l10n.mockLoadFailed,
                message: context.l10n.checkConnectionRetry,
                actionLabel: context.l10n.retry,
                onAction: () => ref.invalidate(practiceSetsProvider(filter)),
              ),
              data: (sets) {
                if (sets.isEmpty) {
                  return RikiEmptyState(
                    key: const ValueKey<String>('practice_sets_empty'),
                    icon: Icons.quiz_outlined,
                    title: context.l10n.practiceSetsTitle,
                    message: context.l10n.mockNoTestsAvailable,
                  );
                }
                return ListView.separated(
                  key: const ValueKey<String>('practice_sets_list'),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space4,
                    AppSpacing.space2,
                    AppSpacing.space4,
                    AppSpacing.space8,
                  ),
                  itemCount: sets.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.space3),
                  itemBuilder: (context, index) {
                    final item = sets[index];
                    return RikiCard(
                      key: ValueKey<String>('practice_set_card_${item.id}'),
                      onTap: () => _showPreview(item),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: AppTypography.cardTitle,
                                ),
                              ),
                              RikiStatusBadge(
                                label: item.jlptLevelName,
                                tone: RikiStatusTone.brand,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            '${item.questionCount} câu • ${item.timeLimitMinutes} phút',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (item.includedSkills.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.space2),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final s in item.includedSkills)
                                  RikiStatusBadge(
                                    label: s,
                                    tone: RikiStatusTone.info,
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
