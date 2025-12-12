# دليل الإعداد والتشغيل - نظام نقاط البيع

## المتطلبات الأساسية

1. **Flutter SDK** - الإصدار 3.0.0 أو أحدث
2. **Android Studio** أو **VS Code** مع إضافات Flutter
3. **Java JDK** - للتطوير على Android

## خطوات التثبيت

### 1. تثبيت التبعيات

افتح Terminal في مجلد المشروع وقم بتشغيل:

```bash
flutter pub get
```

### 2. التحقق من البيئة

تأكد من أن Flutter مثبت بشكل صحيح:

```bash
flutter doctor
```

### 3. تشغيل التطبيق

#### على محاكي Android:
```bash
flutter run
```

#### على جهاز حقيقي:
1. قم بتفعيل وضع المطور على هاتفك
2. قم بتوصيل الهاتف بالكمبيوتر عبر USB
3. قم بتشغيل:
```bash
flutter run
```

## بناء APK للإصدار النهائي

### APK عادي:
```bash
flutter build apk --release
```

### APK مقسم حسب المعمارية (حجم أصغر):
```bash
flutter build apk --split-per-abi --release
```

ستجد ملف APK في:
```
build/app/outputs/flutter-apk/app-release.apk
```

## بناء App Bundle (للنشر على Google Play):
```bash
flutter build appbundle --release
```

## حل المشاكل الشائعة

### مشكلة: الأخطاء في IDE

**الحل:** جميع الأخطاء الظاهرة في IDE ستختفي بعد تشغيل:
```bash
flutter pub get
```

### مشكلة: التطبيق لا يعمل على Android

**الحل:** تأكد من:
1. تحديث Android SDK
2. قبول تراخيص Android:
```bash
flutter doctor --android-licenses
```

### مشكلة: خطأ في قاعدة البيانات

**الحل:** امسح بيانات التطبيق وأعد تشغيله

## البنية الأساسية للمشروع

```
lib/
├── main.dart                 # نقطة البداية
├── models/                   # نماذج البيانات
│   ├── product.dart
│   ├── sale.dart
│   ├── purchase.dart
│   └── expense.dart
├── database/                 # إدارة قاعدة البيانات
│   └── database_helper.dart
├── providers/                # State Management
│   ├── product_provider.dart
│   ├── sales_provider.dart
│   ├── purchase_provider.dart
│   └── expense_provider.dart
└── screens/                  # الشاشات
    ├── home_screen.dart
    ├── products/
    ├── sales/
    ├── purchases/
    ├── expenses/
    └── reports/
```

## المميزات المتوفرة

✅ إدارة المنتجات والمخزون
✅ نقطة بيع سريعة وسهلة
✅ تسجيل المشتريات
✅ تتبع المصروفات
✅ تقارير شاملة
✅ عمل أوفلاين كامل
✅ واجهة عربية

## التطوير المستقبلي

- [ ] طباعة الفواتير
- [ ] مسح الباركود
- [ ] نسخ احتياطي للبيانات
- [ ] تصدير التقارير PDF
- [ ] دعم عدة مستخدمين
- [ ] مزامنة سحابية (اختياري)

## الدعم الفني

للمساعدة أو الإبلاغ عن مشاكل، يرجى إنشاء Issue في المستودع.

## الترخيص

هذا المشروع مفتوح المصدر ومتاح للاستخدام الشخصي والتجاري.
