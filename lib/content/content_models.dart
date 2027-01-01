/// نوع المحتوى الذي يديره المشرف (يطابق جداول Supabase نفسها).
enum ContentKind { machine, product, announcement }

extension ContentKindX on ContentKind {
  /// اسم الجدول في Supabase.
  String get table => switch (this) {
        ContentKind.machine => 'machines',
        ContentKind.product => 'products',
        ContentKind.announcement => 'announcements',
      };

  /// مجلد Storage العام للصور (نفس bucket المستخدم في الموقع وتطبيق الرياضي).
  String get bucket => switch (this) {
        ContentKind.machine => 'machine-images',
        ContentKind.product => 'product-images',
        ContentKind.announcement => 'announcement-images',
      };

  /// المجلد الفرعي داخل bucket.
  String get folder => switch (this) {
        ContentKind.machine => 'machines',
        ContentKind.product => 'products',
        ContentKind.announcement => 'announcements',
      };

  String get singularLabel => switch (this) {
        ContentKind.machine => 'آلة',
        ContentKind.product => 'منتج',
        ContentKind.announcement => 'إعلان',
      };
}

/// آلة في الصالة — جدول public.machines.
class GymMachine {
  const GymMachine({
    required this.id,
    required this.name,
    required this.category,
    this.notes,
    this.imageUrl,
    this.imagePath,
  });

  final String id;
  final String name;
  final String category;
  final String? notes;
  final String? imageUrl;
  final String? imagePath;

  factory GymMachine.fromMap(Map<String, dynamic> map) {
    return GymMachine(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String,
      notes: map['notes'] as String?,
      imageUrl: map['image_url'] as String?,
      imagePath: map['image_path'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'notes': notes,
      'image_url': imageUrl,
      'image_path': imagePath,
    };
  }
}

/// منتج أو مكمل غذائي — جدول public.products.
class GymProduct {
  const GymProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.available,
    this.description,
    this.imageUrl,
    this.imagePath,
  });

  final String id;
  final String name;
  final double price;
  final bool available;
  final String? description;
  final String? imageUrl;
  final String? imagePath;

  factory GymProduct.fromMap(Map<String, dynamic> map) {
    return GymProduct(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      available: map['available'] as bool,
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String?,
      imagePath: map['image_path'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'available': available,
      'description': description,
      'image_url': imageUrl,
      'image_path': imagePath,
    };
  }
}

/// إعلان أو خبر — جدول public.announcements.
class GymAnnouncement {
  const GymAnnouncement({
    required this.id,
    required this.title,
    required this.body,
    required this.publishedAt,
    this.imageUrl,
    this.imagePath,
  });

  final String id;
  final String title;
  final String body;
  final DateTime publishedAt;
  final String? imageUrl;
  final String? imagePath;

  factory GymAnnouncement.fromMap(Map<String, dynamic> map) {
    return GymAnnouncement(
      id: map['id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      publishedAt: DateTime.parse(map['published_at'] as String),
      imageUrl: map['image_url'] as String?,
      imagePath: map['image_path'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'published_at': publishedAt.toUtc().toIso8601String(),
      'image_url': imageUrl,
      'image_path': imagePath,
    };
  }
}

/// استخراج مسار الملف داخل bucket من رابطه العام.
String? contentObjectPath(String? url, String bucket) {
  final marker = '/storage/v1/object/public/$bucket/';
  final textValue = url?.trim() ?? '';
  final index = textValue.indexOf(marker);
  if (index < 0) return null;
  final path = textValue.substring(index + marker.length);
  if (path.isEmpty ||
      path.endsWith('/') ||
      path.contains('..') ||
      path.contains('//') ||
      path.contains('?') ||
      path.contains('#')) {
    return null;
  }
  return path;
}

/// تحويل قيمة app_settings.value (JSONB) إلى نص.
String settingText(Object? value) {
  if (value == null) return '';
  if (value is String) return value;
  if (value is num || value is bool) return value.toString();
  return '';
}
