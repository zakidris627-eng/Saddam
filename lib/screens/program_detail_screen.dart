import 'package:flutter/material.dart';

/// تفاصيل برنامج تدريبي — أيام البرنامج وتمارينه المرتبطة بالآلات من كتالوج الصالة.
class ProgramDetailScreen extends StatelessWidget {
  final String programId;

  const ProgramDetailScreen({super.key, required this.programId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل البرنامج', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0A0A0C),
        elevation: 0,
      ),
      body: const Center(
        child: Text('تفاصيل البرنامج والتمارين المرتبطة — قيد الربط بجداول workout_plans و workout_exercises في Supabase',
            style: TextStyle(color: Color(0xFF9CA3AF))),
      ),
    );
  }
}
