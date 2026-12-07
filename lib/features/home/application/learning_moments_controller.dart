import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/data/learning_moments_repository.dart';
import 'package:rikipath_mobile/features/home/domain/learning_moment.dart';

final learningMomentsRepositoryProvider = Provider<LearningMomentsRepository>(
  (ref) => ApiLearningMomentsRepository(ref.watch(apiClientProvider)),
);

final pendingLearningMomentsProvider = FutureProvider<PendingLearningMoments>(
  (ref) async {
    final session = ref.watch(authSessionControllerProvider);
    if (session.value != AuthSessionState.authenticated ||
        session.currentRole?.isMobileSupported != true) {
      return const PendingLearningMoments();
    }
    try {
      return await ref.read(learningMomentsRepositoryProvider).loadPending();
    } catch (_) {
      return const PendingLearningMoments();
    }
  },
);

final learnerAchievementsProvider = FutureProvider<LearnerAchievementsSnapshot>(
  (ref) async {
    final session = ref.watch(authSessionControllerProvider);
    if (session.value != AuthSessionState.authenticated ||
        session.currentRole?.isMobileSupported != true) {
      return const LearnerAchievementsSnapshot();
    }
    try {
      return await ref
          .read(learningMomentsRepositoryProvider)
          .loadAchievements();
    } catch (_) {
      return const LearnerAchievementsSnapshot();
    }
  },
);

class LearningMomentDescriptor {
  const LearningMomentDescriptor({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.ctaLabel,
    this.chips = const <String>[],
  });

  final String eyebrow;
  final String title;
  final String description;
  final String ctaLabel;
  final List<String> chips;
}

/// Maps verified Backend [LearningMoment] types + server facts to user copy.
LearningMomentDescriptor? describeLearningMoment(LearningMoment moment) {
  final d = moment.data;
  switch (moment.type) {
    case 'PURCHASE_COMPLETED':
      final plan = d['planName'] ?? '';
      final mode = d['mode'] ?? 'activation';
      final title = switch (mode) {
        'renewal' => 'Gia hạn gói học thành công!',
        'topup' => 'Đã bổ sung lượt luyện tập thành công!',
        'credit' => 'Chúc mừng! Lượt luyện tập của bạn đã được kích hoạt',
        _ => 'Chúc mừng! Gói học của bạn đã được kích hoạt',
      };
      final description = plan.isNotEmpty
          ? 'Bạn đã mở khóa quyền lợi của $plan.'
          : 'Gói học và quyền lợi của bạn đã sẵn sàng sử dụng.';
      return LearningMomentDescriptor(
        eyebrow: 'Thanh toán thành công',
        title: title,
        description: description,
        ctaLabel: 'Khám phá ngay',
      );
    case 'GOAL_CONFIRMED':
    case 'ONBOARDING_COMPLETED':
      final level = d['targetLevel'] ?? '';
      return LearningMomentDescriptor(
        eyebrow: 'Bước 1/3 hoàn tất',
        title: level.isNotEmpty
            ? 'Mục tiêu JLPT $level đã sẵn sàng!'
            : 'Mục tiêu JLPT của bạn đã sẵn sàng!',
        description:
            'Hãy tiếp tục đánh giá năng lực hoặc kích hoạt lộ trình học phù hợp.',
        ctaLabel: d['nextStep'] == 'roadmap'
            ? 'Tạo lộ trình học'
            : 'Đánh giá năng lực',
        chips: <String>[
          if (level.isNotEmpty) 'JLPT $level',
          if ((d['dailyMinutes'] ?? '').isNotEmpty) '${d['dailyMinutes']} phút/ngày',
        ],
      );
    case 'PLACEMENT_COMPLETED':
      final assessed = d['assessedLevel'] ?? '';
      return LearningMomentDescriptor(
        eyebrow: 'Bước 2/3 hoàn tất',
        title: 'Bạn đã hoàn thành bài đánh giá!',
        description:
            'Kết quả đã được ghi nhận để gợi ý lộ trình JLPT sát năng lực nhất.',
        ctaLabel: 'Xem lộ trình học',
        chips: <String>[
          if (assessed.isNotEmpty) 'Trình độ tham khảo: JLPT $assessed',
        ],
      );
    case 'LEARNING_PATH_CREATED':
      return LearningMomentDescriptor(
        eyebrow: 'Hành trình mới',
        title: 'Lộ trình học của bạn đã sẵn sàng!',
        description:
            'Hành trình chinh phục JLPT đã chính thức bắt đầu với các chặng học rõ ràng.',
        ctaLabel: 'Khám phá lộ trình',
        chips: <String>[
          if ((d['targetLevel'] ?? '').isNotEmpty) 'JLPT ${d['targetLevel']}',
          if ((d['stages'] ?? '').isNotEmpty) '${d['stages']} chặng học',
        ],
      );
    case 'FIRST_LESSON_COMPLETED':
      return LearningMomentDescriptor(
        eyebrow: 'Cột mốc đầu tiên',
        title: 'Bài học đầu tiên đã hoàn thành!',
        description: 'Thêm một bước tiến vững chắc tới mục tiêu JLPT.',
        ctaLabel: 'Tiếp tục học',
        chips: <String>[
          if ((d['lessonTitle'] ?? '').isNotEmpty) d['lessonTitle']!,
        ],
      );
    case 'MOCK_TEST_COMPLETED':
      return LearningMomentDescriptor(
        eyebrow: 'Thi thử JLPT',
        title: 'Bạn đã hoàn thành một bài thi thử!',
        description: 'Xem chi tiết đáp án và phần cần ôn tập thêm.',
        ctaLabel: 'Xem kết quả',
        chips: <String>[
          if ((d['score'] ?? '').isNotEmpty) 'Điểm: ${d['score']}',
        ],
      );
    case 'DAILY_SRS_COMPLETED':
      return LearningMomentDescriptor(
        eyebrow: 'Ôn tập SRS',
        title: 'Bạn đã hoàn thành phiên ôn hôm nay!',
        description:
            'Hôm nay không còn thẻ đến hạn. Ôn đều đặn mỗi ngày giúp nhớ lâu hơn.',
        ctaLabel: 'Xem tiến độ ôn tập',
        chips: <String>[
          if ((d['reviewedToday'] ?? '').isNotEmpty)
            'Đã ôn ${d['reviewedToday']} lượt',
        ],
      );
    case 'GROUP_QUIZ_PASSED':
      return LearningMomentDescriptor(
        eyebrow: 'Kiểm tra cuối chặng',
        title: 'Bạn đã hoàn thành chặng học!',
        description: 'Kiến thức các bài trong chặng đã được củng cố vững chắc.',
        ctaLabel: 'Tiếp tục lộ trình',
      );
    case 'STAGE_ASSESSMENT_PASSED':
      return LearningMomentDescriptor(
        eyebrow: 'Tổng kết cấp độ',
        title: 'Chúc mừng bạn đã vượt qua cột mốc JLPT!',
        description:
            'Bạn đã hoàn thành đánh giá tổng kết và củng cố toàn diện kỹ năng.',
        ctaLabel: 'Xem bước tiếp theo',
      );
    default:
      return null;
  }
}

LearningMomentDescriptor? describeAchievement(LearnerAchievement achievement) {
  switch (achievement.code) {
    case 'ONBOARDING_COMPLETED':
      return const LearningMomentDescriptor(
        eyebrow: 'Mục tiêu',
        title: 'Bắt đầu hành trình',
        description: 'Đặt mục tiêu học tập đầu tiên',
        ctaLabel: 'Xem',
      );
    case 'PLACEMENT_COMPLETED':
      return const LearningMomentDescriptor(
        eyebrow: 'Đánh giá',
        title: 'Đánh giá năng lực',
        description: 'Hoàn thành bài đánh giá đầu tiên',
        ctaLabel: 'Xem',
      );
    case 'LEARNING_PATH_CREATED':
      return const LearningMomentDescriptor(
        eyebrow: 'Lộ trình',
        title: 'Lộ trình học',
        description: 'Lộ trình học đầu tiên sẵn sàng',
        ctaLabel: 'Xem',
      );
    case 'FIRST_LESSON_COMPLETED':
      return const LearningMomentDescriptor(
        eyebrow: 'Bài học',
        title: 'Bài học đầu tiên',
        description: 'Hoàn thành bài học đầu tiên',
        ctaLabel: 'Xem',
      );
    case 'LESSONS_COMPLETED':
      return LearningMomentDescriptor(
        eyebrow: 'Bài học',
        title: '${achievement.value ?? 0} bài học',
        description: 'Hoàn thành ${achievement.value ?? 0} bài học',
        ctaLabel: 'Xem',
      );
    case 'GROUP_QUIZ_PASSED':
      return const LearningMomentDescriptor(
        eyebrow: 'Chặng học',
        title: 'Kiểm tra cuối chặng',
        description: 'Vượt qua bài kiểm tra tổng hợp chặng học',
        ctaLabel: 'Xem',
      );
    case 'STAGE_ASSESSMENT_PASSED':
      return const LearningMomentDescriptor(
        eyebrow: 'JLPT',
        title: 'Tổng kết cấp độ',
        description: 'Đạt bài đánh giá tổng kết cấp độ JLPT',
        ctaLabel: 'Xem',
      );
    case 'MOCK_TEST_COMPLETED':
      return const LearningMomentDescriptor(
        eyebrow: 'Thi thử',
        title: 'Bài thi thử đầu tiên',
        description: 'Hoàn thành bài thi thử đầu tiên',
        ctaLabel: 'Xem',
      );
    case 'STREAK_MILESTONE':
      return LearningMomentDescriptor(
        eyebrow: 'Chuỗi học tập',
        title: 'Chuỗi ${achievement.value ?? 0} ngày',
        description: 'Học ${achievement.value ?? 0} ngày liên tiếp',
        ctaLabel: 'Xem',
      );
    default:
      return null;
  }
}
