import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'member.dart';

/// مستودع المتدربين والاشتراكات.
/// إنشاء الحسابات يتم عبر جلسة المشرف على جدول members (RLS تسمح للمشرف بالتعديل).
/// الصور الشخصية تُرفع إلى bucket «avatars».
abstract class MembersRepository {
  Future<List<Member>> fetchMembers();
  Future<Member?> fetchMemberById(String id);
  Future<void> createMember({
    required String username,
    required String fullName,
    required String email,
    required String password,
    required DateTime startDate,
    required DateTime endDate,
    bool isActive = true,
    Uint8List? avatarBytes,
    String? avatarContentType,
  });
  Future<void> updateMember({
    required String id,
    String? username,
    String? fullName,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    String? avatarUrl,
    String? avatarPath,
  });
  Future<void> deleteMember(String id);
  Future<void> toggleMemberStatus(String id, bool isActive);
  Future<void> renewSubscription(String id, DateTime newEndDate);

  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String contentType,
  });
  Future<void> deleteAvatar(String? publicUrl);
}

class SupabaseMembersRepository implements MembersRepository {
  SupabaseMembersRepository();

  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<List<Member>> fetchMembers() async {
    final rows = await _client
        .from('members')
        .select('*')
        .order('created_at', ascending: false);
    return rows.map((e) => Member.fromMap(e)).toList(growable: false);
  }

  @override
  Future<Member?> fetchMemberById(String id) async {
    final row = await _client
        .from('members')
        .select('*')
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;
    return Member.fromMap(row);
  }

  @override
  Future<void> createMember({
    required String username,
    required String fullName,
    required String email,
    required String password,
    required DateTime startDate,
    required DateTime endDate,
    bool isActive = true,
    Uint8List? avatarBytes,
    String? avatarContentType,
  }) async {
    // إنشاء المستخدم في Supabase Auth
    final authResponse = await _client.auth.signUp(
      email: email.trim(),
      password: password,
    );

    if (authResponse.user == null) {
      throw const MemberException('فشل إنشاء حساب الدخول للمتدرب.');
    }

    final authUserId = authResponse.user!.id;
    String? avatarUrl;

    if (avatarBytes != null) {
      avatarUrl = await _uploadAvatarBytes(avatarBytes, avatarContentType ?? 'image/jpeg');
    }

    await _client.from('members').insert({
      'auth_user_id': authUserId,
      'username': username.trim().toLowerCase(),
      'full_name': fullName.trim(),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_active': isActive,
      'avatar_url': avatarUrl,
    });
  }

  @override
  Future<void> updateMember({
    required String id,
    String? username,
    String? fullName,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    String? avatarUrl,
    String? avatarPath,
  }) async {
    final updates = <String, dynamic>{};
    if (username != null) updates['username'] = username.trim().toLowerCase();
    if (fullName != null) updates['full_name'] = fullName.trim();
    if (startDate != null) updates['start_date'] = startDate.toIso8601String();
    if (endDate != null) updates['end_date'] = endDate.toIso8601String();
    if (isActive != null) updates['is_active'] = isActive;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    if (updates.isNotEmpty) {
      await _client.from('members').update(updates).eq('id', id);
    }
  }

  @override
  Future<void> deleteMember(String id) async {
    final member = await _client.from('members').select('avatar_url').eq('id', id).maybeSingle();
    if (member != null && member['avatar_url'] != null) {
      await deleteAvatar(member['avatar_url'] as String?);
    }
    await _client.from('members').delete().eq('id', id);
  }

  @override
  Future<void> toggleMemberStatus(String id, bool isActive) async {
    await _client.from('members').update({'is_active': isActive}).eq('id', id);
  }

  @override
  Future<void> renewSubscription(String id, DateTime newEndDate) async {
    await _client.from('members').update({
      'end_date': newEndDate.toIso8601String(),
      'is_active': true,
    }).eq('id', id);
  }

  @override
  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String contentType,
  }) async {
    final extension = switch (contentType) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
    final random = Random.secure();
    final token = List<String>.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final path = 'members/$token.$extension';
    await _client.storage.from('avatars').uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType, upsert: false),
    );
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  @override
  Future<void> deleteAvatar(String? publicUrl) async {
    if (publicUrl == null) return;
    final marker = '/storage/v1/object/public/avatars/';
    final index = publicUrl.indexOf(marker);
    if (index < 0) return;
    final path = publicUrl.substring(index + marker.length);
    if (path.isEmpty || path.contains('..') || path.contains('?') || path.contains('#')) return;
    await _client.storage.from('avatars').remove([path]);
  }

  Future<String> _uploadAvatarBytes(Uint8List bytes, String contentType) async {
    final extension = switch (contentType) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
    final random = Random.secure();
    final token = List<String>.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final path = 'members/$token.$extension';
    await _client.storage.from('avatars').uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType, upsert: false),
    );
    return _client.storage.from('avatars').getPublicUrl(path);
  }
}

class MemberException implements Exception {
  final String message;
  const MemberException(this.message);
  @override
  String toString() => message;
}
