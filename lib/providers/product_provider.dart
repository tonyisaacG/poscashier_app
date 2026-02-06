// providers/product_provider.dart
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/product.dart';
import '../services/app_logger.dart';

// مزود إدارة حالة المنتجات
class ProductProvider with ChangeNotifier {
  // الاتصال بقاعدة البيانات
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // قائمة المنتجات
  List<Product> _products = [];

  // حالة التحميل
  bool _isLoading = false;

  // رسالة الخطأ
  String? _error;

  // الحصول على قائمة المنتجات
  List<Product> get products => _products;

  // الحصول على حالة التحميل
  bool get isLoading => _isLoading;

  // الحصول على رسالة الخطأ
  String? get error => _error;

  // الحصول على المنتجات القليلة (أقل من الحد الأدنى)
  List<Product> get lowStockProducts {
    return _products.where((p) => p.isLowStock).toList();
  }

  // الحصول على المنتجات المتوفرة (الكمية أكبر من صفر)
  List<Product> get availableProducts {
    return _products.where((p) => p.quantity > 0).toList();
  }

  // الحصول على المنتجات غير المتوفرة
  List<Product> get outOfStockProducts {
    return _products.where((p) => p.quantity <= 0).toList();
  }

  /// Update product quantity (for purchases and returns)
  /// [isReturn] should be true when returning items to inventory
  Future<bool> updateProductQuantity(int productId, double quantity, {bool isReturn = false}) async {
    try {
      final db = await _dbHelper.database;
      
      // Get current product
      final productData = await db.query(
        'Products',
        where: 'Id = ?',
        whereArgs: [productId],
      );

      if (productData.isEmpty) {
        _error = 'Product not found';
        return false;
      }

      final product = Product.fromMap(productData.first);
      final newQuantity = isReturn 
          ? product.quantity + quantity  // Add back to inventory for returns
          : product.quantity - quantity; // Subtract from inventory for sales

      // Update product quantity
      await db.update(
        'Products',
        {'Quantity': newQuantity},
        where: 'Id = ?',
        whereArgs: [productId],
      );

      // Refresh products list
      await loadProducts();
      return true;
    } catch (e, stack) {
      _error = 'Error updating product quantity: $e';
      AppLogger.error(_error!, e, stack);
      return false;
    }
  }

  // تحميل جميع المنتجات من قاعدة البيانات
  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await _dbHelper.database;
      final data = await db.query(
        'Products',
        orderBy: 'Name ASC',
      );
      _products = data.map((item) => Product.fromMap(item)).toList();
      _error = null;
    } catch (e, stack) {
      _error = 'خطأ في تحميل المنتجات: $e';
      AppLogger.error(_error!, e, stack);
    }

    _isLoading = false;
    notifyListeners();
  }

  // إضافة منتج جديد
  Future<bool> addProduct(Product product) async {
    try {
      _error = null;
      final db = await _dbHelper.database;

      // التحقق من عدم تكرار الباركود
      final existing = await db.query(
        'Products',
        where: 'Barcode = ?',
        whereArgs: [product.barcode],
      );

      if (existing.isNotEmpty) {
        _error = 'الباركود موجود مسبقاً';
        notifyListeners();
        return false;
      }

      await db.insert('Products', product.toMap());
      await loadProducts();
      return true;
    } catch (e, stack) {
      _error = 'خطأ في إضافة المنتج: $e';
      AppLogger.error(_error!, e, stack);
      notifyListeners();
      return false;
    }
  }

  // تحديث منتج موجود
  Future<bool> updateProduct(Product product) async {
    try {
      _error = null;
      final db = await _dbHelper.database;

      // التحقق من عدم تكرار الباركود مع منتجات أخرى
      final existing = await db.query(
        'Products',
        where: 'Barcode = ? AND Id != ?',
        whereArgs: [product.barcode, product.id],
      );

      if (existing.isNotEmpty) {
        _error = 'الباركود موجود مسبقاً لدى منتج آخر';
        notifyListeners();
        return false;
      }

      final updatedProduct = product.copyWith(updatedAt: DateTime.now());
      await db.update(
        'Products',
        updatedProduct.toMap(),
        where: 'Id = ?',
        whereArgs: [product.id],
      );
      await loadProducts();
      return true;
    } catch (e) {
      _error = 'خطأ في تحديث المنتج: $e';
      print(_error);
      notifyListeners();
      return false;
    }
  }

  // حذف منتج
  Future<bool> deleteProduct(int id) async {
    try {
      _error = null;
      final db = await _dbHelper.database;

      // التحقق من عدم وجود معاملات مرتبطة بالمنتج
      final purchaseDetails = await db.query(
        'PurchaseDetails',
        where: 'ProductId = ?',
        whereArgs: [id],
        limit: 1,
      );

      final saleDetails = await db.query(
        'SaleDetails',
        where: 'ProductId = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (purchaseDetails.isNotEmpty || saleDetails.isNotEmpty) {
        _error = 'لا يمكن حذف المنتج لأنه مرتبط بفواتير شراء أو بيع';
        notifyListeners();
        return false;
      }

      await db.delete(
        'Products',
        where: 'Id = ?',
        whereArgs: [id],
      );
      await loadProducts();
      return true;
    } catch (e) {
      _error = 'خطأ في حذف المنتج: $e';
      print(_error);
      notifyListeners();
      return false;
    }
  }

  // تحديث كمية المخزون (زيادة أو نقصان)
  Future<bool> updateStock(int productId, double quantityChange) async {
    try {
      _error = null;
      final product = _products.firstWhere((p) => p.id == productId);
      final newQuantity = product.quantity + quantityChange;

      if (newQuantity < 0) {
        _error = 'الكمية المتاحة غير كافية';
        notifyListeners();
        return false;
      }

      final updatedProduct = product.copyWith(
        quantity: newQuantity,
        updatedAt: DateTime.now(),
      );
      return await updateProduct(updatedProduct);
    } catch (e) {
      _error = 'خطأ في تحديث المخزون: $e';
      print(_error);
      notifyListeners();
      return false;
    }
  }

  // البحث عن منتجات
  Future<List<Product>> searchProducts(String query) async {
    try {
      final db = await _dbHelper.database;
      final data = await db.query(
        'Products',
        where: 'Name LIKE ? OR Barcode LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'Name ASC',
      );
      return data.map((item) => Product.fromMap(item)).toList();
    } catch (e) {
      print('خطأ في البحث: $e');
      return [];
    }
  }

  // الحصول على منتج بالـ ID
  Product? getProductById(int id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  // الحصول على منتج بالباركود
  Product? getProductByBarcode(String barcode) {
    try {
      return _products.firstWhere((p) => p.barcode == barcode);
    } catch (e) {
      return null;
    }
  }

  // الحصول على منتج بالباركود من قاعدة البيانات مباشرة
  Future<Product?> getProductByBarcodeFromDB(String barcode) async {
    try {
      final db = await _dbHelper.database;
      final data = await db.query(
        'Products',
        where: 'Barcode = ?',
        whereArgs: [barcode],
        limit: 1,
      );

      if (data.isNotEmpty) {
        return Product.fromMap(data.first);
      }
      return null;
    } catch (e) {
      print('خطأ في البحث بالباركود: $e');
      return null;
    }
  }

  // الحصول على إحصائيات المنتجات
  Future<Map<String, dynamic>> getProductStats() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.rawQuery('''
        SELECT 
          COUNT(*) as totalCount,
          SUM(Quantity) as totalQuantity,
          SUM(Quantity * CostPrice) as totalCostValue,
          SUM(Quantity * SalePrice) as totalSaleValue,
          COUNT(CASE WHEN Quantity <= MinQuantity THEN 1 END) as lowStockCount,
          COUNT(CASE WHEN Quantity <= 0 THEN 1 END) as outOfStockCount
        FROM Products
      ''');

      if (result.isNotEmpty) {
        final row = result.first;
        return {
          'totalCount': row['totalCount'] as int,
          'totalQuantity': (row['totalQuantity'] as num?)?.toDouble() ?? 0,
          'totalCostValue': (row['totalCostValue'] as num?)?.toDouble() ?? 0,
          'totalSaleValue': (row['totalSaleValue'] as num?)?.toDouble() ?? 0,
          'lowStockCount': row['lowStockCount'] as int,
          'outOfStockCount': row['outOfStockCount'] as int,
        };
      }
    } catch (e) {
      print('خطأ في جلب إحصائيات المنتجات: $e');
    }

    return {
      'totalCount': 0,
      'totalQuantity': 0.0,
      'totalCostValue': 0.0,
      'totalSaleValue': 0.0,
      'lowStockCount': 0,
      'outOfStockCount': 0,
    };
  }

  // الحصول على أفضل المنتجات مبيعاً
  Future<List<Map<String, dynamic>>> getTopSellingProducts(
      {int limit = 10}) async {
    try {
      final db = await _dbHelper.database;
      final data = await db.rawQuery('''
        SELECT 
          p.Id,
          p.Name,
          p.Barcode,
          p.Quantity,
          SUM(sd.Quantity) as soldQuantity,
          SUM(sd.Quantity * sd.Price) as totalRevenue
        FROM Products p
        INNER JOIN SaleDetails sd ON p.Id = sd.ProductId
        GROUP BY p.Id
        ORDER BY soldQuantity DESC
        LIMIT ?
      ''', [limit]);
      return data;
    } catch (e) {
      print('خطأ في جلب أفضل المنتجات: $e');
      return [];
    }
  }

  // الحصول على المنتجات التي لم تُباع
  Future<List<Product>> getNeverSoldProducts() async {
    try {
      final db = await _dbHelper.database;
      final data = await db.rawQuery('''
        SELECT p.*
        FROM Products p
        LEFT JOIN SaleDetails sd ON p.Id = sd.ProductId
        WHERE sd.Id IS NULL
        ORDER BY p.CreatedAt DESC
      ''');
      return data.map((item) => Product.fromMap(item)).toList();
    } catch (e) {
      print('خطأ في جلب المنتجات غير المباعة: $e');
      return [];
    }
  }

  // تصفية المنتجات حسب نطاق السعر
  List<Product> getProductsByPriceRange(double minPrice, double maxPrice) {
    return _products.where((p) {
      return p.salePrice >= minPrice && p.salePrice <= maxPrice;
    }).toList();
  }

  // حساب إجمالي قيمة المخزون (بسعر التكلفة)
  double get totalInventoryCost {
    return _products.fold(0, (sum, p) => sum + (p.quantity * p.costPrice));
  }

  // حساب إجمالي قيمة المخزون (بسعر البيع)
  double get totalInventoryValue {
    return _products.fold(0, (sum, p) => sum + (p.quantity * p.salePrice));
  }

  // حساب الربح المتوقع من المخزون الحالي
  double get expectedProfit {
    return totalInventoryValue - totalInventoryCost;
  }

  // التحقق من توفر كمية معينة من المنتج
  bool isQuantityAvailable(int productId, double requiredQuantity) {
    try {
      final product = _products.firstWhere((p) => p.id == productId);
      return product.quantity >= requiredQuantity;
    } catch (e) {
      return false;
    }
  }

  // الحصول على عدد المنتجات
  int get productCount => _products.length;

  // التحقق من وجود باركود
  Future<bool> isBarcodeExists(String barcode, {int? excludeProductId}) async {
    try {
      final db = await _dbHelper.database;
      List<Map<String, dynamic>> result;

      if (excludeProductId != null) {
        result = await db.query(
          'Products',
          where: 'Barcode = ? AND Id != ?',
          whereArgs: [barcode, excludeProductId],
        );
      } else {
        result = await db.query(
          'Products',
          where: 'Barcode = ?',
          whereArgs: [barcode],
        );
      }

      return result.isNotEmpty;
    } catch (e) {
      print('خطأ في التحقق من الباركود: $e');
      return false;
    }
  }

  // مسح رسالة الخطأ
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
