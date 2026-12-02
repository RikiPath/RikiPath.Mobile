abstract final class MeetingApiPaths {
  static String roomAccess(String roomId) =>
      '/api/mentor-meetings/rooms/$roomId/access';

  static String roomPresence(String roomId) =>
      '/api/mentor-meetings/rooms/$roomId/presence';

  static String roomAttendance(String roomId) =>
      '/api/mentor-meetings/rooms/$roomId/attendance';
}
