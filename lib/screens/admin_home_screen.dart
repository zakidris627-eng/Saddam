import 'package:flutter/material.dart';
import 'package:saddam_gym_admin/auth/admin_auth_controller.dart';
import 'package:saddam_gym_admin/screens/content_screen.dart';
import 'package:saddam_gym_admin/screens/login_screen.dart';
import 'package:saddam_gym_admin/screens/members_screen.dart';
import 'package:saddam_gym_admin/screens/settings_screen.dart';
import 'package:saddam_gym_admin/screens/workout_programs_screen.dart';

/// الشاشة الرئيسية لتطبيق الإدارة — شريط سفلي بأربع تبويبات.
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    MembersScreen(),
    ContentScreen(),
    WorkoutProgramsScreen(),
    SettingsScreen(),
  ];

  final List<String> _titles = const [
    'المتدربون',
    'المحتوى',
    'البرامج',
    'الإعدادات',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex],
            style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF0A0A0C),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFFD9212E)),
            onPressed: () async {
              await AdminAuthController().signOut();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'المتدربون',
          ),
          NavigationDestination(
            icon: Icon(Icons.category),
            label: 'المحتوى',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center),
            label: 'البرامج',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}
