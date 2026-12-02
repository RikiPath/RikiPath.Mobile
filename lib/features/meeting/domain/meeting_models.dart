import 'package:flutter/foundation.dart';
import 'package:rikipath_mobile/core/network/safe_external_http_uri.dart';

/// Compatibility alias for legacy references.
typedef MentorTimestamp = RikiTimestamp;
typedef MentorMeetingStatus = ClassMeetingStatus;
typedef MentorMeetingSummary = ClassMeetingSummary;

@immutable
class RikiTimestamp {
  const RikiTimestamp._({
    required this.rawValue,
    required this.value,
    required this.hasExplicitOffset,
  });

  factory RikiTimestamp.parse(String rawValue) {
    final normalized = rawValue.trim();
    final hasExplicitOffset = RegExp(
      r'(?:[zZ]|[+-]\d{2}:?\d{2})$',
    ).hasMatch(normalized);
    // Backend stores class meeting instants in UTC and sometimes serializes
    // PostgreSQL timestamps without an offset; treat offset-less values as UTC.
    final value = DateTime.tryParse(
      hasExplicitOffset ? normalized : '${normalized}Z',
    );
    if (normalized.isEmpty || value == null) {
      throw const FormatException('Expected a valid timestamp.');
    }
    return RikiTimestamp._(
      rawValue: normalized,
      value: value,
      hasExplicitOffset: hasExplicitOffset,
    );
  }

  final String rawValue;
  final DateTime value;
  final bool hasExplicitOffset;

  /// Display class slots in Vietnam time (GMT+7), matching Web.
  DateTime get displayValue => value.toUtc().add(const Duration(hours: 7));
}

enum ClassMeetingStatus {
  awaitingPayment('AwaitingPayment'),
  pendingAssignment('PendingAssignment'),
  assigned('Assigned'),
  accepted('Accepted'),
  completed('Completed'),
  cancelled('Cancelled'),
  unknown('Unknown');

  const ClassMeetingStatus(this.apiValue);

  final String apiValue;

  static ClassMeetingStatus fromApiValue(String value) {
    return values.firstWhere(
      (status) => status.apiValue == value,
      orElse: () => unknown,
    );
  }
}

@immutable
class ClassMeetingSummary {
  const ClassMeetingSummary({
    required this.id,
    required this.status,
    this.learnerName,
    this.scheduledAt,
    this.meetingLink,
    this.reviewRating,
    this.reviewComment,
    this.reviewReply,
    this.hasDispute = false,
    this.disputeReason,
    this.disputeResponse,
    this.userSubscriptionId,
    this.mentorAvailabilityId,
    this.mentorId,
    this.mentorName,
    this.learnerId,
    this.jlptLevel,
    this.paymentStatus,
    this.roomId,
    this.question,
    this.endsAt,
    this.createdAt,
  });

  final int id;
  final String? learnerName;
  final RikiTimestamp? scheduledAt;
  final ClassMeetingStatus status;
  final String? meetingLink;
  final int? reviewRating;
  final String? reviewComment;
  final String? reviewReply;
  final bool hasDispute;
  final String? disputeReason;
  final String? disputeResponse;
  final int? userSubscriptionId;
  final int? mentorAvailabilityId;
  final int? mentorId;
  final String? mentorName;
  final int? learnerId;
  final String? jlptLevel;
  final String? paymentStatus;
  final String? roomId;
  final String? question;
  final RikiTimestamp? endsAt;
  final RikiTimestamp? createdAt;

  Uri? get safeMeetingUri {
    return parseSafeExternalHttpUri(meetingLink);
  }
}
