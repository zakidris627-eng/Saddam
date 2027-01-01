import 'dart:math';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'content_models.dart';

/// مستودع المحتوى والإعدادات لتطبيق الإدارة.
/// جميع عمليات الكتابة تمر عبر جلسة المشرف المسجلة入 Supabase Auth
/// وسياسات RLS (*_admin_all) على الجداول: machines, products, announcements, app_settings.
/// الصور تُرفع إلى Buckets Storage العامة نفسها التي يقرأ منها الموقع وتطبيق الرياضي.
abstract class ContentRepository {
  Future<List<GymMachine>> fetchMachines();
  Future<void> saveMachine({
    String? id,
    required String name,
    required String category,
    String? notes,
    String? imageUrl,
    String? imagePath,
  });
  Future<void> deleteMachine(String id);

  Future<List<GymProduct>> fetchProducts();
  Future<void> saveProduct({
    String? id,
    required String name,
    required double price,
    required bool available,
    String? description,
    String? imageUrl,
    String? imagePath,
  });
  Future<void> deleteProduct(String id);

  Future<List<GymAnnouncement>> fetchAnnouncements();
  Future<void> saveAnnouncement({
    String? id,
    required String title,
    required String body,
    required DateTime publishedAt,
    String? imageUrl,
    String? imagePath,
  });
  Future<void> deleteAnnouncement(String id);

  Future<Map<String, String>> fetchSettings();
  Future<void> saveSetting(String key, String value);

  Future<String> uploadImage({
    required String bucket,
    required String folder,
    required Uint8List bytes,
    required String contentType,
  });
  Future<void> deleteImage(String bucket, String? publicUrl);
}

class SupabaseContentRepository implements ContentRepository {
  SupabaseContentRepository();

  static const String _machineColumns =
      'id, name, category, notes, image_url, image_path';
  static const String _productColumns =
      'id, name, price, available, description, image_url, image_path';
  static const String _announcementColumns =
      'id, title, body, published_at, image_url, image_path';

  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<List<GymMachine>> fetchMachines() async {
    final rows = await _client
        .from('machines')
        .select(_machineColumns)
        .order('created_at', ascending: false);
    return rows.map((e) => GymMachine.fromMap(e)).toList(growable: false);
  }

  @override
  Future<void> saveMachine({
    String? id,
    required String name,
    required String category,
    String? notes,
    String? imageUrl,
    String? imagePath,
  }) async {
    final record = <String, dynamic>{
      'name': name.trim(),
      'category': category.trim(),
      'notes': _emptyToNull(notes),
      'image_url': _emptyToNull(imageUrl),
      'image_path': _emptyToNull(imagePath),
    };
    if (id == null) {
      await _client.from('machines').insert(record);
    } else {
      await _client.from('machines').update(record).eq('id', id);
    }
  }

  @override
  Future<void> deleteMachine(String id) async {
    // حذف الصورة القديمة إن وُجدت قبل حذف السجل
    final machine = await _client
        .from('machines')
        .select('image_url')
        .eq('id', id)
        .single();
    if (machine != null && machine['image_url'] != null) {
      await deleteImage('machine-images', machine['image_url'] as String?);
    }
    await _client.from('machines').delete().eq('id', id);
  }

  @override
  Future<List<GymProduct>> fetchProducts() async {
    final rows = await _client
        .from('products')
        .select(_productColumns)
        .order('created_at', ascending: false);
    return rows.map((e) => GymProduct.fromMap(e)).toList(growable: false);
  }

  @override
  Future<void> saveProduct({
    String? id,
    required String name,
    required double price,
    required bool available,
    String? description,
    String? imageUrl,
    String? imagePath,
  }) async {
    final record = <String, dynamic>{
      'name': name.trim(),
      'price': price,
      'available': available,
      'description': _emptyToNull(description),
      'image_url': _emptyToNull(imageUrl),
      'image_path': _emptyToNull(imagePath),
    };
    if (id == null) {
      await _client.from('products').insert(record);
    } else {
      await _client.from('products').update(record).eq('id', id);
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    final product = await _client
        .from('products')
        .select('image_url')
        .eq('id', id)
        .single();
    if (product != null && product['image_url'] != null) {
      await deleteImage('product-images', product['image_url'] as String?);
    }
    await _client.from('products').delete().eq('id', id);
  }

  @override
  Future<List<GymAnnouncement>> fetchAnnouncements() async {
    final rows = await _client
        .from('announcements')
        .select(_announcementColumns)
        .order('published_at', ascending: false);
    return rows.map((e) => GymAnnouncement.fromMap(e)).toList(growable: false);
  }

  @override
  Future<void> saveAnnouncement({
    String? id,
    required String title,
    required String body,
    required DateTime publishedAt,
    String? imageUrl,
    String? imagePath,
  }) async {
    final record = <String, dynamic>{
      'title': title.trim(),
      'body': body.trim(),
      'published_at': publishedAt.toUtc().toIso8601String(),
      'image_url': _emptyToNull(imageUrl),
      'image_path': _emptyToNull(imagePath),
    };
    if (id == null) {
      await _client.from('announcements').insert(record);
    } else {
      await _client.from('announcements').update(record).eq('id', id);
    }
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    final announcement = await _client
        .from('announcements')
        .select('image_url')
        .eq('id', id)
        .single();
    if (announcement != null && announcement['image_url'] != null) {
      await deleteImage('announcement-images', announcement['image_url'] as String?);
    }
    await _client.from('announcements').delete().eq('id', id);
  }

  @override
  Future<Map<String, String>> fetchSettings() async {
    final rows = await _client
        .from('app_settings')
        .select('key, value')
        .order('key', ascending: true);
    final map = <String, String>{};
    for (final row in rows) {
      final key = row['key'];
      if (key is String && key.isNotEmpty) {
        map[key] = settingText(row['value']);
      }
    }
    return map;
  }

  @override
  Future<void> saveSetting(String key, String value) async {
    await _client.from('app_settings').upsert(
      <String, dynamic>{'key': key, 'value': value},
      onConflict: 'key',
    );
  }

  @override
  Future<String> uploadImage({
    required String bucket,
    required String folder,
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
    final path = '$folder/$token.$extension';
    await _client.storage.from(bucket).uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType, upsert: false),
    );
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  @override
  Future<void> deleteImage(String bucket, String? publicUrl) async {
    final path = contentObjectPath(publicUrl, bucket);
    if (path == null) return;
    await _client.storage.from(bucket).remove([path]);
  }

  static String? _emptyToNull(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
