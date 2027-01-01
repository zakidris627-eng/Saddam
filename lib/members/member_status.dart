/// حالة اشتراك المتدرب كما تُحسب من الخادم.
enum MemberStatus { active, expired, inactive, pending, notRegistered }

extension MemberStatusX on MemberStatus {
  String get label => switch (this) {
        MemberStatus.active => 'نشط',
        MemberStatus.expired => 'منتهي',
        MemberStatus.inactive => 'معلق',
        MemberStatus.pending => 'لم يبدأ',
        MemberStatus.notRegistered => 'غير مسجل',
      };

  Color get color => switch (this) {
        MemberStatus.active => const Color(0xFF10B981),
        MemberStatus.expired => const Color(0xFFF59E0B),
        MemberStatus.inactive => const Color(0xFFEF4444),
        MemberStatus.pending => const Color(0xFF6366F1),
        MemberStatus.notRegistered => const Color(0xFF9CA3AF),
      };
}
