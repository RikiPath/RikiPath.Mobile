import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/locale_controller.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/domain/srs_v2.dart';

final srsV2RepositoryProvider = Provider<SrsV2Repository?>((ref) {
  final repo = ref.watch(dailyReviewRepositoryProvider);
  return repo is SrsV2Repository ? repo as SrsV2Repository : null;
});

enum SrsV2WorkspaceTab { overview, study, cards }

class SrsV2WorkspaceState {
  const SrsV2WorkspaceState({
    this.summary = const SrsSummary(),
    this.preferences = const SrsUserPreferences(),
    this.cardsPage = const SrsCardLibraryPage(),
    this.templates = const <SrsTemplateItem>[],
    this.activeSession,
    this.activeQueue = const <SrsCardItem>[],
    this.currentIndex = 0,
    this.isAnswerRevealed = false,
    this.selectedMode = SrsStudyMode.flip,
    this.sessionKind = SrsSessionKind.scheduled,
    this.activeTab = SrsV2WorkspaceTab.overview,
    this.lastOutcome,
    this.isBusy = false,
    this.error,
  });

  final SrsSummary summary;
  final SrsUserPreferences preferences;
  final SrsCardLibraryPage cardsPage;
  final List<SrsTemplateItem> templates;
  final SrsReviewSession? activeSession;
  final List<SrsCardItem> activeQueue;
  final int currentIndex;
  final bool isAnswerRevealed;
  final SrsStudyMode selectedMode;
  final SrsSessionKind sessionKind;
  final SrsV2WorkspaceTab activeTab;
  final SrsSubmitOutcomeV2? lastOutcome;
  final bool isBusy;
  final String? error;

  SrsCardItem? get currentCard =>
      currentIndex < activeQueue.length ? activeQueue[currentIndex] : null;

  bool get isSessionFinished =>
      activeSession != null && activeQueue.isNotEmpty && currentIndex >= activeQueue.length;

  SrsV2WorkspaceState copyWith({
    SrsSummary? summary,
    SrsUserPreferences? preferences,
    SrsCardLibraryPage? cardsPage,
    List<SrsTemplateItem>? templates,
    SrsReviewSession? activeSession,
    bool clearActiveSession = false,
    List<SrsCardItem>? activeQueue,
    int? currentIndex,
    bool? isAnswerRevealed,
    SrsStudyMode? selectedMode,
    SrsSessionKind? sessionKind,
    SrsV2WorkspaceTab? activeTab,
    SrsSubmitOutcomeV2? lastOutcome,
    bool clearLastOutcome = false,
    bool? isBusy,
    String? error,
    bool clearError = false,
  }) {
    return SrsV2WorkspaceState(
      summary: summary ?? this.summary,
      preferences: preferences ?? this.preferences,
      cardsPage: cardsPage ?? this.cardsPage,
      templates: templates ?? this.templates,
      activeSession: clearActiveSession
          ? null
          : (activeSession ?? this.activeSession),
      activeQueue: activeQueue ?? this.activeQueue,
      currentIndex: currentIndex ?? this.currentIndex,
      isAnswerRevealed: isAnswerRevealed ?? this.isAnswerRevealed,
      selectedMode: selectedMode ?? this.selectedMode,
      sessionKind: sessionKind ?? this.sessionKind,
      activeTab: activeTab ?? this.activeTab,
      lastOutcome: clearLastOutcome ? null : (lastOutcome ?? this.lastOutcome),
      isBusy: isBusy ?? this.isBusy,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final srsV2ControllerProvider =
    AsyncNotifierProvider<SrsV2Controller, SrsV2WorkspaceState>(
      SrsV2Controller.new,
      retry: (_, _) => null,
    );

class SrsV2Controller extends AsyncNotifier<SrsV2WorkspaceState> {
  SrsV2Repository? get _repo => ref.read(srsV2RepositoryProvider);
  DateTime? _cardStartedAt;

  @override
  Future<SrsV2WorkspaceState> build() async {
    ref.watch(authenticatedUserIdProvider);
    final repo = ref.watch(srsV2RepositoryProvider);
    if (repo == null) return const SrsV2WorkspaceState();
    return _loadInitial(repo);
  }

  Future<SrsV2WorkspaceState> _loadInitial(
    SrsV2Repository repo, {
    SrsV2WorkspaceState? base,
  }) async {
    final summaryFuture = repo.loadSummary();
    final prefsFuture = repo.loadPreferences();
    final cardsFuture = repo.loadCards(pageSize: 30);
    final activeFuture = repo.loadActiveSession();
    final templatesFuture = repo.loadPublishedTemplates().catchError(
      (_) => const <SrsTemplateItem>[],
    );

    final summary = await summaryFuture;
    final prefs = await prefsFuture;
    final cards = await cardsFuture;
    final active = await activeFuture;
    final templates = await templatesFuture;

    final seedMode = base?.selectedMode ?? prefs.preferredReviewMode;
    return (base ?? const SrsV2WorkspaceState()).copyWith(
      summary: summary,
      preferences: prefs,
      cardsPage: cards,
      templates: templates,
      selectedMode: seedMode,
      activeSession: active,
      clearActiveSession: active == null,
      activeQueue: active?.pendingItems ?? const <SrsCardItem>[],
      currentIndex: 0,
      isAnswerRevealed: false,
      isBusy: false,
      clearError: true,
    );
  }

  Future<void> refresh() async {
    final repo = _repo;
    if (repo == null) return;
    _cardsPageNumber = 1;
    final current = state.value ?? const SrsV2WorkspaceState();
    state = const AsyncLoading<SrsV2WorkspaceState>();
    state = await AsyncValue.guard(() => _loadInitial(repo, base: current));
    ref.invalidate(sidebarCountersProvider);
    ref.invalidate(dailyReviewControllerProvider);
  }

  void selectTab(SrsV2WorkspaceTab tab) {
    final current = state.value;
    if (current == null || current.activeTab == tab) return;
    state = AsyncData(current.copyWith(activeTab: tab, clearError: true));
  }

  void selectStudyMode(SrsStudyMode mode) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(selectedMode: mode));
  }

  void selectSessionKind(SrsSessionKind kind) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(sessionKind: kind));
  }

  Future<void> startOrResumeSession({SrsSessionKind? kindOverride}) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null || current.isBusy) return;
    final targetKind = kindOverride ?? current.sessionKind;
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      final session = await repo.startSession(
        studyMode: current.selectedMode,
        sessionKind: targetKind,
      );
      _cardStartedAt = DateTime.now().toUtc();
      state = AsyncData(
        (state.value ?? current).copyWith(
          sessionKind: targetKind,
          activeSession: session,
          activeQueue: session.pendingItems,
          currentIndex: 0,
          isAnswerRevealed: false,
          activeTab: SrsV2WorkspaceTab.study,
          clearLastOutcome: true,
          isBusy: false,
        ),
      );
    } catch (error) {
      _publishError(current, error);
    }
  }

  void revealCurrentAnswer() {
    final current = state.value;
    if (current == null || current.currentCard == null) return;
    state = AsyncData(current.copyWith(isAnswerRevealed: true));
  }

  Future<void> submitCardAnswer({
    required int quality,
    String? userAnswer,
  }) async {
    final repo = _repo;
    final current = state.value;
    final card = current?.currentCard;
    if (repo == null || current == null || card == null || current.isBusy) {
      return;
    }
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      final elapsedMs = _cardStartedAt == null
          ? null
          : DateTime.now().toUtc().difference(_cardStartedAt!).inMilliseconds;
      final outcome = await repo.submitV2Result(
        reviewCardId: card.reviewCardId,
        quality: quality,
        studyMode: card.assignedStudyMode,
        userAnswer: userAnswer,
        responseTimeMs: elapsedMs,
        sessionKey: current.activeSession?.sessionKey,
      );
      final updatedQueue = <SrsCardItem>[...current.activeQueue];
      if (outcome.shouldRepeatInSession) {
        updatedQueue.add(card);
      }
      _cardStartedAt = DateTime.now().toUtc();
      state = AsyncData(
        current.copyWith(
          activeQueue: updatedQueue,
          currentIndex: current.currentIndex + 1,
          isAnswerRevealed: false,
          lastOutcome: outcome,
          isBusy: false,
        ),
      );
      ref.invalidate(sidebarCountersProvider);
      ref.invalidate(learnerAnalyticsControllerProvider);
      ref.invalidate(dailyReviewControllerProvider);
    } catch (error) {
      _publishError(current, error);
    }
  }

  Future<void> finishCurrentSession() async {
    final repo = _repo;
    final current = state.value;
    final key = current?.activeSession?.sessionKey;
    if (repo == null || current == null || key == null || key.isEmpty) return;
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      await repo.finishSession(key);
      final reloaded = await _loadInitial(
        repo,
        base: current.copyWith(activeTab: SrsV2WorkspaceTab.overview),
      );
      state = AsyncData(reloaded.copyWith(clearActiveSession: true));
      ref.invalidate(sidebarCountersProvider);
    } catch (error) {
      _publishError(current, error);
    }
  }

  Future<void> savePreferences(SrsUserPreferences updated) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      final saved = await repo.updatePreferences(updated);
      final summary = await repo.loadSummary();
      state = AsyncData(
        (state.value ?? current).copyWith(
          preferences: saved,
          summary: summary,
          selectedMode: saved.preferredReviewMode,
          isBusy: false,
        ),
      );
    } catch (error) {
      _publishError(current, error);
    }
  }

  Future<void> toggleCardSuspended(SrsCardItem item) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      if (item.isSuspended) {
        await repo.resumeCard(item.reviewCardId);
      } else {
        await repo.suspendCard(item.reviewCardId);
      }
      final cards = await repo.loadCards(
        search: _searchQuery,
        pageSize: 30 * _cardsPageNumber,
      );
      final summary = await repo.loadSummary();
      state = AsyncData(
        (state.value ?? current).copyWith(
          cardsPage: cards,
          summary: summary,
          isBusy: false,
        ),
      );
      ref.invalidate(sidebarCountersProvider);
      ref.invalidate(dailyReviewControllerProvider);
    } catch (error) {
      _publishError(current, error);
    }
  }

  Future<void> deleteCard(int cardId) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      await repo.deleteCard(cardId);
      final cards = await repo.loadCards(
        search: _searchQuery,
        pageSize: 30 * _cardsPageNumber,
      );
      final summary = await repo.loadSummary();
      state = AsyncData(
        (state.value ?? current).copyWith(
          cardsPage: cards,
          summary: summary,
          isBusy: false,
        ),
      );
      ref.invalidate(sidebarCountersProvider);
      ref.invalidate(dailyReviewControllerProvider);
    } catch (error) {
      _publishError(current, error);
    }
  }

  Future<void> createCustomCard({
    required String frontText,
    required String backText,
    String? reading,
    String? personalNote,
  }) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      await repo.createCustomCard(
        frontText: frontText,
        backText: backText,
        reading: reading,
        personalNote: personalNote,
      );
      _cardsPageNumber = 1;
      final cards = await repo.loadCards(search: _searchQuery, pageSize: 30);
      final summary = await repo.loadSummary();
      state = AsyncData(
        (state.value ?? current).copyWith(
          cardsPage: cards,
          summary: summary,
          isBusy: false,
        ),
      );
      ref.invalidate(sidebarCountersProvider);
      ref.invalidate(dailyReviewControllerProvider);
    } catch (error) {
      _publishError(current, error);
    }
  }

  String _searchQuery = '';
  int _cardsPageNumber = 1;

  String get searchQuery => _searchQuery;

  Future<void> searchCards(String query) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    _searchQuery = query.trim();
    _cardsPageNumber = 1;
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      final cards = await repo.loadCards(
        search: _searchQuery,
        page: 1,
        pageSize: 30,
      );
      state = AsyncData(
        (state.value ?? current).copyWith(cardsPage: cards, isBusy: false),
      );
    } catch (error) {
      _publishError(current, error);
    }
  }

  Future<void> loadMoreCards() async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null || current.isBusy) return;
    if (current.cardsPage.items.length >= current.cardsPage.totalCount) return;
    final nextPage = _cardsPageNumber + 1;
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      final next = await repo.loadCards(
        search: _searchQuery,
        page: nextPage,
        pageSize: 30,
      );
      final seenIds = <int>{
        for (final item in current.cardsPage.items) item.reviewCardId,
      };
      final merged = <SrsCardItem>[
        ...current.cardsPage.items,
        for (final item in next.items)
          if (seenIds.add(item.reviewCardId)) item,
      ];
      _cardsPageNumber = nextPage;
      state = AsyncData(
        (state.value ?? current).copyWith(
          cardsPage: SrsCardLibraryPage(
            totalCount: next.totalCount > merged.length
                ? next.totalCount
                : merged.length,
            items: merged,
          ),
          isBusy: false,
        ),
      );
    } catch (error) {
      _publishError(current, error);
    }
  }

  Future<void> enrollTemplate(SrsTemplateItem template) async {
    final repo = _repo;
    final current = state.value;
    if (repo == null || current == null) return;
    state = AsyncData(current.copyWith(isBusy: true, clearError: true));
    try {
      await repo.enrollTemplate(template);
      final cards = await repo.loadCards(
        search: _searchQuery,
        pageSize: 30 * _cardsPageNumber,
      );
      final summary = await repo.loadSummary();
      final templates = await repo.loadPublishedTemplates();
      state = AsyncData(
        (state.value ?? current).copyWith(
          cardsPage: cards,
          summary: summary,
          templates: templates,
          isBusy: false,
        ),
      );
      ref.invalidate(sidebarCountersProvider);
      ref.invalidate(dailyReviewControllerProvider);
    } catch (error) {
      _publishError(current, error);
    }
  }

  void _publishError(SrsV2WorkspaceState base, Object error) {
    state = AsyncData(
      base.copyWith(
        isBusy: false,
        error: appErrorMessage(error, ref.read(appLocalizationsProvider)),
      ),
    );
  }
}
