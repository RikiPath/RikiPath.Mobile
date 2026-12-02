import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

typedef MentorMeetingLinkLauncher = MeetingLinkLauncher;
typedef UrlLauncherMentorMeetingLinkLauncher = UrlLauncherMeetingLinkLauncher;

final meetingLinkLauncherProvider = Provider<MeetingLinkLauncher>(
  (ref) => const UrlLauncherMeetingLinkLauncher(),
);

final mentorMeetingLinkLauncherProvider = meetingLinkLauncherProvider;

abstract interface class MeetingLinkLauncher {
  Future<bool> open(Uri uri);
}

class UrlLauncherMeetingLinkLauncher implements MeetingLinkLauncher {
  const UrlLauncherMeetingLinkLauncher();

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
