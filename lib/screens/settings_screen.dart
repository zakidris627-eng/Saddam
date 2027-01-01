import 'package:flutter/material.dart';
import 'package:saddam_gym_admin/content/content_repository.dart';

/// شاشة الإعدادات — تحرير 11 متغيراً في جدول app_settings.
/// هذه القيم تُقرأ من موقع الصالة (gym-website) عبر /api/config، لذلك أي تعديل هنا يظهر تلقائياً في الموقع.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const List<Map<String, String>> settingSpecs = [
    {'key': 'gym_name', 'label': 'اسم الصالة', 'hint': 'مثال: صدام جيم'},
    {'key': 'currency_label', 'label': 'وحدة العملة', 'hint': 'مثال: ر.س'},
    {'key': 'apk_download_url', 'label': 'رابط تحميل تطبيق الرياضي (APK)', 'hint': 'https://...'},
    {'key': 'ios_profile_url', 'label': 'رابط ملف تعريف iPhone', 'hint': 'https://...'},
    {'key': 'tagline', 'label': 'الشعار الفرعي', 'hint': 'نصي قصير يظهر في الموقع'},
    {'key': 'about_text', 'label': 'عن الصالة', 'hint': 'وصف الصالة'},
    {'key': 'phone', 'label': 'الهاتف', 'hint': '+213 ...'},
    {'key': 'whatsapp_url', 'label': 'رابط واتساب', 'hint': 'https://wa.me/...'},
    {'key': 'instagram_url', 'label': 'رابط إنستغرام', 'hint': 'https://instagram.com/...'},
    {'key': 'address', 'label': 'العنوان', 'hint': 'بريكة، حي 1000 مسكن، باتنة'},
    {'key': 'working_hours', 'label': 'مواعيد العمل', 'hint': 'يومياً من الساعة X حتى Y'},
  ];

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ContentRepository _repo = SupabaseContentRepository();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, bool> _isSaving = {};
  bool _isLoading = true;
  Map<String, String> _settings = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final settings = await _repo.fetchSettings();
    if (mounted) {
      setState(() {
        _settings = settings;
        for (final spec in SettingsScreen.settingSpecs) {
          final key = spec['key']!;
          _controllers[key] = TextEditingController(text: settings[key] ?? '');
          _isSaving[key] = false;
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSetting(String key) async {
    final controller = _controllers[key];
    if (controller == null) return;

    setState(() => _isSaving[key] = true);
    try {
      await _repo.saveSetting(key, controller.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم الحفظ'), backgroundColor: Color(0xFF10B981)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل الحفظ: $e'), backgroundColor: const Color(0xFFEF4444)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving[key] = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: SettingsScreen.settingSpecs.length,
      itemBuilder: (context, index) {
        final spec = SettingsScreen.settingSpecs[index];
        final key = spec['key']!;
        final controller = _controllers[key]!;

        return Card(
          color: const Color(0xFF18181B),
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            title: Text(spec['label']!, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            subtitle: Text(spec['hint']!, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
            trailing: SizedBox(
              width: 300,
              child: Row(
                children: [
                  SizedBox(
                    width: 220,
                    child: TextField(
                      controller: controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF333333)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFD9212E)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _isSaving[key] == true
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD9212E),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => _saveSetting(key),
                          child: const Text('حفظ', style: TextStyle(fontSize: 12)),
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
