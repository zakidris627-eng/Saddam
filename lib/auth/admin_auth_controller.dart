import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// متحكم مصادقة المشرف لتطبيق إدارة صدام جيم.
/// يعتمد على Supabase Auth (signInWithPassword) فقط، ولا يستخدم أي بيانات وهمية.
class AdminAuthController extends ChangeNotifier {
  AdminAuthController();

  bool get isSignedIn => Supabase.instance.client.auth.currentUser != null;
  String? get currentUserId => Supabase.instance.client.auth.currentUser?.id;
  String? get currentEmail => Supabase.instance.client.auth.currentUser?.email;

  /// تسجيل دخول المشرف بالبريد الإلكتروني وكلمة المرور.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final response = await Supabase.instance.client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    if (response.user == null) {
      throw const AdminAuthException('فشل تسجيل الدخول. تحقق من البريد وكلمة المرور.');
    }

    // التحقق من دور المشرف عبر RLS / app_metadata (يتم تطبيقه في Base SQL)
    notifyListeners();
  }

  /// تسجيل الخروج.
  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
    notifyListeners();
  }

  /// استماع لتغيرات حالة المصادقة.
  Stream<AuthState> get authStateChanges =>
      Supabase.instance.client.auth.onAuthStateChange;

  /// التحقق من صحة الدخول بدون إعادة تسجيل الدخول.
  Future<bool> isAuthenticated() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return false;
    final session = Supabase.instance.client.auth.currentSession;
    return session != null && session.expiresAt != null;
  }
}

class AdminAuthException implements Exception {
  final String message;
  const AdminAuthException(this.message);

  @override
  String toString() => message;
}
