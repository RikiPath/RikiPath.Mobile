import 'package:flutter/material.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/application/srs_v2_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/network/json_read_helpers.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_buttons.dart';
import 'package:rikipath_mobile/core/widgets/riki_status_badge.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';

/// Shared SRS card enrollment button matching Backend `POST /api/Review/enroll`
/// and `/api/Review/preview-enroll`. Safely renders nothing for fixture-only items.
class SrsEnrollButton extends StatefulWidget {
  const SrsEnrollButton({
    this.buttonKey,
    this.vocabularyId,
    this.kanjiId,
    this.grammarPatternId,
    this.learnerNoteEntryId,
    this.lessonId,
    this.sourceType,
    this.sourceId,
    this.sourceLabel,
    this.cardType,
    this.frontText,
    this.backText,
    this.reading,
    this.meaning,
    this.exampleSentence,
    this.jlptLevel,
    this.compact = false,
    super.key,
  });

  final ValueKey<String>? buttonKey;
  final int? vocabularyId;
  final int? kanjiId;
  final int? grammarPatternId;
  final int? learnerNoteEntryId;
  final int? lessonId;
  final String? sourceType;
  final int? sourceId;
  final String? sourceLabel;
  final String? cardType;
  final String? frontText;
  final String? backText;
  final String? reading;
  final String? meaning;
  final String? exampleSentence;
  final String? jlptLevel;
  final bool compact;

  bool get hasValidTarget =>
      (vocabularyId != null && vocabularyId! > 0) ||
      (kanjiId != null && kanjiId! > 0) ||
      (grammarPatternId != null && grammarPatternId! > 0) ||
      (learnerNoteEntryId != null && learnerNoteEntryId! > 0);

  @override
  State<SrsEnrollButton> createState() => _SrsEnrollButtonState();
}

class _SrsEnrollButtonState extends State<SrsEnrollButton> {
  bool _previewChecked = false;
  bool _enrolled = false;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.hasValidTarget) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkPreview();
      });
    }
  }

  @override
  void didUpdateWidget(SrsEnrollButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vocabularyId != widget.vocabularyId ||
        oldWidget.kanjiId != widget.kanjiId ||
        oldWidget.grammarPatternId != widget.grammarPatternId ||
        oldWidget.learnerNoteEntryId != widget.learnerNoteEntryId) {
      _previewChecked = false;
      _enrolled = false;
      _error = null;
      if (widget.hasValidTarget) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _checkPreview();
        });
      }
    }
  }

  ProviderContainer? _containerOrNull() {
    try {
      return ProviderScope.containerOf(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  ApiClient? _clientOrNull() {
    final container = _containerOrNull();
    if (container == null) return null;
    try {
      return container.read(apiClientProvider);
    } catch (_) {
      return null;
    }
  }

  Map<String, Object?> _buildPayload() {
    return <String, Object?>{
      if (widget.vocabularyId != null && widget.vocabularyId! > 0)
        'vocabularyId': widget.vocabularyId,
      if (widget.kanjiId != null && widget.kanjiId! > 0)
        'kanjiId': widget.kanjiId,
      if (widget.grammarPatternId != null && widget.grammarPatternId! > 0)
        'grammarPatternId': widget.grammarPatternId,
      if (widget.learnerNoteEntryId != null && widget.learnerNoteEntryId! > 0)
        'learnerNoteEntryId': widget.learnerNoteEntryId,
      if (widget.lessonId != null && widget.lessonId! > 0)
        'lessonId': widget.lessonId,
      if (widget.sourceType != null && widget.sourceType!.isNotEmpty)
        'sourceType': widget.sourceType,
      if (widget.sourceId != null && widget.sourceId! > 0)
        'sourceId': widget.sourceId,
      if (widget.sourceLabel != null && widget.sourceLabel!.isNotEmpty)
        'sourceLabel': widget.sourceLabel,
      if (widget.cardType != null && widget.cardType!.isNotEmpty)
        'cardType': widget.cardType,
      if (widget.frontText != null && widget.frontText!.isNotEmpty)
        'frontText': widget.frontText,
      if (widget.backText != null && widget.backText!.isNotEmpty)
        'backText': widget.backText,
      if (widget.reading != null && widget.reading!.isNotEmpty)
        'reading': widget.reading,
      if (widget.meaning != null && widget.meaning!.isNotEmpty)
        'meaning': widget.meaning,
      if (widget.exampleSentence != null && widget.exampleSentence!.isNotEmpty)
        'exampleSentence': widget.exampleSentence,
      if (widget.jlptLevel != null && widget.jlptLevel!.isNotEmpty)
        'jlptLevel': widget.jlptLevel,
    };
  }

  Future<void> _checkPreview() async {
    if (!mounted || _previewChecked || !widget.hasValidTarget) return;
    _previewChecked = true;
    final client = _clientOrNull();
    if (client == null) return;
    try {
      final response = await client.post<Object?>(
        '/api/Review/preview-enroll',
        data: _buildPayload(),
      );
      if (!mounted) return;
      final map = readEnvelopeObject(response.data);
      final action = readStringOrEmpty(map, 'action').toLowerCase();
      if (action == 'alreadyexists') {
        setState(() => _enrolled = true);
      }
    } catch (_) {
      // Keep interactive fallback state when offline or test-stubbed.
    }
  }

  Future<void> _enroll() async {
    if (_submitting || _enrolled || !widget.hasValidTarget) return;
    final client = _clientOrNull();
    if (client == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await client.post<Object?>(
        '/api/Review/enroll',
        data: _buildPayload(),
      );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _enrolled = true;
      });
      final container = _containerOrNull();
      container?.invalidate(sidebarCountersProvider);
      container?.invalidate(srsV2ControllerProvider);
      container?.invalidate(dailyReviewControllerProvider);
      if (container != null) {
        try {
          container
              .read(rikiToastServiceProvider.notifier)
              .success(title: context.l10n.srsAddedToReview);
        } catch (_) {}
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: context.l10n.srsEnrollFailed,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.hasValidTarget || _clientOrNull() == null) {
      return const SizedBox.shrink();
    }

    if (widget.compact) {
      if (_enrolled) {
        return RikiStatusBadge(
          label: context.l10n.srsAddedToReview,
          tone: RikiStatusTone.success,
          icon: Icons.check_circle_outline,
        );
      }
      return RikiSecondaryButton(
        key: widget.buttonKey,
        label: _submitting
            ? context.l10n.processingSemantics
            : context.l10n.srsAddToReview,
        leadingIcon: Icons.style_outlined,
        onPressed: _submitting ? null : _enroll,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RikiSecondaryButton(
          key: widget.buttonKey,
          label: _enrolled
              ? context.l10n.srsAddedToReview
              : _submitting
              ? context.l10n.processingSemantics
              : context.l10n.srsAddToReview,
          leadingIcon: _enrolled ? Icons.check_circle_outline : Icons.style_outlined,
          onPressed: (_enrolled || _submitting) ? null : _enroll,
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.space2),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: AppTypography.validationText,
          ),
        ],
      ],
    );
  }
}
