import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:saddam_gym_admin/members/member.dart';
import 'package:saddam_gym_admin/members/members_repository.dart';

/// متحكم إدارة المتدربين — يربط بين واجهة الإدارة ومستودع الأعضاء.
class MembersController extends ChangeNotifier {
  MembersController(this._repository);

  final MembersRepository _repository;

  List<Member> _members = [];
  bool _isLoading = false;
  String? _error;

  List<Member> get members => _members;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMembers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _members = await _repository.fetchMembers();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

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
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.createMember(
        username: username,
        fullName: fullName,
        email: email,
        password: password,
        startDate: startDate,
        endDate: endDate,
        isActive: isActive,
        avatarBytes: avatarBytes,
        avatarContentType: avatarContentType,
      );
      await loadMembers();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> renewSubscription(String memberId, DateTime newEndDate) async {
    try {
      await _repository.renewSubscription(memberId, newEndDate);
      await loadMembers();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  Future<void> toggleStatus(String id, bool isActive) async {
    try {
      await _repository.toggleMemberStatus(id, isActive);
      await loadMembers();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  Future<void> deleteMember(String id) async {
    try {
      await _repository.deleteMember(id);
      _members.removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }
}
