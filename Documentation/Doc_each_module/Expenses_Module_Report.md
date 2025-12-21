# تقرير موديول المصروفات (Expenses Module)

**تاريخ المراجعة:** 2025-12-17  
**مراجع بواسطة:** AI Code Review  
**حالة الموديول:** ✅ يعمل - تم التحسين

---

## 📋 نظرة عامة

موديول المصروفات في تطبيق POS Cashier مسؤول عن إدارة وتتبع جميع المصروفات التشغيلية للمحل. يتكامل هذا الموديول مع نظام التقارير لتوفير رؤية شاملة عن النفقات.

---

## ✨ التحسينات المنفذة (2025-12-17)

### 1. إضافة ملف تصنيفات المصروفات
- **ملف جديد:** `lib/constants/expense_categories.dart`
- تصنيفات محددة مسبقاً (15 تصنيف)
- إيموجي لكل تصنيف
- لون مخصص لكل تصنيف للرسوم البيانية

### 2. تحسين شاشة إضافة المصروف
- **إضافة Dropdown** للتصنيفات المحددة مسبقاً
- **إمكانية إدخال تصنيف مخصص** (Radio buttons للاختيار)
- **تصميم محسّن** مع Cards
- **دعم RTL** كامل

### 3. تحسين شاشة قائمة المصروفات
- **تجميع المصروفات حسب التاريخ**
- **عرض إجمالي كل يوم**
- **عرض إيموجي وألوان** لكل تصنيف
- **تصميم Cards** محسّن
- **Floating Action Button** للإضافة السريعة

### 4. تحسين شاشة التفاصيل
- **تصميم محسّن** مع إيموجي كبير
- **عرض المبلغ بشكل بارز**
- **أزرار التعديل والحذف** واضحة

### 5. إصلاح ExpenseProvider
- استخدام `ExpenseService.deleteExpense()` بدلاً من الوصول المباشر للـ Database
- إزالة import غير مستخدم

### 6. إصلاح التقارير (ReportService)
تم إصلاح عدم تطابق أسماء الأعمدة بين الاستعلامات والشاشات:

| التقرير | الإصلاح |
|---------|---------|
| ملخص المبيعات اليومية | `totalSales`→`salesCount`, `totalAmount`→`totalSales`, `profit`→`totalProfit` |
| المنتجات الأكثر مبيعاً | `Name`→`productName`, `totalSales`→`totalRevenue` |
| المبيعات حسب المنتج | `quantitySold`→`totalQuantity`, `totalSales`→`totalRevenue`, `profit`→`totalProfit` |
| ملخص المشتريات اليومية | `totalPurchases`→`purchaseCount`, `totalAmount`→`totalPurchases` |

---

## 🗂️ هيكل الملفات

```
lib/
├── constants/
│   └── expense_categories.dart                # تصنيفات المصروفات المحددة مسبقاً (جديد)
├── models/
│   └── expense.dart                           # موديل المصروفات
├── repositories/
│   └── ExpenseService.dart                    # خدمة التعامل مع قاعدة البيانات
├── providers/
│   └── expense_provider.dart                  # Provider لإدارة الحالة
├── screens/
│   └── expenses/
│       ├── expense_list_screen.dart           # شاشة قائمة المصروفات (محسّنة)
│       ├── expense_add_screen.dart            # شاشة إضافة/تعديل المصروف (محسّنة)
│       └── expense_details_screen.dart        # شاشة تفاصيل المصروف (محسّنة)
│   └── reports/
│       └── expense_reports_screen.dart        # شاشة تقارير المصروفات
└── database/
    └── database_helper.dart                   # جدول المصروفات في قاعدة البيانات
```

---

## 📊 هيكل قاعدة البيانات

### جدول Expenses

```sql
CREATE TABLE IF NOT EXISTS Expenses (
  Id INTEGER PRIMARY KEY AUTOINCREMENT,
  Date TEXT NOT NULL,
  Type TEXT NOT NULL,
  Amount REAL NOT NULL DEFAULT 0,
  Notes TEXT,
  CreatedAt TEXT DEFAULT CURRENT_TIMESTAMP
);
```

| العمود | النوع | الوصف |
|--------|-------|-------|
| Id | INTEGER | المعرف الفريد (Auto-increment) |
| Date | TEXT | تاريخ المصروف (ISO 8601) |
| Type | TEXT | نوع/تصنيف المصروف |
| Amount | REAL | قيمة المصروف |
| Notes | TEXT | ملاحظات إضافية (اختياري) |
| CreatedAt | TEXT | تاريخ الإنشاء |

---

## 🔧 المكونات الرئيسية

### 1. نموذج المصروف (Expense Model)

**الملف:** `lib/models/expense.dart`

```dart
class Expense {
  final int? id;
  final String type;
  final double amount;
  final String? notes;
  final DateTime date;
  final DateTime? createdAt;
}
```

**الميزات:**
- ✅ دعم التحويل من/إلى Map للتخزين في SQLite
- ✅ دالة `copyWith` للتعديل غير المتغير (Immutable)
- ✅ معالجة صحيحة لـ null values

---

### 2. خدمة المصروفات (ExpenseService)

**الملف:** `lib/repositories/ExpenseService.dart`

**العمليات المتاحة:**

| الدالة | الوصف | الحالة |
|--------|-------|--------|
| `getAllExpenses()` | جلب جميع المصروفات مرتبة بالتاريخ تنازلياً | ✅ |
| `getExpenseById(id)` | جلب مصروف محدد | ✅ |
| `createExpense(expense)` | إنشاء مصروف جديد | ✅ |
| `updateExpense(expense)` | تحديث مصروف موجود | ✅ |
| `deleteExpense(id)` | حذف مصروف | ✅ |
| `searchExpenses(query)` | البحث في المصروفات | ✅ |
| `getExpensesByDateRange(start, end)` | جلب مصروفات فترة محددة | ✅ |
| `getExpenseStats()` | إحصائيات المصروفات | ✅ |

**إحصائيات `getExpenseStats()`:**
- إجمالي المصروفات
- عدد المصروفات
- المصروفات حسب النوع/التصنيف

---

### 3. Provider المصروفات (ExpenseProvider)

**الملف:** `lib/providers/expense_provider.dart`

**الوظائف:**
- إدارة حالة قائمة المصروفات
- إدارة حالة التحميل والأخطاء
- CRUD operations مع إشعار المستمعين

**⚠️ ملاحظة مهمة:** في دالة `deleteExpense`، يتم استخدام `DatabaseHelper` مباشرة بدلاً من `ExpenseService`:

```dart
// الكود الحالي (يحتاج تحسين)
Future<bool> deleteExpense(int id) async {
  try {
    final db = await DatabaseHelper.instance.database;
    await db.delete('Expenses', where: 'Id = ?', whereArgs: [id]);
    // ...
  }
}
```

**التوصية:** استخدام `_expenseService.deleteExpense(id)` للتناسق.

---

### 4. شاشات المصروفات

#### شاشة القائمة (ExpenseListScreen)
- عرض قائمة المصروفات
- إمكانية الإضافة من AppBar
- التنقل لتفاصيل كل مصروف
- ✅ تحديث تلقائي بعد الإضافة/التعديل

#### شاشة الإضافة/التعديل (ExpenseAddScreen)
- نموذج إدخال للنوع، المبلغ، الملاحظات
- اختيار التاريخ
- Validation للحقول المطلوبة
- ✅ دعم الإضافة والتعديل في نفس الشاشة

#### شاشة التفاصيل (ExpenseDetailsScreen)
- عرض تفاصيل المصروف
- زر التعديل
- زر الحذف مع تأكيد

---

## 📈 تقارير المصروفات

### تقرير المصروفات (ExpenseReportsScreen)

**الملف:** `lib/screens/reports/expense_reports_screen.dart`

**الميزات:**
- ✅ تبويبان: "حسب النوع" و "يومي"
- ✅ اختيار نطاق التاريخ
- ✅ تصدير إلى CSV
- ✅ شريط تقدم نسبي لكل نوع
- ✅ حساب الإجمالي والمتوسط اليومي

#### تقرير حسب النوع
- يعرض كل نوع مصروف مع إجمالي المبلغ
- نسبة كل نوع من الإجمالي
- ترتيب تنازلي حسب المبلغ

#### تقرير يومي
- ملخص المصروفات لكل يوم
- عدد المعاملات
- إجمالي المبلغ

### استعلامات التقارير (في ReportService)

```dart
// تقرير حسب النوع
getExpenseByType(startDate, endDate)

// ملخص يومي
getDailyExpenseSummary(startDate, endDate)
```

---

## 🔗 التكامل مع الموديولات الأخرى

### 1. التكامل مع تقرير نهاية اليوم
المصروفات تُحسب في:
- `getDailyOverview`: إجمالي مصروفات اليوم
- `getEndOfDaySummary`: عدد وإجمالي المصروفات
- `getDailyCashFlow`: تظهر كتدفق نقدي خارج

### 2. التكامل مع حساب الربح
```dart
// في getDailyOverview
final grossProfit = sales - cogs;
final netProfit = grossProfit - expenses; // المصروفات تُخصم
```

### 3. التكامل مع التدفق النقدي
```dart
// في getDailyCashFlow
final totalOutflow = purchasePayments + expenses;
final netCashFlow = income - totalOutflow;
```

---

## ⚠️ المشاكل الموجودة والتوصيات

### المشاكل التي تم حلها ✅

| # | المشكلة | الحالة |
|---|---------|--------|
| 1 | عدم وجود تصنيفات محددة مسبقاً للمصروفات | ✅ تم الحل - تم إضافة `expense_categories.dart` |
| 2 | استخدام DatabaseHelper مباشرة في deleteExpense | ✅ تم الحل - يستخدم الآن ExpenseService |

### المشاكل المتبقية (مستقبلية)

| # | المشكلة | الخطورة | الحل المقترح |
|---|---------|---------|--------------|
| 1 | عدم وجود ربط بحساب/خزنة معينة | منخفضة | إضافة حقل AccountId أو PaymentMethod |
| 2 | عدم وجود مرفقات للمصروفات | منخفضة | إضافة حقل ImagePath |

---

## 🚀 التحسينات المقترحة

### 1. إضافة تصنيفات محددة مسبقاً (مهمة جداً)

```dart
// قائمة تصنيفات مقترحة
const List<String> expenseCategories = [
  'إيجار',
  'رواتب',
  'كهرباء',
  'مياه',
  'صيانة',
  'نقل',
  'تسويق',
  'ضرائب',
  'مشتريات متفرقة',
  'أخرى',
];
```

**التنفيذ في شاشة الإضافة:**
```dart
DropdownButtonFormField<String>(
  value: _selectedType,
  items: expenseCategories.map((type) => 
    DropdownMenuItem(value: type, child: Text(type))
  ).toList(),
  onChanged: (value) => setState(() => _selectedType = value),
  decoration: InputDecoration(labelText: 'تصنيف المصروف'),
);
```

### 2. إضافة طريقة الدفع

**تعديل جدول قاعدة البيانات:**
```sql
ALTER TABLE Expenses ADD COLUMN PaymentMethod TEXT DEFAULT 'Cash';
```

**تعديل الموديل:**
```dart
class Expense {
  // ... existing fields
  final String? paymentMethod; // Cash, BankTransfer, etc.
}
```

### 3. إضافة المرفقات

```sql
ALTER TABLE Expenses ADD COLUMN ImagePath TEXT;
```

### 4. تقرير مقارنة شهرية للمصروفات

**إضافة في ReportService:**
```dart
Future<List<Map<String, dynamic>>> getMonthlyExpenseComparison({int months = 6}) async {
  final db = await _dbHelper.database;
  
  final result = await db.rawQuery('''
    SELECT 
      strftime('%Y-%m', Date) as month,
      COUNT(*) as expenseCount,
      SUM(Amount) as totalAmount
    FROM Expenses
    WHERE Date >= date('now', '-' || ? || ' months')
    GROUP BY strftime('%Y-%m', Date)
    ORDER BY month DESC
  ''', [months]);
  
  return List<Map<String, dynamic>>.from(result);
}
```

### 5. تقرير أكبر المصروفات

```dart
Future<List<Map<String, dynamic>>> getTopExpenses({
  required DateTime startDate,
  required DateTime endDate,
  int limit = 10,
}) async {
  final db = await _dbHelper.database;
  
  final result = await db.rawQuery('''
    SELECT *
    FROM Expenses
    WHERE date(Date) BETWEEN date(?) AND date(?)
    ORDER BY Amount DESC
    LIMIT ?
  ''', [startDate.toIso8601String().split('T')[0], 
        endDate.toIso8601String().split('T')[0], 
        limit]);
  
  return List<Map<String, dynamic>>.from(result);
}
```

---

## 📦 الكود المقترح للتحسينات

### ملف: expense_categories.dart (جديد)

```dart
// lib/constants/expense_categories.dart

class ExpenseCategories {
  static const List<String> categories = [
    'إيجار',
    'رواتب وأجور',
    'كهرباء',
    'مياه',
    'غاز',
    'صيانة وإصلاحات',
    'نقل ومواصلات',
    'تسويق وإعلان',
    'ضرائب ورسوم',
    'اتصالات وإنترنت',
    'مستلزمات مكتبية',
    'نظافة',
    'تأمينات',
    'مشتريات متفرقة',
    'أخرى',
  ];
  
  static String getIcon(String category) {
    switch (category) {
      case 'إيجار': return '🏠';
      case 'رواتب وأجور': return '👥';
      case 'كهرباء': return '⚡';
      case 'مياه': return '💧';
      case 'غاز': return '🔥';
      case 'صيانة وإصلاحات': return '🔧';
      case 'نقل ومواصلات': return '🚗';
      case 'تسويق وإعلان': return '📢';
      case 'ضرائب ورسوم': return '📋';
      case 'اتصالات وإنترنت': return '📶';
      case 'مستلزمات مكتبية': return '📎';
      case 'نظافة': return '🧹';
      case 'تأمينات': return '🛡️';
      default: return '💰';
    }
  }
}
```

---

## ✅ ملخص حالة الموديول (بعد التحسينات)

| المكون | الحالة | الملاحظات |
|--------|--------|-----------|
| Model | ✅ جيد | كامل الوظائف |
| Service | ✅ جيد | مكتمل الوظائف |
| Provider | ✅ جيد | يستخدم ExpenseService بشكل متناسق |
| Categories | ✅ جديد | 15 تصنيف مع إيموجي وألوان |
| List Screen | ✅ محسّن | تجميع بالتاريخ + إيموجي |
| Add Screen | ✅ محسّن | Dropdown + تصنيف مخصص + تصميم Cards |
| Details Screen | ✅ محسّن | تصميم احترافي مع إيموجي كبير |
| Reports | ✅ جيد | تصدير CSV يعمل |
| Database | ✅ جيد | مكتمل |

---

## 🎯 خطة التنفيذ المستقبلية (اختياري)

1. **تم تنفيذه ✅:**
   - ~~إضافة Dropdown للتصنيفات في شاشة الإضافة~~
   - ~~إصلاح deleteExpense في Provider~~
   - ~~تحسين واجهة قائمة المصروفات~~
   - ~~تحسين واجهة تفاصيل المصروف~~

2. **الأولوية المتوسطة (مستقبلي):**
   - إضافة حقل PaymentMethod
   - إضافة تقرير مقارنة شهرية للمصروفات

3. **الأولوية المنخفضة (مستقبلي):**
   - إضافة دعم المرفقات (صور الفواتير)
   - إضافة تقرير أكبر المصروفات

---

## 📝 الخلاصة

موديول المصروفات **يعمل بشكل ممتاز** ويغطي جميع الاحتياجات الأساسية لنظام POS صغير. 

### ما تم تحقيقه:
- ✅ نظام CRUD كامل للمصروفات
- ✅ تصنيفات محددة مسبقاً مع إمكانية إضافة تصنيف مخصص
- ✅ واجهة مستخدم احترافية مع إيموجي وألوان
- ✅ تجميع المصروفات حسب التاريخ مع عرض الإجمالي
- ✅ تقارير المصروفات مع تصدير CSV
- ✅ تكامل كامل مع باقي الموديولات (التقارير، التدفق النقدي، حساب الأرباح)

الموديول جاهز للاستخدام في بيئة الإنتاج.
