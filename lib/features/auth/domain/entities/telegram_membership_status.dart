class TelegramMembershipStatus {
  const TelegramMembershipStatus({required this.allowed, required this.linked});

  final bool allowed;
  final bool linked;

  static TelegramMembershipStatus? tryParse(Object? json) {
    if (json is! Map<String, dynamic> || json['allowed'] is! bool) return null;
    return TelegramMembershipStatus(
      allowed: json['allowed'] == true,
      linked: json['linked'] == true,
    );
  }
}
