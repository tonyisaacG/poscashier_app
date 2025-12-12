# إعداد Android - Android Setup

## المشكلة الأصلية
```
AndroidManifest.xml could not be found.
No application found for TargetPlatform.android_x64.
```

## السبب
- مجلد `android` كان مفقوداً من المشروع
- الملفات المطلوبة لبناء تطبيق Android غير موجودة

## الحل المطبق ✅

### 1. إنشاء ملفات Android
```bash
flutter create --platforms=android,ios,windows .
```

هذا الأمر أنشأ:
- ✅ مجلد `android/` بالكامل
- ✅ `AndroidManifest.xml`
- ✅ `build.gradle.kts`
- ✅ `MainActivity.kt`
- ✅ جميع الملفات المطلوبة

### 2. تحديث AndroidManifest.xml
**الموقع**: `android/app/src/main/AndroidManifest.xml`

**التعديلات**:
```xml
<!-- إضافة أذونات الكاميرا للباركود -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" android:required="false" />

<!-- تغيير اسم التطبيق للعربية -->
android:label="نظام نقاط البيع"
```

### 3. تحديث build.gradle.kts
**الموقع**: `android/app/build.gradle.kts`

**التعديلات**:
```kotlin
namespace = "com.cashier.pos"
applicationId = "com.cashier.pos"
minSdk = 21
versionCode = 1
versionName = "1.0.0"
```

### 4. تحديث MainActivity.kt
**الموقع**: `android/app/src/main/kotlin/com/cashier/pos/MainActivity.kt`

**التعديلات**:
```kotlin
package com.cashier.pos

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity()
```

## كيفية التشغيل 🚀

### 1. تشغيل على Emulator
```bash
# عرض الأجهزة المتاحة
flutter devices

# تشغيل على emulator محدد
flutter run -d emulator-5554
```

### 2. تشغيل على جهاز حقيقي
```bash
# توصيل الجهاز عبر USB وتفعيل USB Debugging
flutter run
```

### 3. بناء APK للتوزيع
```bash
# بناء APK للإصدار
flutter build apk --release

# الملف سيكون في:
# build/app/outputs/flutter-apk/app-release.apk
```

### 4. بناء App Bundle (للنشر على Google Play)
```bash
flutter build appbundle --release
```

## المتطلبات 📋

### Android SDK
- ✅ minSdk: 21 (Android 5.0 Lollipop)
- ✅ targetSdk: Latest (يتم تحديده تلقائياً من Flutter)
- ✅ compileSdk: Latest (يتم تحديده تلقائياً من Flutter)

### الأذونات المطلوبة
- ✅ `CAMERA` - للباركود سكانر (اختياري)

## الملفات المهمة 📁

```
android/
├── app/
│   ├── build.gradle.kts          # إعدادات البناء
│   └── src/
│       └── main/
│           ├── AndroidManifest.xml    # الإعدادات والأذونات
│           └── kotlin/
│               └── com/cashier/pos/
│                   └── MainActivity.kt # النشاط الرئيسي
├── build.gradle.kts              # إعدادات المشروع
└── gradle.properties             # خصائص Gradle
```

## استكشاف الأخطاء 🔧

### خطأ: Gradle build failed
```bash
# تنظيف البناء
flutter clean
flutter pub get
flutter run
```

### خطأ: SDK not found
```bash
# تحديث Flutter
flutter upgrade
flutter doctor
```

### خطأ: Device not found
```bash
# التحقق من الأجهزة
flutter devices

# تشغيل emulator
flutter emulators --launch <emulator_id>
```

## الحالة الحالية ✅

- ✅ ملفات Android تم إنشاؤها بنجاح
- ✅ AndroidManifest.xml محدث
- ✅ build.gradle.kts محدث
- ✅ MainActivity.kt محدث
- ✅ التطبيق جاهز للتشغيل على Android

## الخطوات التالية 🎯

1. ✅ تشغيل التطبيق على emulator
2. ⏳ اختبار جميع الميزات
3. ⏳ بناء APK للتوزيع
4. ⏳ إضافة أيقونة مخصصة للتطبيق
5. ⏳ إعداد signing config للإصدار النهائي

## ملاحظات مهمة 📝

1. **اسم التطبيق**: تم تغييره إلى "نظام نقاط البيع" (عربي)
2. **Package Name**: `com.cashier.pos`
3. **minSdk 21**: يدعم Android 5.0 وما فوق (99%+ من الأجهزة)
4. **الكاميرا**: الإذن موجود لكن غير إلزامي (required="false")
