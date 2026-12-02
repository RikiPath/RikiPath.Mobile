/// Phrase-safe display normalizer for legacy system-generated notifications.
///
/// Uses Unicode-aware boundaries (`unicode: true`) so Vietnamese diacritics
/// (`đã`, `của`, `vấn`) match reliably. Preserves user-generated content such
/// as proper names (e.g. "Mentor One"), class titles, and custom feedback.
final List<(RegExp, String Function(Match))> _legacyNotificationRules = [
  (
    RegExp(r'\bAdmin\s+đã\s+approve\s+proposal\s+của\s+Mentor\b', caseSensitive: false, unicode: true),
    (_) => 'Quản trị viên đã phê duyệt đề xuất mở lớp của giáo viên',
  ),
  (
    RegExp(r'\bAdmin\s+đã\s+approve\b', caseSensitive: false, unicode: true),
    (_) => 'Quản trị viên đã phê duyệt',
  ),
  (RegExp(r'(?<![\p{L}\p{N}_])Ban quản trị(?![\p{L}\p{N}_])', unicode: true), (_) => 'Quản trị viên'),
  (RegExp(r'(?<![\p{L}\p{N}_])Bộ phận quản trị(?![\p{L}\p{N}_])', unicode: true), (_) => 'Quản trị viên'),
  (RegExp(r'(?<![\p{L}\p{N}_])Quản trị viên\s*\(Admin\)', unicode: true), (_) => 'Quản trị viên'),
  (
    RegExp(r'\bAdmin\s+(đã|yêu cầu|từ chối|đang|sẽ|cần|duyệt|xử lý|chọn|phân công|cấp quyền|xem xét|phê duyệt|dời|mới|phải|có thể)(?![\p{L}\p{N}_])', unicode: true),
    (m) => 'Quản trị viên ${m.group(1)}',
  ),
  (
    RegExp(r'(?<![\p{L}\p{N}_])(chờ|gửi|cho|từ|của|đề nghị|liên hệ|nhờ|bởi|bị|lên|để|với)\s+[Aa]dmin\b', unicode: true),
    (m) => '${m.group(1)} Quản trị viên',
  ),
  (
    RegExp(r'(?<![\p{L}\p{N}_])(Kết luận|Quyết định|Ghi chú|Phản hồi)\s+Admin\b', unicode: true),
    (m) => '${m.group(1)} của Quản trị viên',
  ),
  (RegExp(r'(?<![\p{L}\p{N}_])Lớp có cố vấn chính mới(?![\p{L}\p{N}_])', unicode: true), (_) => 'Lớp học có Giáo viên mới'),
  (RegExp(r'(?<![\p{L}\p{N}_])Hồ sơ ứng tuyển cố vấn(?![\p{L}\p{N}_])', caseSensitive: false, unicode: true), (_) => 'Hồ sơ Giáo viên'),
  (RegExp(r'(?<![\p{L}\p{N}_])Hồ sơ cố vấn(?![\p{L}\p{N}_])', unicode: true), (_) => 'Hồ sơ Giáo viên'),
  (RegExp(r'(?<![\p{L}\p{N}_])hồ sơ cố vấn(?![\p{L}\p{N}_])', unicode: true), (_) => 'hồ sơ Giáo viên'),
  (
    RegExp(r'(?<![\p{L}\p{N}_])Cố vấn\s+(đã|chính|mới|thay thế|khác|không|được|chưa|hủy|vắng|phản hồi|liên quan)(?![\p{L}\p{N}_])', unicode: true),
    (m) => 'Giáo viên ${m.group(1)}',
  ),
  (
    RegExp(r'(?<![\p{L}\p{N}_])cố vấn\s+(đã|chính|mới|thay thế|khác|không|được|chưa|này|hủy|vắng|phản hồi|liên quan)(?![\p{L}\p{N}_])', unicode: true),
    (m) => 'Giáo viên ${m.group(1)}',
  ),
  (
    RegExp(r'(?<![\p{L}\p{N}_])(của|cho|từ|do|thay|đánh giá|chọn|tìm thấy|chỉ|Chờ|Yêu cầu)\s+[Cc]ố vấn(?![\p{L}\p{N}_])', unicode: true),
    (m) => '${m.group(1)} Giáo viên',
  ),
  (
    RegExp(r'\bMentor\s+(đã|chính|dạy thay|hủy|vắng|liên quan|không|chưa|có thể|mới)(?![\p{L}\p{N}_])', unicode: true),
    (m) => 'Giáo viên ${m.group(1)}',
  ),
  (
    RegExp(r'(?<![\p{L}\p{N}_])(của|cho|từ|thay|đánh giá|Thái độ|Nhận xét|Phản hồi của|chỉ|Chỉ|Chờ|Yêu cầu)\s+[Mm]entor\b', unicode: true),
    (m) => '${m.group(1)} Giáo viên',
  ),
  (RegExp(r'(?<![\p{L}\p{N}_])(của|cho|để)\s+Learner\b', unicode: true), (m) => '${m.group(1)} Học viên'),
  (RegExp(r'\bLearner\s+(mới|chưa|đã|đang)(?![\p{L}\p{N}_])', unicode: true), (m) => 'Học viên ${m.group(1)}'),
  (RegExp(r'\bContent\s*Author\b', unicode: true), (_) => 'Quản lý nội dung'),
  (RegExp(r'\bBTVN\b', unicode: true), (_) => 'bài tập về nhà'),
  (RegExp(r'\(TeachingQuality\)', unicode: true), (_) => '(Chất lượng giảng dạy)'),
  (RegExp(r'\(MentorConduct\)', unicode: true), (_) => '(Tác phong Giáo viên)'),
  (RegExp(r'\(Schedule\)', unicode: true), (_) => '(Lịch học)'),
  (RegExp(r'\(PaymentEnrollment\)', unicode: true), (_) => '(Thanh toán & Ghi danh)'),
  (RegExp(r'\(Other\)', unicode: true), (_) => '(Khác)'),
];

String normalizeLegacyNotificationText(String text) {
  if (text.trim().isEmpty) return text;
  var output = text;
  for (final (pattern, replacer) in _legacyNotificationRules) {
    if (pattern.hasMatch(output)) {
      output = output.replaceAllMapped(pattern, replacer);
    }
  }
  return output;
}
