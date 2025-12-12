# تحديث Schema قاعدة البيانات

## التغييرات الرئيسية

تم تحديث قاعدة البيانات والنماذج لتتوافق مع الـ Schema الجديد:

### 1. جدول المنتجات (Products)
**التغييرات:**
- تغيير `id` من TEXT إلى INTEGER AUTOINCREMENT
- تغيير `purchase_price` إلى `CostPrice`
- تغيير `selling_price` إلى `SalePrice`
- تغيير `stock_quantity` إلى `Quantity` (REAL بدلاً من INTEGER)
- تغيير `min_stock_level` إلى `MinQuantity`
- إزالة `category` و `description`
- جعل `Barcode` NOT NULL و UNIQUE

### 2. جدول المشتريات (Purchases)
**التغييرات:**
- تغيير `id` من TEXT إلى INTEGER AUTOINCREMENT
- تغيير `purchase_date` إلى `Date`
- إضافة `SupplierName` بدلاً من `supplier_id`
- إضافة `RemainingAmount`
- إضافة `Discount`
- تغيير `payment_status` إلى `PaymentType` مع قيم محددة

### 3. تفاصيل المشتريات (PurchaseDetails)
**التغييرات:**
- تغيير الاسم من `purchase_items` إلى `PurchaseDetails`
- تغيير `unit_price` إلى `Price`
- تغيير `total_price` إلى `Total`
- تغيير `quantity` إلى REAL

### 4. جدول المبيعات (Sales)
**التغييرات:**
- تغيير `id` من TEXT إلى INTEGER AUTOINCREMENT
- تغيير `sale_date` إلى `Date`
- إزالة `customer_phone`, `subtotal`, `tax`, `paid_amount`, `payment_method`, `payment_status`
- إضافة `RemainingAmount`
- إضافة `Discount`
- إضافة `PaymentType`

### 5. تفاصيل المبيعات (SaleDetails)
**التغييرات:**
- تغيير الاسم من `sale_items` إلى `SaleDetails`
- إزالة `product_name`
- تغيير `unit_price` إلى `Price`
- تغيير `total_price` إلى `Total`
- تغيير `quantity` إلى REAL

### 6. جدول المصروفات (Expenses)
**التغييرات:**
- تغيير `id` من TEXT إلى INTEGER AUTOINCREMENT
- تغيير `expense_date` إلى `Date`
- تغيير `category` إلى `Type`
- تغيير `description` إلى `Notes`
- إزالة `payment_method`

### 7. جداول جديدة

#### PurchasePayments (مدفوعات المشتريات)
```sql
CREATE TABLE PurchasePayments (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    PurchaseId INTEGER NOT NULL,
    Date TEXT NOT NULL,
    Amount REAL NOT NULL DEFAULT 0,
    PaymentMethod TEXT DEFAULT 'Cash',
    Notes TEXT,
    FOREIGN KEY (PurchaseId) REFERENCES Purchases(Id) ON DELETE CASCADE
)
```

#### SalePayments (مدفوعات المبيعات)
```sql
CREATE TABLE SalePayments (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    SaleId INTEGER NOT NULL,
    Date TEXT NOT NULL,
    Amount REAL NOT NULL DEFAULT 0,
    PaymentMethod TEXT DEFAULT 'Cash',
    Notes TEXT,
    FOREIGN KEY (SaleId) REFERENCES Sales(Id) ON DELETE CASCADE
)
```

## الملفات المحدثة

### النماذج (Models):
1. ✅ `lib/models/product.dart` - محدث
2. ✅ `lib/models/purchase.dart` - محدث (PurchaseDetail)
3. ✅ `lib/models/sale.dart` - محدث (SaleDetail)
4. ✅ `lib/models/expense.dart` - محدث
5. ✅ `lib/models/payment.dart` - جديد (PurchasePayment, SalePayment)

### قاعدة البيانات:
1. ✅ `lib/database/database_helper.dart` - محدث بالكامل

## الملفات التي تحتاج تحديث

### Providers (تحتاج تعديل):
1. ⚠️ `lib/providers/product_provider.dart` - يحتاج تحديث
2. ⚠️ `lib/providers/purchase_provider.dart` - يحتاج تحديث
3. ⚠️ `lib/providers/sales_provider.dart` - يحتاج تحديث
4. ⚠️ `lib/providers/expense_provider.dart` - يحتاج تحديث

### الشاشات (تحتاج تعديل):
1. ⚠️ `lib/screens/products/*` - تحتاج تحديث
2. ⚠️ `lib/screens/sales/*` - تحتاج تحديث
3. ⚠️ `lib/screens/purchases/*` - تحتاج تحديث
4. ⚠️ `lib/screens/expenses/*` - تحتاج تحديث

## ملاحظات مهمة

### تغيير نوع المفتاح الأساسي:
- **قديم**: TEXT (UUID)
- **جديد**: INTEGER AUTOINCREMENT

هذا يعني:
- لا حاجة لمكتبة `uuid` بعد الآن
- قاعدة البيانات تولد المفاتيح تلقائياً
- أسرع في الأداء
- أصغر في الحجم

### تغيير أنواع البيانات:
- **Quantity**: من INTEGER إلى REAL (لدعم الكسور)
- **Price/Amount**: REAL (لدعم الكسور العشرية)

### نظام المدفوعات الجديد:
- يمكن الآن تسجيل دفعات متعددة لكل فاتورة
- تتبع أفضل للمدفوعات الجزئية
- سجل كامل لجميع المدفوعات

## خطوات التطبيق

### 1. حذف قاعدة البيانات القديمة
عند التشغيل الأول، سيتم إنشاء قاعدة بيانات جديدة بالـ Schema المحدث.

### 2. تحديث الـ Providers
يجب تحديث جميع الـ Providers لاستخدام:
- INTEGER بدلاً من String للـ IDs
- أسماء الأعمدة الجديدة
- النماذج المحدثة

### 3. تحديث الشاشات
يجب تحديث جميع الشاشات لاستخدام:
- الحقول الجديدة
- أنواع البيانات المحدثة

## الخطوة التالية

قم بتشغيل:
```bash
flutter pub get
flutter clean
flutter run
```

سيتم إنشاء قاعدة بيانات جديدة تلقائياً عند أول تشغيل.
