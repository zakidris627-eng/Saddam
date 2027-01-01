/// عضو صالة (متدرب) — جدول public.members.
class Member {
  const Member({
    required this.id,
    required this.authUserId,
    required this.username,
    required this.fullName,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    this.avatarUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String authUserId;
  final String username;
  final String fullName;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String? avatarUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// هل الاشتراك نشط اليوم؟
  bool get isSubscriptionActive {
    final now = DateTime.now();
    return isActive && now.isAfter(startDate) && now.isBefore(endDate.add(const Duration(days: 1)));
  }

  /// عدد الأيام المتبقية حتى انتهاء الاشتراك.
  int get daysRemaining {
    final now = DateTime.now();
    if (!isActive || now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays;
  }

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'] as String,
      authUserId: map['auth_user_id'] as String,
      username: map['username'] as String,
      fullName: map['full_name'] as String,
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: DateTime.parse(map['end_date'] as String),
      isActive: map['is_active'] as bool,
      avatarUrl: map['avatar_url'] as String?,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at'] as String) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'auth_user_id': authUserId,
      'username': username,
      'full_name': fullName,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_active': isActive,
      'avatar_url': avatarUrl,
    };
  }
}
