import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/features/meeting/data/meeting_api_paths.dart';
import 'package:rikipath_mobile/features/mentor/data/learner_mentor_api_paths.dart';
import 'package:rikipath_mobile/features/notifications/data/notification_api_paths.dart';

void main() {
  test('canonical Learner-Teacher discovery & meeting room paths match Backend routes', () {
    expect(LearnerMentorApiPaths.discoveryMentors, '/api/mentors');
    expect(LearnerMentorApiPaths.mentorProfile(42), '/api/mentors/42/profile');
    expect(
      MeetingApiPaths.roomAccess('room-1'),
      '/api/mentor-meetings/rooms/room-1/access',
    );
    expect(
      MeetingApiPaths.roomPresence('room-1'),
      '/api/mentor-meetings/rooms/room-1/presence',
    );
    expect(
      MeetingApiPaths.roomAttendance('room-1'),
      '/api/mentor-meetings/rooms/room-1/attendance',
    );
  });

  test('notification API paths stay canonical', () {
    expect(NotificationApiPaths.list, '/api/Notification');
    expect(NotificationApiPaths.unreadCount, '/api/Notification/unread-count');
    expect(NotificationApiPaths.markRead(7), '/api/Notification/7/read');
    expect(NotificationApiPaths.markAllRead, '/api/Notification/mark-all-read');
  });
}
