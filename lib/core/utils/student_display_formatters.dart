import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Lớp làm sạch dữ liệu thô từ Backend trước khi hiển thị cho học viên.
///
/// Mọi hàm ở đây chỉ thay đổi *chuỗi hiển thị*: không bao giờ đổi giá trị
/// gửi lên API, khóa kiểm thử hay tham số điều hướng.
abstract final class StudentDisplayFormatters {
  /// Năm từ mốc này trở đi được Backend dùng làm "vô thời hạn" (01/01/2100,
  /// 31/12/2099…), nên không được in ra màn hình.
  static const int unlimitedExpiryYear = 2090;

  static const String unlimitedExpiryLabel = 'Không giới hạn thời gian';

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  /// `true` khi hạn dùng không có thật (rỗng hoặc năm >= 2090).
  static bool isUnlimitedExpiry(DateTime? date) =>
      date == null || date.year >= unlimitedExpiryYear;

  /// `dd/MM/yyyy`, hoặc "Không giới hạn thời gian" cho mốc rỗng/giả định.
  static String formatStudentExpiryDate(DateTime? date, {DateFormat? format}) {
    if (isUnlimitedExpiry(date)) return unlimitedExpiryLabel;
    return (format ?? _dateFormat).format(date!.toLocal());
  }

  static final RegExp _lessonCodePrefix = RegExp(
    r'^\s*\[\s*(N[1-5])\s*[-–.:]\s*(\d+)\s*\]\s*[-–:·]?\s*',
    caseSensitive: false,
  );
  static final RegExp _trailingLevel = RegExp(
    r'\s*(?:[-–·|]\s*)?[(\[]?\s*(N[1-5])\s*[)\]]?\s*$',
    caseSensitive: false,
  );

  /// Tách mã `[N4-2]` ở đầu và hậu tố trình độ lặp ở cuối (`... N4`).
  static CleanLessonTitle parseCleanLessonTitle(String rawTitle) {
    var title = rawTitle.trim();
    String? levelCode;
    int? orderIndex;

    final prefix = _lessonCodePrefix.firstMatch(title);
    if (prefix != null) {
      levelCode = prefix.group(1)!.toUpperCase();
      orderIndex = int.tryParse(prefix.group(2)!);
      title = title.substring(prefix.end).trim();
    }

    final suffix = _trailingLevel.firstMatch(title);
    if (suffix != null && suffix.start > 0) {
      final suffixLevel = suffix.group(1)!.toUpperCase();
      if (levelCode == null || levelCode == suffixLevel) {
        levelCode ??= suffixLevel;
        title = title.substring(0, suffix.start).trim();
      }
    }

    if (title.isEmpty) title = rawTitle.trim();
    return CleanLessonTitle(
      cleanTitle: title,
      levelCode: levelCode,
      orderIndex: orderIndex,
      lessonBadge: orderIndex == null ? null : 'Bài $orderIndex',
    );
  }

  static final List<RegExp> _technicalNotePatterns = <RegExp>[
    RegExp(r'\bSTUB\b', caseSensitive: false),
    RegExp(r'\bE2E\b', caseSensitive: false),
    RegExp(r'NOT\s+REAL', caseSensitive: false),
    RegExp(r'\bTEST\b'),
    RegExp(r'\b(?:Exception|Stack\s*trace|Traceback)\b', caseSensitive: false),
    RegExp(r'^\s*(?:Error|ERR|HTTP\s*\d{3})\b', caseSensitive: false),
    RegExp(r'^\s*[{\[]\s*"'),
    RegExp(r'^\s*(?:null|undefined|N/A)\s*$', caseSensitive: false),
  ];

  /// Ghi chú lộ trình an toàn để hiển thị, hoặc `null` để ẩn khung ghi chú
  /// khi nội dung là test stub, lỗi hệ thống hay chuỗi rỗng.
  static String? sanitizeRoadmapNote(String? rawText) {
    final text = rawText?.trim() ?? '';
    if (text.isEmpty) return null;
    for (final pattern in _technicalNotePatterns) {
      if (pattern.hasMatch(text)) return null;
    }
    return text;
  }

  /// Lời nhắn khích lệ dùng thay cho ghi chú kỹ thuật bị ẩn.
  static const String roadmapEncouragement =
      'Mỗi ngày một bài nhỏ, bạn đang tiến gần hơn tới mục tiêu JLPT.';

  /// Diễn đạt quyền đăng ký lớp nhóm bằng lời tự nhiên, không lộ `#ID`
  /// hay mã giao dịch `PURCHASE-…`.
  static String humanizeEnrollmentRecord(String? status, {bool? isUsable}) {
    final state = switch ((status ?? '').trim().toLowerCase()) {
      'consumed' || 'used' => 'Đã đăng ký',
      'approved' || 'available' || 'usable' || 'active' => 'Chưa sử dụng',
      'revoked' => 'Đã thu hồi',
      'expired' => 'Hết hạn',
      _ when isUsable ?? false => 'Chưa sử dụng',
      _ => 'Đang xử lý',
    };
    return 'Lớp học nhóm theo gói • $state';
  }

  /// "Bạn chưa có…" / "Bạn còn {n}…" lượt đăng ký lớp nhóm.
  static String groupEnrollmentQuotaMessage(int usableCount) =>
      usableCount > 0
      ? 'Bạn còn $usableCount lượt đăng ký lớp nhóm'
      : 'Bạn chưa có lượt đăng ký lớp nhóm';

  static final RegExp _qaPrefix = RegExp(
    r'^\s*(?:\[\s*QA\s*\]|QA)(?:[\s:_\-–·]+)',
    caseSensitive: false,
  );
  static final RegExp _versionSuffix = RegExp(
    r'(?:[\s_\-–·]+)\(?V\d+\)?\s*$',
    caseSensitive: false,
  );

  /// Bỏ tiền tố kiểm thử `QA` và hậu tố phiên bản nội bộ `V1/V2/V3` khỏi
  /// tên do người dùng/seed tạo (ví dụ "QA Sổ tay nhanh" → "Sổ tay nhanh").
  static String sanitizeStudentLabel(String raw) {
    var text = raw.trim();
    final original = text;
    text = text.replaceFirst(_qaPrefix, '');
    text = text.replaceFirst(_versionSuffix, '');
    text = text.trim();
    return text.isEmpty ? original : text;
  }
}

/// Kết quả của [StudentDisplayFormatters.parseCleanLessonTitle].
@immutable
class CleanLessonTitle {
  const CleanLessonTitle({
    required this.cleanTitle,
    this.lessonBadge,
    this.levelCode,
    this.orderIndex,
  });

  /// "Bài 2" khi tiêu đề có mã `[N4-2]`.
  final String? lessonBadge;
  final String? levelCode;
  final String cleanTitle;

  /// Số thứ tự bài dùng để sắp xếp tăng dần.
  final int? orderIndex;
}
