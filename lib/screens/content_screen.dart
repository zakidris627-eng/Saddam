import 'package:flutter/material.dart';
import 'package:saddam_gym_admin/content/content_models.dart';
import 'package:saddam_gym_admin/content/content_repository.dart';
import 'package:saddam_gym_admin/screens/content_form_screen.dart';

/// شاشة إدارة المحتوى — ثلاث تبويبات: آلات، منتجات، إعلانات.
/// البيانات تُخزّن في نفس جداول Supabase التي يقرأ منها موقع الصالة (gym-website) وتطبيق الرياضي.
class ContentScreen extends StatefulWidget {
  const ContentScreen({super.key});

  @override
  State<ContentScreen> createState() => _ContentScreenState();
}

class _ContentScreenState extends State<ContentScreen> {
  ContentKind _kind = ContentKind.machine;
  final ContentRepository _repo = SupabaseContentRepository();
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      switch (_kind) {
        case ContentKind.machine:
          await _repo.fetchMachines();
        case ContentKind.product:
          await _repo.fetchProducts();
        case ContentKind.announcement:
          await _repo.fetchAnnouncements();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addItem() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ContentFormScreen(
        kind: _kind,
        repository: _repo,
        onSaved: _load,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF18181B),
          child: SegmentedButton<ContentKind>(
            segments: [
              ButtonSegment(
                icon: const Icon(Icons.fitness_center),
                label: const Text('الآلات'),
                value: ContentKind.machine,
              ),
              ButtonSegment(
                icon: const Icon(Icons.shopping_bag),
                label: const Text('المنتجات'),
                value: ContentKind.product,
              ),
              ButtonSegment(
                icon: const Icon(Icons.announcement),
                label: const Text('الإعلانات'),
                value: ContentKind.announcement,
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (Set<ContentKind> selection) {
              setState(() => _kind = selection.first);
              _load();
            },
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(child: Text(_error!, style: const TextStyle(color: Color(0xFFEF4444))))
                  : _buildList(),
        ),
      ],
    );
  }

  Widget _buildList() {
    return FutureBuilder<List<dynamic>>(
      future: _fetchCurrent(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.inbox, size: 64, color: Color(0xFF4B5563)),
                const SizedBox(height: 16),
                Text(
                  'لا توجد ${_kind.singularLabel}s مضافة حالياً',
                  style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 18),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة ${_kind.singularLabel} جديد'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD9212E),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        }

        final items = snapshot.data!;
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return _buildItemCard(item);
          },
        );
      },
    );
  }

  Future<List<dynamic>> _fetchCurrent() async {
    switch (_kind) {
      case ContentKind.machine:
        return await _repo.fetchMachines();
      case ContentKind.product:
        return await _repo.fetchProducts();
      case ContentKind.announcement:
        return await _repo.fetchAnnouncements();
    }
  }

  Widget _buildItemCard(dynamic item) {
    return Card(
      color: const Color(0xFF18181B),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: item is GymMachine || item is GymProduct || item is GymAnnouncement
            && item.imageUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(item.imageUrl!, width: 56, height: 56, fit: BoxFit.cover),
              )
            : const Icon(Icons.image, color: Color(0xFFD9212E)),
        title: Text(
          item is GymMachine ? item.name : item is GymProduct ? item.name : item.title,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            if (item is GymMachine)
              Text('التصنيف: ${item.category}', style: const TextStyle(color: Color(0xFF9CA3AF))),
            if (item is GymProduct)
              Text(
                'السعر: ${item.price}  ${item.available ? 'متوفر' : 'غير متوفر'}',
                style: const TextStyle(color: Color(0xFF9CA3AF)),
              ),
            if (item is GymAnnouncement)
              Text('تاريخ النشر: ${item.publishedAt.toLocal()}',
                  style: const TextStyle(color: Color(0xFF9CA3AF))),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Color(0xFFD9212E)),
              onPressed: () => _editItem(item),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Color(0xFFEF4444)),
              onPressed: () => _confirmDelete(item),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editItem(dynamic item) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ContentFormScreen(
        kind: _kind,
        repository: _repo,
        existingItem: item,
        onSaved: _load,
      ),
    );
  }

  Future<void> _confirmDelete(dynamic item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف ${_kind.singularLabel} "${item is GymMachine || item is GymProduct || item is GymAnnouncement ? (item is GymMachine ? item.name : item is GymProduct ? item.name : item.title) : ''}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        switch (_kind) {
          case ContentKind.machine:
            await _repo.deleteMachine(item.id);
          case ContentKind.product:
            await _repo.deleteProduct(item.id);
          case ContentKind.announcement:
            await _repo.deleteAnnouncement(item.id);
        }
        _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل الحذف: $e'), backgroundColor: const Color(0xFFEF4444)),
          );
        }
      }
    }
  }
}
