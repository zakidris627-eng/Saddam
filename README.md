# Saddam Gym — admin-app (تطبيق الإدارة)

تطبيق Flutter مستقل لإدارة صالة **صدام جيم (SADDAM GYM)**. يُربط بنفس قاعدة بيانات Supabase المشتركة مع `gym-website` و `athlete-app`، بحيث تُظهر أي بيانات يُضيفها المشرف هنا تلقائياً في الموقع وتطبيق الرياضي.

## الميزات

1. **إدارة المنتجات والآلات (CRUD)**
   - إضافة/تعديل/حذف آلات الصالة (جدول `machines`)
   - إضافة/تعديل/حذف المنتجات مع السعر والتوفر والوصف (جدول `products`)
   - إضافة/تعديل/حذف الإعلانات (جدول `announcements`)
   - رفع صور المنتجات والآلات إلى Storage (`machine-images`, `product-images`, `announcement-images`)
   - كل البيانات تظهر تلقائياً في موقع `gym-website` عبر نفس الجداول

2. **إدارة حسابات المتدربين والاشتراكات (جدول `members`)**
   - إنشاء حساب متدرب جديد مع تاريخ بداية ونهاية الاشتراك
   - تفعيل / إيقاف حساب المتدرب
   - تجديد الاشتراك وتعديل تاريخ الانتهاء
   - حذف حساب متدرب
   - لا يمكن لأي متدرب الدخول لتطبيق الرياضي إلا إذا أُنشئ له حساب مفعّل من هنا

3. **إدارة البرامج التدريبية (جداول `workout_plans`, `workout_exercises`)**
   - عرض البرامج التدريبية الجاهزة
   - ربط التمارين بالآلات من كتالوج الصالة
   - البرامج تُرسل لتطبيق الرياضي للمشتركين فقط

4. **إعدادات الصلة (جدول `app_settings`)**
   - تعديل 11 متغيراً: اسم الصالة، العملة، روابط التحميل، التواصل، مواعيد العمل، إلخ.
   - هذه القيم تُقرأ من موقع `gym-website` عبر `/api/config`

## الربط بقاعدة البيانات

التطبيق يستخدم Supabase عبر متغيرات البيئة فقط (لا مفاتيح ثابتة في الكود):

```bash
flutter run --dart-define=SUPABASE_URL=https://<project>.supabase.co \
            --dart-define=SUPABASE_ANON_KEY=<anon-or-publishable-key>
```

- **ممنوع** وضع `SUPABASE_SERVICE_ROLE_KEY` أو أي `sb_secret_` في أي ملف Dart أو إعدادات التطبيق.
- جميع عمليات الكتابة تمر عبر RLS بسياسات `*_admin_all` للمشرف المسجل دخولاً.

## هيكل المجلدات

```
admin-app/
├── .env.example          # مثال متغيرات البيئة (لا تُرفع القيم الحقيقية)
├── .gitignore            # يستثني .env، build، *.apk، إلخ.
├── pubspec.yaml
├── README.md
├── android/              # قالب Android أساسي
└── lib/
    ├── main.dart
    ├── app.dart
    ├── auth/admin_auth_controller.dart
    ├── content/
    │   ├── content_models.dart
    │   └── content_repository.dart
    ├── members/
    │   ├── member.dart
    │   ├── member_status.dart
    │   ├── members_repository.dart
    │   └── members_controller.dart
    └── screens/
        ├── login_screen.dart
        ├── admin_home_screen.dart
        ├── members_screen.dart
        ├── create_member_screen.dart
        ├── content_screen.dart
        ├── content_form_screen.dart
        ├── settings_screen.dart
        ├── workout_programs_screen.dart
        └── program_detail_screen.dart
```

## الربط مع gym-website (المجموعة 1)

لا يُعدل أي ملف في `gym-website`. الربط يتم عبر：
- نفس مشروع Supabase (`aielupmsqkqqyixpljmf`)
- نفس الجداول: `machines`, `products`, `announcements`, `app_settings`, `members`
- أي منتج أو آلة أو إعلان يُضاف هنا يظهر في موقع `gym-website` تلقائياً عبر `/api/products`, `/api/machines`, إلخ.

## بناء APK

```bash
cd admin-app
flutter pub get
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://<project>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

## الأمان

- `.env.example` يحتوي على قوالب بدون قيم حقيقية.
- `.gitignore` يستثني `.env` و`build/` و`*.apk` لمنعرفع المفاتيح إلى GitHub.
- `SUPABASE_SERVICE_ROLE_KEY` مخصص لدالة `admin-athletes` في Supabase Edge Functions فقط، ولا يوضع في هذا التطبيق.