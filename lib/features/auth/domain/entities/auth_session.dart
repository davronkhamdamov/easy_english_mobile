import 'telegram_membership_status.dart';
import 'user_entity.dart';

class AuthSession {
  final String accessToken;
  final String refreshToken;
  final UserEntity user;
  final TelegramMembershipStatus? telegramMembership;
  final String? fcmToken;
  final String? deviceToken;

  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.telegramMembership,
    this.fcmToken,
    this.deviceToken,
  });
}
