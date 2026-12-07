import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/speech/application/speech_controller.dart';
import 'package:rikipath_mobile/features/speech/data/speech_audio_repository.dart';
import 'package:rikipath_mobile/features/speech/domain/speech_session.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';
import 'package:rikipath_mobile/features/writing_practice/domain/essay_writing.dart';

class SpeechToTextScreen extends ConsumerStatefulWidget {
  const SpeechToTextScreen({super.key});

  @override
  ConsumerState<SpeechToTextScreen> createState() => _SpeechToTextScreenState();
}

class _SpeechToTextScreenState extends ConsumerState<SpeechToTextScreen>
    with WidgetsBindingObserver {
  late final SpeechController _speechController;
  bool _grading = false;
  EssayWritingResult? _gradingResult;
  String? _gradeError;
  bool _subscriptionRequired = false;

  // Uploaded recording (emulators have no real microphone): transcribed server-side
  // and graded with the audio itself, like Web.
  static const int _maxUploadBytes = 10 * 1024 * 1024;
  static final RegExp _japaneseScript = RegExp(r'[぀-ヿ㐀-鿿]');
  Uint8List? _uploadBytes;
  String? _uploadName;
  String? _uploadTranscript;
  bool _transcribing = false;
  String? _uploadError;

  @override
  void initState() {
    super.initState();
    _speechController = ref.read(speechControllerProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      unawaited(_speechController.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_speechController.stop());
    super.dispose();
  }

  /// Optional learner study level sent to the backend when available; AI grading
  /// does not require a selected JLPT goal.
  int? _learnerLevelId() {
    final profile = ref.read(userProfileControllerProvider).value?.profile;
    final preferred =
        profile?.targetJlptLevelId ?? profile?.currentStudyLevelId;
    return preferred != null && preferred > 0 ? preferred : null;
  }

  void _showAiUnlockModal(ResolvedFeatureAccess access) {
    showFeatureUnlockDialog(
      context: context,
      featureLabel: context.l10n.practiceSpeechTitle,
      isCreditLock: !access.isDisabled,
      isDisabled: access.isDisabled,
      disabledMessage: access.lockReason,
      featureIcon: Icons.record_voice_over_outlined,
      onBuyPlan: () => context.push(AppRoutes.profileSubscriptions),
    );
  }

  Future<void> _grade(String text) async {
    final levelId = _learnerLevelId();
    if (_grading || text.trim().isEmpty) return;
    setState(() {
      _grading = true;
      _gradeError = null;
      _subscriptionRequired = false;
    });
    try {
      final repository = ref.read(speechAudioRepositoryProvider);
      final uploadBytes =
          _uploadBytes ?? ref.read(speechControllerProvider).recordedWavBytes;
      final uploadFileName = _uploadBytes != null
          ? (_uploadName ?? 'speaking.wav')
          : 'speaking-practice.wav';
      final result = uploadBytes != null
          ? await repository.gradeAudio(
              bytes: uploadBytes,
              fileName: uploadFileName,
              certificateLevelId: levelId,
            )
          : await repository.gradeTranscript(
              certificateLevelId: levelId,
              textContent: text,
              topic: '',
            );
      if (!mounted) return;
      ref.invalidate(learnerAnalyticsControllerProvider);
      ref.invalidate(learnerStudyHistoryProvider);
      ref.invalidate(studyAccessProvider);
      setState(() => _gradingResult = result);
    } catch (error) {
      if (!mounted) return;
      final isGate = isSubscriptionOrAiGateError(error);
      if (isGate) {
        ref.invalidate(studyAccessProvider);
      }
      setState(() {
        _subscriptionRequired = isGate;
        _gradeError = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Không chấm điểm bài nói được lúc này.',
        );
      });
      if (isGate) {
        _showAiUnlockModal(
          resolveFeatureAccess(
            ref.read(studyAccessProvider).value,
            'AI_SPEAKING',
            creditKey: 'speaking',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _grading = false);
    }
  }

  Future<void> _uploadAudio() async {
    if (_transcribing || _grading) return;
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['mp3', 'wav', 'm4a', 'aac', 'webm', 'ogg'],
    );
    if (picked == null || !mounted) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    if (bytes.length > _maxUploadBytes) {
      setState(
        () => _uploadError =
            'Tệp ghi âm vượt quá 10 MB. Vui lòng chọn tệp ngắn hơn.',
      );
      return;
    }
    _recordAgain();
    setState(() {
      _uploadBytes = bytes;
      _uploadName = picked.name;
      _transcribing = true;
    });
    try {
      final text = await ref
          .read(speechAudioRepositoryProvider)
          .transcribeAudio(bytes: bytes, fileName: picked.name);
      if (!mounted) return;
      if (!_japaneseScript.hasMatch(text)) {
        setState(() {
          _uploadBytes = null;
          _uploadName = null;
          _uploadError = 'Chưa nhận diện được nội dung giọng nói';
        });
        return;
      }
      setState(() => _uploadTranscript = text);
    } catch (error) {
      if (!mounted) return;
      final isGate = isSubscriptionOrAiGateError(error);
      if (isGate) {
        ref.invalidate(studyAccessProvider);
      }
      setState(() {
        _uploadBytes = null;
        _uploadName = null;
        _subscriptionRequired = isGate;
        _uploadError = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Không nhận diện được tệp ghi âm lúc này.',
        );
      });
      if (isGate) {
        _showAiUnlockModal(
          resolveFeatureAccess(
            ref.read(studyAccessProvider).value,
            'AI_SPEAKING',
            creditKey: 'speaking',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _transcribing = false);
    }
  }

  int _speakingCost() {
    if (!_hasSpeechApiClient(ref)) return 1;
    final cost = resolveFeatureAccess(
      ref.watch(studyAccessProvider).value,
      'AI_SPEAKING',
      creditKey: 'speaking',
    ).creditCost;
    return cost > 0 ? cost : 1;
  }

  void _recordAgain() {
    _speechController.clear();
    setState(() {
      _uploadBytes = null;
      _uploadName = null;
      _uploadTranscript = null;
      _uploadError = null;
      _gradingResult = null;
      _gradeError = null;
      _subscriptionRequired = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(speechControllerProvider);
    ref.watch(userProfileControllerProvider);
    final speakingAccess = _hasSpeechApiClient(ref)
        ? ref.watch(studyAccessProvider).whenOrNull(
            data: (access) => resolveFeatureAccess(
              access,
              'AI_SPEAKING',
              creditKey: 'speaking',
            ),
          )
        : null;
    final speakingLocked =
        speakingAccess != null &&
        !speakingAccess.isUnknown &&
        !speakingAccess.allowed;
    final controller = _speechController;
    final isListening = state.status == SpeechSessionStatus.listening;
    final isProcessing = state.status == SpeechSessionStatus.processing;
    final isPreparing =
        state.status == SpeechSessionStatus.requestingPermission ||
        state.status == SpeechSessionStatus.ready ||
        isProcessing;
    final transcript = _uploadTranscript ?? state.transcript;
    final hasTranscript = transcript.trim().isNotEmpty;
    final playableAudioBytes = _uploadBytes ?? state.recordedWavBytes;
    final hasAudio =
        playableAudioBytes != null && playableAudioBytes.isNotEmpty;
    final playableFileName = _uploadBytes != null
        ? (_uploadName ?? 'speaking.wav')
        : 'speaking-practice.wav';
    final isBusy = state.isBusy || _transcribing;
    final currentStep = _gradingResult != null
        ? 3
        : hasTranscript && !isBusy
        ? 2
        : 1;

    final title = isListening
        ? 'Đang ghi âm…'
        : _transcribing || isProcessing
        ? 'Đang xử lý bản ghi âm…'
        : isPreparing
        ? context.l10n.speechConnecting
        : hasTranscript || hasAudio
        ? 'Đã ghi âm xong'
        : 'Nhấn micro để nói';

    return Scaffold(
      backgroundColor: AppColors.learnerBackground,
      appBar: AppBar(title: Text(context.l10n.speechPracticeTitle)),
      body: speakingLocked
          ? FeatureLockedView(
              title: speakingAccess.isDisabled
                  ? 'Tính năng luyện nói đang tạm ngừng cung cấp'
                  : 'Mở khóa ${context.l10n.practiceSpeechTitle}',
              reason:
                  speakingAccess.lockReason ??
                  'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
              featureBadge: speakingAccess.isDisabled
                  ? 'Tạm ngừng'
                  : 'Yêu cầu lượt AI',
              actionLabel: 'Mua gói ngay',
              isDisabled: speakingAccess.isDisabled,
              onViewPlans: () => context.push(AppRoutes.profileSubscriptions),
              onSecondaryAction: () => Navigator.of(context).maybePop(),
              secondaryLabel: 'Quay lại',
            )
          : SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space3,
            AppSpacing.space4,
            AppSpacing.space8,
          ),
          children: [
            const _SpeakingQuotaBadge(),
            _SpeechSteps(current: currentStep),
            const SizedBox(height: AppSpacing.space3),
            _SpeechStatusBanner(state: state),
            RikiCard(
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.space2),
                  _MicButton(
                    isListening: isListening,
                    isPreparing: isPreparing,
                    onPressed: isListening
                        ? controller.stop
                        : isBusy || _grading
                        ? null
                        : () {
                            if (hasTranscript) _recordAgain();
                            controller.start();
                          },
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Text(
                    title,
                    style: AppTypography.sectionTitle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.space1),
                  Text(
                    isListening
                        ? 'Nói tiếng Nhật tự nhiên (tối đa 29 giây). Nhấn dừng khi hoàn tất.'
                        : hasTranscript || hasAudio
                        ? 'Nghe lại bản thu âm của bạn bên dưới hoặc gửi để nhận đánh giá AI.'
                        : 'Nói tiếng Nhật tự nhiên (tối đa 29 giây). Sau khi ghi âm xong, bạn có thể nghe lại bản thu và gửi đánh giá AI.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (isListening && state.diagnostics.framesReceived > 0) ...[
                    const SizedBox(height: AppSpacing.space2),
                    RikiStatusBadge(
                      label: _formatAudioDuration(
                        state.diagnostics.recordedDuration,
                      ),
                      icon: Icons.fiber_manual_record_rounded,
                      tone: RikiStatusTone.brand,
                    ),
                  ],
                  if (_uploadName case final name? when hasAudio) ...[
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      'Tệp ghi âm: $name',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (!isListening && !isBusy && hasAudio) ...[
                    const SizedBox(height: AppSpacing.space4),
                    _RecordedAudioPlayer(
                      key: ValueKey<int>(identityHashCode(playableAudioBytes)),
                      audioBytes: playableAudioBytes,
                      fileName: playableFileName,
                      fallbackDuration: _uploadBytes == null
                          ? _durationFromWavBytes(
                              playableAudioBytes,
                              state.diagnostics.recordedDuration,
                            )
                          : Duration.zero,
                    ),
                  ],
                  if (hasTranscript &&
                      !isBusy &&
                      _gradingResult == null) ...[
                    const SizedBox(height: AppSpacing.space4),
                    SizedBox(
                      width: double.infinity,
                      child: RikiPrimaryButton(
                        key: const ValueKey<String>('speech_grade_button'),
                        label: 'Nhận đánh giá AI · ${_speakingCost()} lượt AI',
                        loadingLabel: 'Đang đánh giá…',
                        isLoading: _grading,
                        leadingIcon: Icons.auto_awesome_outlined,
                        onPressed: _grading ? null : () => _grade(transcript),
                      ),
                    ),
                  ],
                  if (hasTranscript && !isBusy) ...[
                    const SizedBox(height: AppSpacing.space2),
                    SizedBox(
                      width: double.infinity,
                      child: RikiSecondaryButton(
                        key: const ValueKey<String>('speech_clear_button'),
                        label: 'Ghi âm lại',
                        leadingIcon: Icons.refresh_rounded,
                        onPressed: _grading ? null : _recordAgain,
                      ),
                    ),
                  ],
                  if (isListening || !hasTranscript) ...[
                    const SizedBox(height: AppSpacing.space4),
                    SizedBox(
                      width: double.infinity,
                      child: isListening
                          ? RikiPrimaryButton(
                              key: const ValueKey<String>('speech_stop_button'),
                              label: context.l10n.speechStop,
                              leadingIcon: Icons.stop_circle_outlined,
                              onPressed: controller.stop,
                            )
                          : RikiPrimaryButton(
                              key: const ValueKey<String>(
                                'speech_start_button',
                              ),
                              label: _startLabel(context, state.status),
                              loadingLabel: context.l10n.speechConnecting,
                              isLoading: isPreparing,
                              leadingIcon: Icons.mic_none_rounded,
                              onPressed: isBusy
                                  ? null
                                  : () {
                                      if (_uploadError != null ||
                                          _gradeError != null) {
                                        setState(() {
                                          _uploadError = null;
                                          _gradeError = null;
                                        });
                                      }
                                      controller.start();
                                    },
                            ),
                    ),
                    if (!isListening && !hasTranscript) ...[
                      const SizedBox(height: AppSpacing.space2),
                      SizedBox(
                        width: double.infinity,
                        child: RikiSecondaryButton(
                          key: const ValueKey<String>('speech_upload_button'),
                          label: _transcribing
                              ? 'Đang nhận diện…'
                              : 'Tải file ghi âm',
                          leadingIcon: Icons.upload_file_outlined,
                          onPressed: isBusy || _grading ? null : _uploadAudio,
                        ),
                      ),
                    ],
                  ],
                  if (_uploadError != null) ...[
                    const SizedBox(height: AppSpacing.space3),
                    RikiErrorBanner(message: _uploadError!),
                  ],
                  if (_gradeError != null) ...[
                    const SizedBox(height: AppSpacing.space3),
                    RikiErrorBanner(message: _gradeError!),
                    if (_subscriptionRequired) ...[
                      const SizedBox(height: AppSpacing.space2),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          key: const ValueKey<String>('speech_upgrade_button'),
                          onPressed: () =>
                              context.push(AppRoutes.profileSubscriptions),
                          icon: const Icon(Icons.workspace_premium_outlined),
                          label: const Text('Xem gói luyện tập'),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            if (_gradingResult case final gradingRes?) ...[
              const SizedBox(height: AppSpacing.space3),
              RikiCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (gradingRes.grading case final g?) ...[
                      Text(
                        'Điểm luyện nói: ${g.overallScore.toStringAsFixed(0)}/100',
                        style: AppTypography.sectionTitle.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final c in g.criteria)
                        Text(
                          '• ${c.name}: ${c.score.toStringAsFixed(1)}/10 — ${c.comment}',
                          style: AppTypography.bodySmall,
                        ),
                      for (final s in g.strengths)
                        Text('✓ $s', style: AppTypography.bodySmall),
                      for (final imp in g.improvements)
                        Text('→ $imp', style: AppTypography.bodySmall),
                    ] else if (gradingRes.gradingNote != null)
                      Text(
                        gradingRes.gradingNote!,
                        style: AppTypography.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space3),
            Text(
              'Ghi âm và nghe lại miễn phí. Đánh giá AI sẽ trừ 1 lượt AI mỗi lần chấm.',
              style: AppTypography.caption.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _startLabel(BuildContext context, SpeechSessionStatus status) {
    return switch (status) {
      SpeechSessionStatus.permissionDenied ||
      SpeechSessionStatus.noSpeechDetected ||
      SpeechSessionStatus.networkError ||
      SpeechSessionStatus.providerError => context.l10n.speechRetry,
      SpeechSessionStatus.completed => context.l10n.speechSpeakAgain,
      _ => context.l10n.speechStart,
    };
  }
}

class _SpeechSteps extends StatelessWidget {
  const _SpeechSteps({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    const labels = ['1. Ghi âm', '2. Nghe lại', '3. Đánh giá AI'];
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
            ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: i + 1 == current
                    ? AppFeatureTones.speech.background
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: i + 1 == current
                      ? AppFeatureTones.speech.border
                      : AppColors.border,
                ),
              ),
              child: Text(
                labels[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: i + 1 == current
                      ? AppFeatureTones.speech.foreground
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({
    required this.isListening,
    required this.isPreparing,
    required this.onPressed,
  });

  final bool isListening;
  final bool isPreparing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isListening ? 'Dừng ghi âm' : 'Bắt đầu ghi âm',
      child: GestureDetector(
        key: const ValueKey<String>('speech_mic_button'),
        onTap: onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          width: isListening ? 116 : 104,
          height: isListening ? 116 : 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppFeatureTones.speech.background,
            border: Border.all(color: AppFeatureTones.speech.border),
          ),
          child: Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppFeatureTones.speech.foreground,
                boxShadow: AppShadows.cardSoft,
              ),
              child: isPreparing
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      isListening ? Icons.stop_rounded : Icons.mic_rounded,
                      size: 38,
                      color: Colors.white,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeechStatusBanner extends StatelessWidget {
  const _SpeechStatusBanner({required this.state});

  final SpeechSessionState state;

  @override
  Widget build(BuildContext context) {
    final diag = state.diagnostics;
    return switch (state.status) {
      SpeechSessionStatus.permissionDenied => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RikiWarningBanner(
              title: context.l10n.speechPermissionTitle,
              message:
                  state.errorMessage ?? context.l10n.speechPermissionMessage,
              icon: Icons.mic_off_outlined,
            ),
            if (state.isPermissionPermanentlyDenied) ...[
              const SizedBox(height: AppSpacing.space2),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const ValueKey<String>('speech_open_settings_button'),
                  onPressed: openAppSettings,
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Mở Cài đặt quyền Micro'),
                ),
              ),
            ],
          ],
        ),
      ),
      SpeechSessionStatus.noSpeechDetected => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space2),
        child: RikiWarningBanner(
          title: 'Không nhận diện được giọng nói',
          message:
              state.errorMessage ??
              'Không phát hiện giọng nói tiếng Nhật. Vui lòng thử lại và nói rõ hơn.',
          icon: Icons.mic_none_outlined,
        ),
      ),
      SpeechSessionStatus.networkError => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space2),
        child: RikiErrorBanner(
          title: context.l10n.speechNetworkTitle,
          message: state.errorMessage ?? context.l10n.speechNetworkMessage,
        ),
      ),
      SpeechSessionStatus.providerError => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space2),
        child: RikiErrorBanner(
          title: context.l10n.speechProviderTitle,
          message: state.errorMessage ?? context.l10n.speechProviderMessage,
        ),
      ),
      SpeechSessionStatus.listening => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space2),
        child: RikiSuccessBanner(
          title: context.l10n.speechListeningTitle,
          message: diag.framesReceived == 0
              ? context.l10n.speechListeningMessage
              : diag.hasVoiceSignal
              ? 'Đã thu tín hiệu micro (${diag.peakDb.toStringAsFixed(0)} dBFS) · Đang ghi âm giọng nói tiếng Nhật…'
              : 'Micro đang mở (${diag.rmsDb.toStringAsFixed(0)} dBFS) · Hãy nói tiếng Nhật gần micro…',
          icon: Icons.hearing_rounded,
        ),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

Duration _durationFromWavBytes(Uint8List wavBytes, Duration fallback) {
  if (fallback > Duration.zero) return fallback;
  if (wavBytes.length <= 44) return Duration.zero;
  // Standard 16 kHz mono 16-bit PCM WAV uses 32,000 bytes/second after 44-byte header.
  return Duration(milliseconds: ((wavBytes.length - 44) * 1000) ~/ 32000);
}

String _formatAudioDuration(Duration duration) {
  final totalSeconds = duration.inSeconds.clamp(0, 3599);
  final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final secs = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$mins:$secs';
}

/// Inline recorded audio playback widget backed lazily by `just_audio`.
class _RecordedAudioPlayer extends StatefulWidget {
  const _RecordedAudioPlayer({
    required this.audioBytes,
    required this.fileName,
    required this.fallbackDuration,
    super.key,
  });

  final Uint8List audioBytes;
  final String fileName;
  final Duration fallbackDuration;

  @override
  State<_RecordedAudioPlayer> createState() => _RecordedAudioPlayerState();
}

class _RecordedAudioPlayerState extends State<_RecordedAudioPlayer> {
  AudioPlayer? _player;
  File? _tempFile;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;

  bool _loading = false;
  bool _playing = false;
  bool _loaded = false;
  double _speed = 1.0;
  String? _error;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void didUpdateWidget(covariant _RecordedAudioPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.audioBytes, widget.audioBytes) ||
        oldWidget.fileName != widget.fileName) {
      unawaited(_resetPlayer());
    }
  }

  Future<void> _resetPlayer() async {
    await _stateSub?.cancel();
    await _posSub?.cancel();
    await _durSub?.cancel();
    _stateSub = null;
    _posSub = null;
    _durSub = null;
    final previous = _player;
    _player = null;
    final staleFile = _tempFile;
    _tempFile = null;
    await _disposePlayerSafely(previous);
    await _deleteFileSafely(staleFile);
    if (mounted) {
      setState(() {
        _loading = false;
        _playing = false;
        _loaded = false;
        _error = null;
        _position = Duration.zero;
        _duration = Duration.zero;
      });
    }
  }

  @override
  void dispose() {
    unawaited(_stateSub?.cancel());
    unawaited(_posSub?.cancel());
    unawaited(_durSub?.cancel());
    unawaited(_disposePlayerSafely(_player));
    unawaited(_deleteFileSafely(_tempFile));
    super.dispose();
  }

  static Future<void> _disposePlayerSafely(AudioPlayer? player) async {
    if (player == null) return;
    try {
      await player.dispose();
    } catch (_) {
      // Ignore platform channel disposal failures in headless test environments.
    }
  }

  static Future<void> _deleteFileSafely(File? file) async {
    if (file == null) return;
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort temp cleanup.
    }
  }

  String _safeExtension() {
    final lower = widget.fileName.toLowerCase();
    for (final ext in const ['.wav', '.mp3', '.m4a', '.aac', '.webm', '.ogg']) {
      if (lower.endsWith(ext)) return ext;
    }
    return '.wav';
  }

  Future<void> _togglePlay() async {
    if (_loading) return;
    try {
      var player = _player;
      if (player == null) {
        setState(() {
          _loading = true;
          _error = null;
        });
        final createdPlayer = AudioPlayer();
        player = createdPlayer;
        _player = createdPlayer;
        _stateSub = createdPlayer.playerStateStream.listen((state) {
          if (!mounted) return;
          final completed =
              state.processingState == ProcessingState.completed;
          setState(() {
            _playing = state.playing && !completed;
            if (completed) {
              _position = Duration.zero;
            }
          });
          if (completed) {
            unawaited(createdPlayer.seek(Duration.zero));
            unawaited(createdPlayer.pause());
          }
        });
        _posSub = createdPlayer.positionStream.listen((pos) {
          if (mounted) setState(() => _position = pos);
        });
        _durSub = createdPlayer.durationStream.listen((dur) {
          if (mounted && dur != null && dur > Duration.zero) {
            setState(() => _duration = dur);
          }
        });
      }

      if (!_loaded) {
        setState(() {
          _loading = true;
          _error = null;
        });
        final tempFile = File(
          '${Directory.systemTemp.path}/rikipath_speaking_${DateTime.now().microsecondsSinceEpoch}${_safeExtension()}',
        );
        await tempFile.writeAsBytes(widget.audioBytes, flush: true);
        _tempFile = tempFile;
        await player
            .setFilePath(tempFile.path)
            .timeout(const Duration(seconds: 6));
        await player.setSpeed(_speed);
        _loaded = true;
      }

      if (!mounted) return;
      setState(() => _loading = false);

      if (_playing) {
        await player.pause().timeout(const Duration(seconds: 4));
      } else {
        await player.play().timeout(const Duration(seconds: 4));
      }
    } catch (_) {
      final stale = _player;
      final staleFile = _tempFile;
      _player = null;
      _tempFile = null;
      _loaded = false;
      unawaited(_stateSub?.cancel());
      unawaited(_posSub?.cancel());
      unawaited(_durSub?.cancel());
      _stateSub = null;
      _posSub = null;
      _durSub = null;
      unawaited(_disposePlayerSafely(stale));
      unawaited(_deleteFileSafely(staleFile));
      if (!mounted) return;
      setState(() {
        _loading = false;
        _playing = false;
        _error = 'Không phát được bản thu âm lúc này.';
      });
    }
  }

  Future<void> _toggleSpeed() async {
    final nextSpeed = _speed == 1.0 ? 0.75 : 1.0;
    setState(() => _speed = nextSpeed);
    final player = _player;
    if (player != null && _loaded) {
      try {
        await player.setSpeed(nextSpeed);
      } catch (_) {
        // Ignore speed adjustment failure on unsupported devices.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = _duration > Duration.zero
        ? _duration
        : widget.fallbackDuration;
    final totalMs = effectiveDuration.inMilliseconds;
    final maxMs = totalMs > 0 ? totalMs : 1000;
    final posMs = _position.inMilliseconds.clamp(0, maxMs);

    return Container(
      key: const ValueKey<String>('speech_audio_player'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space3,
      ),
      decoration: BoxDecoration(
        color: AppColors.brandTint,
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(color: AppColors.borderSubtlePink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.volume_up_rounded,
                size: 18,
                color: AppColors.brandPrimary,
              ),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(
                  'Nghe lại bản thu của bạn',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.badgeText.copyWith(
                    color: AppColors.brandPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              InkWell(
                key: const ValueKey<String>('speech_audio_speed_button'),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: _toggleSpeed,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space2,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    _speed == 1.0 ? '1×' : '0.75×',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space2),
          Row(
            children: [
              IconButton(
                key: const ValueKey<String>('speech_audio_play_button'),
                tooltip: _playing ? 'Tạm dừng' : 'Nghe lại bản thu âm',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                onPressed: _togglePlay,
                icon: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        _playing
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_filled_rounded,
                        color: AppColors.brandPrimary,
                        size: 36,
                      ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                  ),
                  child: Slider(
                    key: const ValueKey<String>('speech_audio_slider'),
                    value: posMs.toDouble(),
                    max: maxMs.toDouble(),
                    activeColor: AppColors.brandPrimary,
                    inactiveColor: AppColors.borderSubtlePink,
                    onChanged: _loaded && totalMs > 0
                        ? (v) {
                            unawaited(
                              _player?.seek(Duration(milliseconds: v.round())),
                            );
                          }
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space1),
              Text(
                '${_formatAudioDuration(_position)} / '
                '${_formatAudioDuration(effectiveDuration)}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.space1),
            Text(
              _error!,
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }
}

bool _hasSpeechApiClient(WidgetRef ref) {
  try {
    ref.read(apiClientProvider);
    return true;
  } catch (_) {
    return false;
  }
}

class _SpeakingQuotaBadge extends ConsumerWidget {
  const _SpeakingQuotaBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_hasSpeechApiClient(ref)) {
      return const SizedBox.shrink();
    }
    final accessAsync = ref.watch(studyAccessProvider);
    return accessAsync.maybeWhen(
      data: (access) {
        final resolved = resolveFeatureAccess(
          access,
          'AI_SPEAKING',
          creditKey: 'speaking',
        );
        if (!resolved.allowed) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space3),
            child: FeatureLockedView(
              compact: true,
              title: resolved.isDisabled
                  ? 'Tính năng luyện nói đang tạm khóa'
                  : 'Cần mở khóa luyện nói tiếng Nhật',
              reason:
                  resolved.lockReason ??
                  'Đăng ký gói luyện tập hoặc gói toàn diện để luyện phát âm và nhận phản hồi chi tiết.',
              featureBadge: resolved.isDisabled
                  ? 'Tạm ngưng hệ thống'
                  : 'Chưa mở quyền truy cập',
              isDisabled: resolved.isDisabled,
              onViewPlans: () => context.push(AppRoutes.profileSubscriptions),
            ),
          );
        }
        // Like Web: one shared AI wallet, each grading costs the feature's credit price.
        final remaining = access.unifiedAiUsesRemaining > 0
            ? access.unifiedAiUsesRemaining
            : access.aiGradingUsesRemaining;
        final cost = resolved.creditCost > 0 ? resolved.creditCost : 1;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.space3),
          child: Align(
            alignment: Alignment.centerLeft,
            child: RikiStatusBadge(
              key: const ValueKey<String>('speech_quota_badge'),
              label: 'Lượt AI còn lại: $remaining · $cost lượt/lần chấm',
              icon: Icons.bolt_rounded,
              tone: remaining >= cost
                  ? RikiStatusTone.info
                  : RikiStatusTone.warning,
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}
