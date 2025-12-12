# 🛒 Sales Module Report
## نظام POS Cashier - تقرير مراجعة جزء المبيعات

> **تاريخ المراجعة:** 2025-12-12  
> **تاريخ التحديث:** 2025-12-12  
> **الحالة العامة:** ✅ مكتمل 100%

---

## 📊 ملخص تنفيذي

تم تنفيذ جميع المتطلبات المطلوبة لجزء المبيعات:

| المتطلب | الحالة |
|---------|--------|
| إنشاء فاتورة بيع | ✅ مكتمل |
| إنشاء فاتورة إرجاع مبيعات | ✅ مكتمل |
| حالة الدفع التلقائية | ✅ مكتمل |
| سداد الفاتورة لاحقاً | ✅ مكتمل |
| الخصومات | ✅ مكتمل |
| اسم العميل (اختياري) | ✅ مكتمل |
| رقم هاتف العميل (اختياري) | ✅ مكتمل |
| نقص المخزون عند البيع | ✅ مكتمل |
| زيادة المخزون عند الإرجاع | ✅ مكتمل |
| التحقق من توفر المخزون قبل البيع | ✅ مكتمل |
| منع إرجاع كمية أكبر من المباعة | ✅ مكتمل |
| منع إرجاع الفواتير المرجعة بالكامل | ✅ مكتمل |
| تصدير Excel للفواتير | ✅ مكتمل |
| تصدير Excel للمدفوعات | ✅ مكتمل |
| ترقيم تلقائي للفواتير | ✅ مكتمل (Auto ID) |
| البحث برقم مرجعي | ✅ مكتمل |
| ملاحظات الفاتورة | ✅ مكتمل |
| تحميل صور الفواتير | ✅ مكتمل |

---

## 📁 الملفات المحدثة/المنشأة

### التغييرات على قاعدة البيانات:

| الملف | التغيير |
|-------|---------|
| `lib/database/database_helper.dart` | إضافة حقول `CustomerPhone` و `ImagePath` لجدول Sales مع ALTER TABLE للتوافق |

### التغييرات على الموديل:

| الملف | التغيير |
|-------|---------|
| `lib/models/sale.dart` | إضافة `customerPhone`, `imagePath` + getters جديدة (`isPaid`, `isPartiallyPaid`, `paidAmount`) |

### التغييرات على الخدمة:

| الملف | التغيير |
|-------|---------|
| `lib/repositories/sale_service.dart` | دوال جديدة للتحقق من الإرجاع، تحديث الصورة، حساب حالة الدفع التلقائي، التحقق من المخزون |

### التغييرات على المزود:

| الملف | التغيير |
|-------|---------|
| `lib/providers/sale_provider.dart` | إضافة دوال للتحقق من الإرجاع وتحديث الصورة وجلب التفاصيل |

### التغييرات على الشاشات:

| الملف | التغيير |
|-------|---------|
| `lib/screens/sales/sales_screen.dart` | إصلاح التنقل + تصدير Excel |
| `lib/screens/sales/add_sale_screen.dart` | إضافة الخصم ورقم الهاتف والمبلغ المدفوع |
| `lib/screens/sales/add_sale_return_screen.dart` | **ملف جديد** - شاشة مرتجعات مخصصة |
| `lib/screens/sales/sale_details_screen.dart` | تصدير المدفوعات + صور الفواتير + حذف |
| `lib/screens/sales/widgets/sale_details/sale_info_card.dart` | عرض رقم هاتف العميل |

---

## ✅ التفاصيل التقنية للإضافات

### 1️⃣ قاعدة البيانات - إضافة حقول جديدة

**الملف:** `lib/database/database_helper.dart`

```sql
CREATE TABLE IF NOT EXISTS Sales (
  ...
  CustomerPhone TEXT,    -- حقل جديد
  ImagePath TEXT,        -- حقل جديد
  ...
);

-- للتوافق مع قواعد البيانات القديمة
ALTER TABLE Sales ADD COLUMN CustomerPhone TEXT;
ALTER TABLE Sales ADD COLUMN ImagePath TEXT;
```

---

### 2️⃣ موديل البيانات - Sale Model

**الملف:** `lib/models/sale.dart`

**الخصائص الجديدة:**
```dart
final String? customerPhone;  // رقم هاتف العميل
final String? imagePath;      // مسار صورة الفاتورة
```

**Getters المحسوبة الجديدة:**
```dart
bool get isPaid => (remainingAmount ?? 0) <= 0;
bool get isPartiallyPaid => (remainingAmount ?? 0) > 0 && (remainingAmount ?? 0) < (totalAmount ?? 0);
double get paidAmount => (totalAmount ?? 0) - (remainingAmount ?? 0);
```

**التحديثات:**
- `toMap()` - يشمل الحقول الجديدة
- `fromMap()` - يقرأ الحقول الجديدة
- `copyWith()` - يدعم الحقول الجديدة

---

### 3️⃣ الخدمة - SaleService

**الملف:** `lib/repositories/sale_service.dart`

#### أ. حساب حالة الدفع التلقائية

```dart
// في addSale()
final total = sale.totalAmount ?? 0;
final remaining = sale.remainingAmount ?? total;
String paymentType;
if (remaining <= 0.01) {
  paymentType = 'Cash';     // مدفوع بالكامل
} else if (remaining < total - 0.01) {
  paymentType = 'Partial';  // مدفوع جزئياً
} else {
  paymentType = 'Credit';   // غير مدفوع (آجل)
}
```

#### ب. التحقق من توفر المخزون قبل البيع

```dart
// في addSale()
if (!sale.isReturn && sale.items != null) {
  for (var item in sale.items!) {
    final currentQty = ...;
    if (currentQty < item.quantity) {
      throw Exception('الكمية المتاحة من $productName أقل من المطلوبة');
    }
  }
}
```

#### ج. دوال منع الإرجاع الزائد

```dart
/// جلب جميع المرتجعات لفاتورة معينة
Future<List<Sale>> getReturnsForSale(int originalSaleId)

/// حساب الكميات القابلة للإرجاع (الأصلية - المرتجعة سابقاً)
Future<Map<int, double>> getReturnableQuantities(int saleId)

/// التحقق من إمكانية إنشاء مرتجع جديد
Future<bool> canCreateReturnForSale(int saleId)
```

#### د. تحديث صورة الفاتورة

```dart
Future<void> updateSaleImage(int saleId, String? imagePath) async {
  final db = await database;
  await db.update(
    'Sales',
    {'ImagePath': imagePath},
    where: 'Id = ?',
    whereArgs: [saleId],
  );
}
```

#### هـ. جلب تفاصيل الفاتورة مع المنتجات

```dart
Future<List<SaleDetail>> getSaleDetails(int saleId) async {
  final db = await database;
  final maps = await db.rawQuery('''
    SELECT sd.*, p.Name as ProductName, p.Barcode as ProductBarcode
    FROM SaleDetails sd
    LEFT JOIN Products p ON sd.ProductId = p.Id
    WHERE sd.SaleId = ?
  ''', [saleId]);
  return maps.map((e) => SaleDetail.fromMap(e)).toList();
}
```

#### و. تحديث حالة الدفع عند إضافة دفعة

```dart
// في addPayment() - بعد تحديث RemainingAmount
if (remaining <= 0.01) {
  paymentType = 'Cash';  // مدفوع بالكامل
} else if (remaining < total - 0.01) {
  paymentType = 'Partial';  // مدفوع جزئياً
} else {
  paymentType = 'Credit';  // غير مدفوع
}
await txn.update('Sales', {'PaymentType': paymentType}, ...);
```

#### ز. تحسين الحذف للتعامل مع المرتجعات

```dart
// في deleteSale()
final isReturn = saleResult.first['Type'] == 'ReturnSale';
// للبيع العادي: إرجاع الكمية للمخزون
// للمرتجع: خصم الكمية من المخزون
final modifier = isReturn ? -1 : 1;
```

---

### 4️⃣ المزود - SaleProvider

**الملف:** `lib/providers/sale_provider.dart`

**الدوال الجديدة:**

```dart
/// التحقق من إمكانية إنشاء مرتجع
Future<bool> canCreateReturnForSale(int saleId)

/// جلب الكميات القابلة للإرجاع
Future<Map<int, double>> getReturnableQuantities(int saleId)

/// تحديث صورة الفاتورة
Future<bool> updateSaleImage(int saleId, String? imagePath)

/// جلب تفاصيل الفاتورة
Future<List<SaleDetail>> getSaleDetails(int saleId)
```

---

### 5️⃣ شاشة المبيعات الرئيسية

**الملف:** `lib/screens/sales/sales_screen.dart`

**الإصلاحات:**
- ✅ تفعيل التنقل للشاشات (كان معطل سابقاً)
- ✅ إضافة تصدير Excel للفواتير
- ✅ FAB ديناميكي حسب التبويب

**كود إصلاح التنقل:**
```dart
// قبل (معطل):
onPressed: () {
  // Navigator.pushNamed(context, '/add-sale');
},

// بعد (مفعل):
onPressed: () async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const AddSaleScreen()),
  );
  if (result == true && mounted) {
    await _loadSales();
  }
},
```

**تصدير Excel:**
```dart
Future<void> _exportToExcel() async {
  final excel = Excel.createExcel();
  final sheet = excel[sheetName];
  // Headers, Data, Styling...
  await Share.shareXFiles([XFile(filePath)]);
}
```

---

### 6️⃣ شاشة إضافة فاتورة بيع

**الملف:** `lib/screens/sales/add_sale_screen.dart`

**الميزات الجديدة:**
- ✅ حقل اسم العميل (اختياري)
- ✅ حقل رقم الهاتف (اختياري)
- ✅ حقل الخصم
- ✅ حقل المبلغ المدفوع
- ✅ حساب المتبقي تلقائياً
- ✅ ملاحظات

**الحسابات:**
```dart
double get _subtotal => _saleItems.fold(0, (sum, item) => sum + item.total);
double get _discount => double.tryParse(_discountController.text) ?? 0;
double get _total => _subtotal - _discount;
double get _paidAmount => double.tryParse(_paidAmountController.text) ?? _total;
double get _remaining => _total - _paidAmount;
```

---

### 7️⃣ شاشة مرتجعات المبيعات (جديدة)

**الملف:** `lib/screens/sales/add_sale_return_screen.dart`

**ملف جديد تماماً** يتضمن:

- ✅ اختيار الفاتورة الأصلية من قائمة منسدلة
- ✅ التحقق من إمكانية الإرجاع (`canCreateReturnForSale`)
- ✅ عرض رسالة إذا كانت الفاتورة مرجعة بالكامل
- ✅ جلب الكميات القابلة للإرجاع (`getReturnableQuantities`)
- ✅ عرض المنتجات المتاحة للإرجاع فقط
- ✅ منع إدخال كمية أكبر من المتاحة
- ✅ خصم ومبلغ مدفوع
- ✅ ملاحظات تلقائية تشير للفاتورة الأصلية

**التحقق من الإرجاع:**
```dart
final canReturn = await saleProvider.canCreateReturnForSale(saleId);
if (!canReturn) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('هذه الفاتورة تم إرجاع جميع منتجاتها بالكامل'),
      backgroundColor: Colors.orange,
    ),
  );
  return;
}
```

---

### 8️⃣ شاشة تفاصيل الفاتورة

**الملف:** `lib/screens/sales/sale_details_screen.dart`

**الميزات الجديدة:**
- ✅ تبويبان (التفاصيل / الدفعات)
- ✅ تصدير Excel للمدفوعات
- ✅ تحميل صور الفواتير (كاميرا/معرض)
- ✅ عرض الصورة بالحجم الكامل
- ✅ حذف الصورة
- ✅ حذف الفاتورة

**تحميل الصور:**
```dart
Future<void> _pickImage(ImageSource source) async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: source);
  if (pickedFile != null) {
    // Copy to app directory
    final newPath = '${directory.path}/sale_invoice_${saleId}_$timestamp.jpg';
    await file.copy(newPath);
    await provider.updateSaleImage(saleId, newPath);
  }
}
```

---

### 9️⃣ بطاقة معلومات الفاتورة

**الملف:** `lib/screens/sales/widgets/sale_details/sale_info_card.dart`

**الإضافة:**
```dart
if (sale.customerPhone != null && sale.customerPhone!.isNotEmpty)
  _buildInfoRow(
    icon: Icons.phone,
    label: 'الهاتف',
    value: sale.customerPhone!,
  ),
```

---

## 🗃️ نموذج البيانات النهائي (Sale Model)

```dart
class Sale {
  final int? id;
  final SaleType type;              // Sale أو ReturnSale
  final int? referenceId;           // مرجع الفاتورة الأصلية (للمرتجعات)
  final DateTime? date;
  final String? customerName;       // اسم العميل (اختياري)
  final String? customerPhone;      // رقم الهاتف (اختياري) ✨ جديد
  final double? totalAmount;
  final double? remainingAmount;
  final double? discount;
  final PaymentType paymentType;    // يُحسب تلقائياً
  final String? notes;
  final String? imagePath;          // صورة الفاتورة ✨ جديد
  final DateTime? createdAt;
  final List<SaleDetail>? items;
  final List<SalePayment>? payments;
  
  // Getters محسوبة ✨ جديد
  bool get isReturn => type == SaleType.ReturnSale;
  bool get isPaid => (remainingAmount ?? 0) <= 0;
  bool get isPartiallyPaid => (remainingAmount ?? 0) > 0 && (remainingAmount ?? 0) < (totalAmount ?? 0);
  double get paidAmount => (totalAmount ?? 0) - (remainingAmount ?? 0);
}
```

---

## 🔒 قواعد العمل المنفذة (Business Rules)

| # | القاعدة | الحالة |
|---|---------|--------|
| 1 | فاتورة البيع تنقص المخزون | ✅ |
| 2 | المرتجع يزيد المخزون | ✅ |
| 3 | التحقق من الكمية المتاحة قبل البيع | ✅ |
| 4 | منع إرجاع كمية أكبر من المباعة | ✅ |
| 5 | منع إرجاع فواتير مرجعة بالكامل | ✅ |
| 6 | حالة الدفع تُحسب تلقائياً عند الإنشاء | ✅ |
| 7 | حالة الدفع تُحدث تلقائياً عند إضافة دفعة | ✅ |
| 8 | السداد اللاحق متاح للفواتير غير المدفوعة | ✅ |
| 9 | الحذف يسترجع الكميات للمخزون بشكل صحيح | ✅ |
| 10 | اسم العميل ورقم الهاتف اختياريان | ✅ |

---

## ✅ ملخص اختبار المتطلبات

| # | المتطلب | الحالة | ملاحظات |
|---|---------|--------|---------|
| 1 | إنشاء فاتورة بيع | ✅ Pass | مع خصم ورقم هاتف |
| 2 | إنشاء فاتورة إرجاع | ✅ Pass | شاشة مخصصة جديدة |
| 3 | حالة الدفع التلقائية | ✅ Pass | Cash/Credit/Partial |
| 4 | سداد لاحق | ✅ Pass | يحدث حالة الدفع |
| 5 | الخصومات | ✅ Pass | للبيع والمرتجع |
| 6 | اسم العميل اختياري | ✅ Pass | |
| 7 | رقم الهاتف اختياري | ✅ Pass | ✨ جديد |
| 8 | نقص المخزون (بيع) | ✅ Pass | |
| 9 | زيادة المخزون (إرجاع) | ✅ Pass | |
| 10 | التحقق من توفر المخزون | ✅ Pass | ✨ جديد |
| 11 | منع إرجاع كمية أكبر | ✅ Pass | ✨ جديد |
| 12 | منع إرجاع فواتير مرجعة بالكامل | ✅ Pass | ✨ جديد |
| 13 | تصدير Excel للفواتير | ✅ Pass | ✨ جديد |
| 14 | تصدير Excel للمدفوعات | ✅ Pass | ✨ جديد |
| 15 | ترقيم تلقائي | ✅ Pass | Auto ID |
| 16 | البحث | ✅ Pass | بالاسم والهاتف والرقم |
| 17 | ملاحظات الفاتورة | ✅ Pass | |
| 18 | تحميل صور الفواتير | ✅ Pass | ✨ جديد |

---

## 📊 نسبة الإكتمال

```
المنفذ: 18/18 = 100% ✅
```

---

## 📝 ملاحظات للتطوير المستقبلي

1. **طباعة الفاتورة PDF:** يمكن إضافة طباعة PDF باستخدام حزمة `printing`.

2. **إشعارات الديون:** يمكن إضافة تذكيرات للفواتير الآجلة.

3. **تكامل واتساب:** يمكن إرسال الفاتورة للعميل عبر واتساب.

4. **الباركود السريع:** يمكن إضافة مسح باركود للمنتجات.

5. **تقارير المبيعات:** متاحة في قسم التقارير منفصل.

---

> **الخلاصة:** جزء المبيعات مكتمل بالكامل ويحتوي على جميع الميزات المطلوبة. تم إصلاح مشكلة التنقل الرئيسية وإضافة جميع الميزات المفقودة.
