# تعليمات البناء والنشر

## الخطوة 1: تثبيت المتطلبات

### تثبيت Flutter
```bash
# تحقق من التثبيت
flutter doctor

# إذا لم يكن مثبتاً، قم بتحميله من:
# https://flutter.dev/docs/get-started/install
```

### تثبيت التبعيات
```bash
cd e:/4Month/posCashier
flutter pub get
```

## الخطوة 2: التشغيل للتطوير

### على المحاكي
```bash
# تشغيل محاكي Android
flutter emulators --launch <emulator_id>

# تشغيل التطبيق
flutter run
```

### على جهاز حقيقي
```bash
# توصيل الجهاز وتفعيل USB Debugging
# ثم تشغيل:
flutter run
```

## الخطوة 3: بناء APK للإنتاج

### APK واحد (أكبر حجماً، يعمل على جميع الأجهزة)
```bash
flutter build apk --release
```

الملف سيكون في:
```
build/app/outputs/flutter-apk/app-release.apk
```

### APK مقسم (أصغر حجماً، ملف لكل معمارية)
```bash
flutter build apk --split-per-abi --release
```

الملفات ستكون في:
```
build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
build/app/outputs/flutter-apk/app-x86_64-release.apk
```

### App Bundle (للنشر على Google Play)
```bash
flutter build appbundle --release
```

الملف سيكون في:
```
build/app/outputs/bundle/release/app-release.aab
```

## الخطوة 4: التوقيع الرقمي (للنشر)

### إنشاء مفتاح التوقيع
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### إعداد ملف key.properties
أنشئ ملف `android/key.properties`:
```properties
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=<path-to-keystore>
```

### تحديث android/app/build.gradle
أضف قبل `android {`:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
```

وداخل `android {` أضف:
```gradle
signingConfigs {
    release {
        keyAlias keystoreProperties['keyAlias']
        keyPassword keystoreProperties['keyPassword']
        storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
        storePassword keystoreProperties['storePassword']
    }
}
buildTypes {
    release {
        signingConfig signingConfigs.release
    }
}
```

## الخطوة 5: تحسينات الأداء

### تفعيل Obfuscation
في `android/app/build.gradle`:
```gradle
buildTypes {
    release {
        signingConfig signingConfigs.release
        minifyEnabled true
        shrinkResources true
        proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
    }
}
```

## الخطوة 6: اختبار APK

```bash
# تثبيت على جهاز متصل
flutter install

# أو يدوياً
adb install build/app/outputs/flutter-apk/app-release.apk
```

## الخطوة 7: النشر

### Google Play Store
1. إنشاء حساب مطور (25$ رسوم لمرة واحدة)
2. رفع App Bundle
3. ملء معلومات التطبيق
4. إضافة صور ووصف
5. إرسال للمراجعة

### توزيع مباشر
- شارك ملف APK مباشرة
- أو ارفعه على موقعك

## نصائح مهمة

### قبل البناء النهائي:
- ✅ اختبر جميع المميزات
- ✅ تحقق من الأداء
- ✅ اختبر على أجهزة مختلفة
- ✅ راجع الأذونات المطلوبة
- ✅ حدّث رقم الإصدار في pubspec.yaml

### تحديث رقم الإصدار:
في `pubspec.yaml`:
```yaml
version: 1.0.1+2  # 1.0.1 هو رقم الإصدار، 2 هو رقم البناء
```

### حجم APK:
- APK عادي: ~20-30 MB
- APK مقسم: ~15-20 MB لكل ملف
- App Bundle: يتم تحسينه تلقائياً بواسطة Google Play

## استكشاف الأخطاء

### خطأ: Gradle build failed
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk
```

### خطأ: SDK not found
```bash
flutter config --android-sdk <path-to-android-sdk>
```

### خطأ: License not accepted
```bash
flutter doctor --android-licenses
```

## الأوامر المفيدة

```bash
# تنظيف المشروع
flutter clean

# تحديث التبعيات
flutter pub upgrade

# تحليل الكود
flutter analyze

# فحص الأداء
flutter run --profile

# بناء للتطوير مع debug info
flutter build apk --debug

# عرض حجم التطبيق
flutter build apk --analyze-size
```

## الخطوات التالية

بعد البناء الناجح:
1. اختبر التطبيق على أجهزة مختلفة
2. اجمع ملاحظات المستخدمين
3. أصلح الأخطاء
4. أضف مميزات جديدة
5. حدّث الإصدار

## الدعم

للمساعدة:
- راجع [Flutter Documentation](https://flutter.dev/docs)
- راجع [Android Developer Guide](https://developer.android.com)
- ابحث في [Stack Overflow](https://stackoverflow.com/questions/tagged/flutter)
