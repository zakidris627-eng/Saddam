import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:saddam_gym_admin/auth/admin_auth_controller.dart';
import 'package:saddam_gym_admin/screens/admin_home_screen.dart';
import 'package:saddam_gym_admin/screens/login_screen.dart';

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إدارة صدام جيم',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0C),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD9212E), // الأحمر الرياضي
          secondary: Color(0xFFDC2626),
          surface: Color(0xFF18181B),
          background: Color(0xFF0A0A0C),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A0A0C),
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFFD9212E)),
        ),
      ),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: const _AdminGate(),
    );
  }
}

/// يبدل بين شاشة الدخول والشاشة الرئيسية حسب حالة المصادقة.
class _AdminGate extends StatelessWidget {
  const _AdminGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session;
        if (session == null) {
          return const LoginScreen();
        }
        return const AdminHomeScreen();
      },
    );
  }
}
