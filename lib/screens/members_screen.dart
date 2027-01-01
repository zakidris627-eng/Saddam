import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:saddam_gym_admin/members/member.dart';
import 'package:saddam_gym_admin/members/member_status.dart';
import 'package:saddam_gym_admin/members/members_controller.dart';
import 'package:saddam_gym_admin/members/members_repository.dart';
import 'package:saddam_gym_admin/screens/create_member_screen.dart';

/// شاشة إدارة المتدربين والاشتراكات.
/// لا يمكن لأي متدرب الدخول لتطبيق الرياضي إلا إذا أُنشئ له حساب مفعّل من هنا.
class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  late final MembersController _controller;
  final _membersRepo = SupabaseMembersRepository();

  @override
  void initState() {
    super.initState();
    _controller = MembersController(_membersRepo);
    _controller.loadMembers();
  }

  Future<void> _addMember() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateMemberScreen()),
    );
    _controller.loadMembers();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'المتدربون (${_controller.members.length})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _addMember,
                    icon: const Icon(Icons.person_add),
                    label: const Text('إنشاء حساب'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD9212E),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _controller.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _controller.error != null
                      ? Center(child: Text('خطأ: ${_controller.error}', style: const TextStyle(color: Color(0xFFEF4444))))
                  : _controller.members.isEmpty
                          ? const Center(
                              child: Text('لا توجد حسابات متدربين مضافة حالياً', style: TextStyle(color: Color(0xFF9CA3AF))),
                            )
                          : ListView.builder(
                              itemCount: _controller.members.length,
                              itemBuilder: (context, index) {
                                final member = _controller.members[index];
                                return _memberCard(member);
                              },
                            ),
            ),
          ],
        );
      },
    );
  }

  Widget _memberCard(Member member) {
    final status = member.isSubscriptionActive ? MemberStatus.active : MemberStatus.expired;
    return Card(
      color: const Color(0xFF18181B),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: member.avatarUrl != null
            ? ClipRRect(borderRadius: BorderRadius.circular(30), child: Image.network(member.avatarUrl!, width: 48, height: 48, fit: BoxFit.cover))
            : const CircleAvatar(child: Icon(Icons.person)),
        title: Text(member.fullName, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('@${member.username}', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13)),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: status.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: status.color.withOpacity(0.5)),
                  ),
                  child: Text('${status.label} (${member.daysRemaining} يوم)',
                      style: TextStyle(color: status.color, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Text('ينتهي: ${DateFormat('dd/MM/yyyy').format(member.endDate)}',
                    style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13)),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Color(0xFFD9212E)),
              onPressed: () => _editMember(member),
            ),
            IconButton(
              icon: Icon(member.isActive ? Icons.lock_open : Icons.lock, color: const Color(0xFFD9212E)),
              onPressed: () => _controller.toggleStatus(member.id, !member.isActive),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editMember(Member member) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تجديد الاشتراك'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('المتدرب: ${member.fullName}'),
            const SizedBox(height: 16),
            Text('تاريخ الانتهاء الحالي: ${DateFormat('dd/MM/yyyy').format(member.endDate)}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD9212E)),
            onPressed: () => Navigator.pop(context, 'renew'),
            child: const Text('تجديد'),
          ),
        ],
      ),
    ).then((result) async {
      if (result == 'renew') {
        await _showRenewDialog(member);
      }
    });
  }

  Future<void> _showRenewDialog(Member member) async {
    final dateController = TextEditingController(text: member.endDate.toString().substring(0, 10));
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تحديد تاريخ الانتهاء الجديد'),
        content: TextField(
          controller: dateController,
          decoration: const InputDecoration(labelText: 'تاريخ الانتهاء (YYYY-MM-DD)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD9212E)),
            onPressed: () async {
              try {
                final newEnd = DateTime.parse(dateController.text);
                await _controller.renewSubscription(member.id, newEnd);
                Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تاريخ غير صحيح'), backgroundColor: Color(0xFFEF4444)),
                );
              }
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }
}
