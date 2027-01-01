import 'package:flutter/material.dart';
import 'package:saddam_gym_admin/screens/program_detail_screen.dart';

/// شاشة إدارة البرامج التدريبية.
/// البرامج التي يُضيفها هنا صاحب الصالة تظهر تلقائياً في تطبيق الرياضي للمتدربين المشتركين.
class WorkoutProgramsScreen extends StatefulWidget {
  const WorkoutProgramsScreen({super.key});

  @override
  State<WorkoutProgramsScreen> createState() => _WorkoutProgramsScreenState();
}

class _WorkoutProgramsScreenState extends State<WorkoutProgramsScreen> {
  // بيانات مؤقتة للبرامج — سيتم ربطها بجداول workout_plans / workout_exercises في Supabase لاحقاً.
  final List<Map<String, dynamic>> _programs = [
    {'id': '1', 'title': 'برنامج pushing (الصدر والأكتاف والثلاثي)', 'days': 3, 'exercises': 9},
    {'id': '2', 'title': 'برنامج pulling (الظهر والبiceps)', 'days': 3, 'exercises': 8},
    {'id': '3', 'title': 'برنامجlegs (الأرجل والأرداف)', 'days': 2, 'exercises': 7},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('البرامج التدريبية', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0A0A0C),
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _programs.length + 1,
        itemBuilder: (context, index) {
          if (index == _programs.length) {
            return SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // إضافة برنامج جديد — سيُفتح نموذج خاص later
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('سيتم إضافة نموذج إنشاء برنامج في الإصدار القادم')),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('إضافة برنامج تدريب جديد'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD9212E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            );
          }
          final program = _programs[index];
          return Card(
            color: const Color(0xFF18181B),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.fitness_center, color: Color(0xFFD9212E)),
              title: Text(program['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              subtitle: Text('${program['days']} أيام · ${program['exercises']} تمرين', style: const TextStyle(color: Color(0xFF9CA3AF))),
              trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProgramDetailScreen(programId: program['id'] as String),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
