// lib/services/purchase_service.dart

import 'dart:async';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/purchase.dart';
import '../models/purchase_stats.dart';

class PurchaseService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // ==================== CORE METHODS ====================

  /// Get all purchases (excluding returns)
  Future<List<Purchase>> getPurchases() async {
    final Database db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Purchases',
      where: "Type = 'Purchase'",
      orderBy: 'Date DESC',
    );
    return List.generate(maps.length, (i) => Purchase.fromMap(maps[i]));
  }

  /// Get all purchase returns
  Future<List<Purchase>> getPurchaseReturns() async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Purchases',
      where: "Type = 'ReturnPurchase'",
      orderBy: 'Date DESC',
    );
    return List.generate(maps.length, (i) => Purchase.fromMap(maps[i]));
  }

  /// Get purchase by ID
  Future<Purchase> getPurchaseById(int id) async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Purchases',
      where: 'Id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) {
      throw Exception('Purchase with ID $id not found');
    }

    final purchase = Purchase.fromMap(maps.first);
    final items = await getPurchaseDetails(id);
    final payments = await getPurchasePayments(id);

    return purchase.copyWith(
      items: items,
      remainingAmount: (purchase.totalAmount ?? 0) -
          payments.fold(0.0, (sum, p) => sum + p.amount),
    );
  }

  /// Add a new purchase
  Future<Purchase> addPurchase(Purchase purchase) async {
    final db = await _db.database;
    final id = await db.insert('Purchases', purchase.toMap());
    return getPurchaseById(id);
  }

  /// Add a new purchase return
  Future<Purchase> addPurchaseReturn(Purchase purchaseReturn) async {
    if (purchaseReturn.type != PurchaseType.ReturnPurchase) {
      throw Exception('Purchase type must be ReturnPurchase');
    }

    final db = await _db.database;
    final id = await db.insert('Purchases', purchaseReturn.toMap());
    return getPurchaseById(id);
  }

  /// Get all returns for a specific purchase
  Future<List<Purchase>> getReturnsForPurchase(int originalPurchaseId) async {
    final db = await _db.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Purchases',
      where: "Type = 'ReturnPurchase' AND Notes LIKE ?",
      whereArgs: ['%فاتورة #$originalPurchaseId%'],
      orderBy: 'Date DESC',
    );
    return List.generate(maps.length, (i) => Purchase.fromMap(maps[i]));
  }

  /// Get returnable quantities for a purchase (original - already returned)
  Future<Map<int, double>> getReturnableQuantities(int purchaseId) async {
    try {
      final db = await _db.database;
      
      // Get original purchase details
      final originalDetails = await getPurchaseDetails(purchaseId);
      
      // Get all returns for this purchase
      final returns = await getReturnsForPurchase(purchaseId);
      
      // Calculate returned quantities per product
      Map<int, double> returnedQuantities = {};
      for (var returnPurchase in returns) {
        final returnDetails = await getPurchaseDetails(returnPurchase.id!);
        for (var detail in returnDetails) {
          returnedQuantities[detail.productId] = 
              (returnedQuantities[detail.productId] ?? 0) + detail.quantity;
        }
      }
      
      // Calculate returnable quantities
      Map<int, double> returnableQuantities = {};
      for (var detail in originalDetails) {
        final returned = returnedQuantities[detail.productId] ?? 0;
        final returnable = detail.quantity - returned;
        if (returnable > 0) {
          returnableQuantities[detail.productId] = returnable;
        }
      }
      
      return returnableQuantities;
    } catch (e) {
      print('Error getting returnable quantities: $e');
      return {};
    }
  }

  /// Check if a purchase can have more returns (not fully returned)
  Future<bool> canCreateReturnForPurchase(int purchaseId) async {
    final returnableQuantities = await getReturnableQuantities(purchaseId);
    return returnableQuantities.isNotEmpty;
  }


  // ==================== STATISTICS ====================

  /// Get purchase statistics
  Future<PurchaseStats> getPurchaseStats() async {
    try {
      final db = await _db.database;

      // Get total purchases amount and count
      final purchasesResult = await db.rawQuery('''
        SELECT 
          COUNT(*) as count,
          COALESCE(SUM(TotalAmount), 0) as total,
          COALESCE(SUM(RemainingAmount), 0) as remaining,
          SUM(CASE WHEN RemainingAmount > 0 THEN 1 ELSE 0 END) as creditCount
        FROM Purchases 
        WHERE Type = 'Purchase'
      ''');

      final data = purchasesResult.first;
      final totalAmount = _toDouble(data['total']);
      final count = data['count'] as int;

      return PurchaseStats(
        totalCount: count,
        totalAmount: totalAmount,
        remainingAmount: _toDouble(data['remaining']),
        creditCount: data['creditCount'] as int,
        averagePurchase: count > 0 ? totalAmount / count : 0,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      // Return empty stats in case of error
      return PurchaseStats(
        totalCount: 0,
        totalAmount: 0,
        remainingAmount: 0,
        creditCount: 0,
        averagePurchase: 0,
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Get return statistics
  Future<PurchaseStats> getReturnStats() async {
    try {
      final db = await _db.database;

      // Get total returns amount and count
      final returnsResult = await db.rawQuery('''
        SELECT 
          COUNT(*) as count,
          COALESCE(SUM(TotalAmount), 0) as total,
          COALESCE(SUM(RemainingAmount), 0) as remaining,
          SUM(CASE WHEN RemainingAmount > 0 THEN 1 ELSE 0 END) as creditCount
        FROM Purchases 
        WHERE Type = 'ReturnPurchase'
      ''');

      final data = returnsResult.first;
      final totalAmount = _toDouble(data['total']);
      final count = data['count'] as int;

      return PurchaseStats(
        totalCount: count,
        totalAmount: totalAmount,
        remainingAmount: _toDouble(data['remaining']),
        creditCount: data['creditCount'] as int,
        averagePurchase: count > 0 ? totalAmount / count : 0,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      // Return empty stats in case of error
      return PurchaseStats(
        totalCount: 0,
        totalAmount: 0,
        remainingAmount: 0,
        creditCount: 0,
        averagePurchase: 0,
        lastUpdated: DateTime.now(),
      );
    }
  }

  // ==================== CREATE OPERATIONS ====================

  /// Create a new purchase or return purchase with details and initial payment
  Future<int> createPurchase(
    Purchase purchase,
    List<PurchaseDetail> details, {
    double? initialPayment,
    String? paymentMethod,
  }) async {
    if (details.isEmpty) {
      throw Exception('لا يمكن إنشاء فاتورة بدون منتجات');
    }

    // Validate BEFORE starting transaction
    // Supplier name is optional - no validation needed

    if ((purchase.totalAmount ?? 0) <= 0) {
      throw Exception('إجمالي الفاتورة يجب أن يكون أكبر من صفر');
    }

    for (var detail in details) {
      if (detail.quantity <= 0) {
        throw Exception(
            'الكمية يجب أن تكون أكبر من صفر للمنتج ${detail.productName ?? detail.productId}');
      }
    }

    // Validate initial payment if provided
    if (initialPayment != null) {
      if (initialPayment < 0) {
        throw Exception('المبلغ المدفوع لا يمكن أن يكون سالباً');
      }
      final purchaseTotal = purchase.totalAmount;
      if (initialPayment > purchaseTotal + 0.01) { // Allowing small floating point difference
        throw Exception('المبلغ المدفوع (${initialPayment.toStringAsFixed(2)}) أكبر من إجمالي الفاتورة (${purchaseTotal.toStringAsFixed(2)})');
      }
    }

    final db = await _db.database;

    try {
      final purchaseId = await db.transaction<int>((txn) async {
        print('=== Starting Transaction ===');
        print('Creating purchase of type: ${purchase.type}');
        print('Total Amount: ${purchase.totalAmount}');
        print('Initial Payment: ${initialPayment ?? 0}');

        // Step 1: Insert purchase
        final purchaseData = purchase.toMap();
        purchaseData.remove('Id');

        final newPurchaseId = await txn.insert(
          'Purchases',
          purchaseData,
          conflictAlgorithm: ConflictAlgorithm.abort,
        );

        print('Purchase created with ID: $newPurchaseId');

        // Step 2: Insert purchase details and update inventory
        for (var detail in details) {
          // Insert detail record
          final detailData = detail.toMap();
          detailData['PurchaseId'] = newPurchaseId;
          detailData.remove('Id');

          await txn.insert(
            'PurchaseDetails',
            detailData,
            conflictAlgorithm: ConflictAlgorithm.abort,
          );

          print(
              'Processing product ${detail.productId}: Quantity ${detail.quantity}');

          if (purchase.type == PurchaseType.Purchase) {
            // Normal purchase: INCREASE inventory quantity and update cost price using Average Cost
            print('=== UPDATING PRODUCT ${detail.productId} ===');
            
            final productResult = await txn.query(
              'Products',
              where: 'Id = ?',
              whereArgs: [detail.productId],
              columns: ['Quantity', 'CostPrice', 'Name'],
            );

            if (productResult.isEmpty) {
              throw Exception('المنتج ${detail.productName ?? detail.productId} غير موجود في قاعدة البيانات');
            }

            final currentQty = _toDouble(productResult.first['Quantity']);
            final currentCost = _toDouble(productResult.first['CostPrice']);
            final newQty = detail.quantity;
            final newPrice = detail.price;

            double averageCost;
            if (currentQty + newQty > 0) {
              averageCost = ((currentQty * currentCost) + (newQty * newPrice)) / (currentQty + newQty);
            } else {
              averageCost = newPrice;
            }

            print('Average Cost Calc: (($currentQty * $currentCost) + ($newQty * $newPrice)) / ($currentQty + $newQty) = $averageCost');

            await txn.rawUpdate('''
              UPDATE Products 
              SET Quantity = Quantity + ?,
                  CostPrice = ?,
                  UpdatedAt = CURRENT_TIMESTAMP
              WHERE Id = ?
            ''', [detail.quantity, averageCost, detail.productId]);
          } else if (purchase.type == PurchaseType.ReturnPurchase) {
            // Return purchase: DECREASE inventory quantity
            print('DECREASING inventory by ${detail.quantity}');

            final productResult = await txn.query(
              'Products',
              where: 'Id = ?',
              whereArgs: [detail.productId],
              columns: ['Quantity', 'Name'],
            );

            if (productResult.isEmpty) {
              throw Exception('المنتج ${detail.productName ?? detail.productId} غير موجود');
            }

            final currentQuantity = _toDouble(productResult.first['Quantity']);
            final productName = productResult.first['Name'] as String?;

            if (currentQuantity < detail.quantity) {
              throw Exception(
                  'الكمية المتاحة للمنتج ${productName ?? detail.productName ?? detail.productId} '
                  'هي ${currentQuantity.toStringAsFixed(2)} فقط، '
                  'لا يمكن إرجاع ${detail.quantity.toStringAsFixed(2)}');
            }

            await txn.rawUpdate('''
              UPDATE Products 
              SET Quantity = Quantity - ?,
                  UpdatedAt = CURRENT_TIMESTAMP
              WHERE Id = ?
            ''', [detail.quantity, detail.productId]);
          }
        }

        // Step 3: Add initial payment if provided and greater than zero
        if (initialPayment != null && initialPayment > 0) {
          print('Adding initial payment: $initialPayment');

          await txn.insert(
            'PurchasePayments',
            {
              'PurchaseId': newPurchaseId,
              'Date': purchase.date.toIso8601String(),
              'Amount': initialPayment,
              'PaymentMethod': paymentMethod ?? 'Cash',
              'Notes': 'دفعة عند الإنشاء',
              'CreatedAt': DateTime.now().toIso8601String(),
            },
            conflictAlgorithm: ConflictAlgorithm.abort,
          );

          final purchaseTotal = purchase.totalAmount;
          final newRemaining = purchaseTotal - initialPayment;
          String newPaymentType;

          if (newRemaining <= 0.01) {
            newPaymentType = 'Cash';
          } else if (newRemaining < purchaseTotal - 0.01) {
            newPaymentType = 'Partial';
          } else {
            newPaymentType = 'Credit';
          }

          await txn.update(
            'Purchases',
            {
              'RemainingAmount': newRemaining > 0 ? newRemaining : 0,
              'PaymentType': newPaymentType,
            },
            where: 'Id = ?',
            whereArgs: [newPurchaseId],
          );
        }

        print('=== Transaction Completed Successfully ===');
        return newPurchaseId;
      });

      return purchaseId;
    } catch (e) {
      print('=== Transaction Failed - Rolled Back Automatically ===');
      print('Error: $e');
      rethrow;
    }
  }

  /// Add a payment to an existing purchase
  Future<void> addPayment(
    int purchaseId,
    double amount,
    String paymentMethod,
    DateTime date, [
    String? notes,
  ]) async {
    if (amount <= 0) {
      throw Exception('يجب أن يكون المبلغ أكبر من صفر');
    }

    final db = await _db.database;

    try {
      await db.transaction((txn) async {
        print('=== Adding Payment ===');
        print('Purchase ID: $purchaseId');
        print('Amount: $amount');

        // Step 1: Check if purchase exists and has remaining amount
        final purchaseResult = await txn.query(
          'Purchases',
          where: 'Id = ?',
          whereArgs: [purchaseId],
        );

        if (purchaseResult.isEmpty) {
          throw Exception('الفاتورة غير موجودة');
        }

        final purchaseData = purchaseResult.first;
        final remainingAmount = _toDouble(purchaseData['RemainingAmount']);
        final totalAmount = _toDouble(purchaseData['TotalAmount']);
        final paymentType = purchaseData['PaymentType'] as String?;

        print('Total Amount: $totalAmount');
        print('Remaining Amount: $remainingAmount');
        print('Current Payment Type: $paymentType');

        if (amount > remainingAmount + 0.01) { // Allowing small floating point difference
          throw Exception(
              'المبلغ ($amount) أكبر من المتبقي (${remainingAmount.toStringAsFixed(2)})');
        }

        // Step 2: Insert payment record
        await txn.insert(
          'PurchasePayments',
          {
            'PurchaseId': purchaseId,
            'Date': date.toIso8601String(),
            'Amount': amount,
            'PaymentMethod': paymentMethod,
            'Notes': notes,
            'CreatedAt': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.abort,
        );

        // Step 3: Calculate new remaining amount
        final newRemaining = remainingAmount - amount;
        print('New Remaining: $newRemaining');

        // Step 4: Determine new payment type
        String newPaymentType;
        if (newRemaining <= 0.01) {
          newPaymentType = 'Cash'; // Fully paid
        } else if (newRemaining < totalAmount - 0.01) {
          newPaymentType = 'Partial'; // Partially paid
        } else {
          newPaymentType = 'Credit'; // Not paid yet
        }

        print('New Payment Type: $newPaymentType');

        // Step 5: Update purchase
        final rowsUpdated = await txn.update(
          'Purchases',
          {
            'RemainingAmount': newRemaining > 0 ? newRemaining : 0,
            'PaymentType': newPaymentType,
          },
          where: 'Id = ?',
          whereArgs: [purchaseId],
        );

        if (rowsUpdated == 0) {
          throw Exception('فشل تحديث الفاتورة');
        }

        print('=== Payment Added Successfully ===');
      });
    } catch (e) {
      print('=== Payment Failed - Rolled Back ===');
      print('Error: $e');
      rethrow;
    }
  }

  // ==================== READ OPERATIONS ====================

  Future<List<Purchase>> getAllPurchases() async {
    try {
      final result = await _db.query(
        'Purchases',
        orderBy: 'Date DESC, Id DESC',
      );

      return result.map((map) => Purchase.fromMap(map)).toList();
    } catch (e) {
      throw Exception('فشل في تحميل المشتريات: ${e.toString()}');
    }
  }

  Future<List<PurchaseDetail>> getPurchaseDetails(int purchaseId) async {
    try {
      final db = await _db.database;

      final result = await db.rawQuery('''
        SELECT 
          pd.Id,
          pd.PurchaseId,
          pd.ProductId,
          pd.Quantity,
          pd.Price,
          COALESCE(p.Name, 'منتج محذوف') as ProductName,
          COALESCE(p.Barcode, '') as ProductBarcode
        FROM PurchaseDetails pd
        LEFT JOIN Products p ON pd.ProductId = p.Id
        WHERE pd.PurchaseId = ?
        ORDER BY pd.Id ASC
      ''', [purchaseId]);

      return result.map((map) => PurchaseDetail.fromMap(map)).toList();
    } catch (e) {
      throw Exception('فشل في تحميل تفاصيل الفاتورة: ${e.toString()}');
    }
  }

  /// Get purchase details within a transaction
  Future<List<PurchaseDetail>> _getPurchaseDetailsInTransaction(
      Transaction txn, int purchaseId) async {
    final result = await txn.rawQuery('''
      SELECT 
        pd.Id,
        pd.PurchaseId,
        pd.ProductId,
        pd.Quantity,
        pd.Price,
        COALESCE(p.Name, 'منتج محذوف') as ProductName,
        COALESCE(p.Barcode, '') as ProductBarcode
      FROM PurchaseDetails pd
      LEFT JOIN Products p ON pd.ProductId = p.Id
      WHERE pd.PurchaseId = ?
      ORDER BY pd.Id ASC
    ''', [purchaseId]);

    return result.map((map) => PurchaseDetail.fromMap(map)).toList();
  }

  Future<List<PurchasePayment>> getPurchasePayments(int purchaseId) async {
    try {
      final result = await _db.query(
        'PurchasePayments',
        where: 'PurchaseId = ?',
        whereArgs: [purchaseId],
        orderBy: 'Date DESC, Id DESC',
      );

      return result.map((map) => PurchasePayment.fromMap(map)).toList();
    } catch (e) {
      throw Exception('فشل في تحميل الدفعات: ${e.toString()}');
    }
  }

  Future<List<Purchase>> getPurchasesBySupplier(String supplierName) async {
    try {
      final result = await _db.query(
        'Purchases',
        where: 'SupplierName = ? AND Type = ?',
        whereArgs: [supplierName, 'Purchase'],
        orderBy: 'Date DESC',
      );

      return result.map((map) => Purchase.fromMap(map)).toList();
    } catch (e) {
      throw Exception('فشل في تحميل فواتير المورد: ${e.toString()}');
    }
  }

  Future<List<Purchase>> getCreditPurchases() async {
    try {
      final result = await _db.query(
        'Purchases',
        where: 'RemainingAmount > 0 AND Type = ?',
        whereArgs: ['Purchase'],
        orderBy: 'RemainingAmount DESC, Date DESC',
      );

      return result.map((map) => Purchase.fromMap(map)).toList();
    } catch (e) {
      throw Exception('فشل في تحميل الفواتير الآجلة: ${e.toString()}');
    }
  }

  Future<List<Purchase>> getPurchasesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final start = DateTime(startDate.year, startDate.month, startDate.day);
      final end =
          DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

      final result = await _db.query(
        'Purchases',
        where: 'Date >= ? AND Date <= ?',
        whereArgs: [start.toIso8601String(), end.toIso8601String()],
        orderBy: 'Date DESC',
      );

      return result.map((map) => Purchase.fromMap(map)).toList();
    } catch (e) {
      throw Exception('فشل في تحميل الفواتير: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> getPurchaseStatistics() async {
    try {
      final purchases = await _db.query('Purchases');

      double totalPurchases = 0;
      double totalReturns = 0;
      double totalRemaining = 0;
      int purchaseCount = 0;
      int returnCount = 0;

      for (var purchase in purchases) {
        final type = purchase['Type'] as String?;
        final amount = _toDouble(purchase['TotalAmount']);
        final remaining = _toDouble(purchase['RemainingAmount']);

        if (type == 'Purchase') {
          totalPurchases += amount;
          totalRemaining += remaining;
          purchaseCount++;
        } else if (type == 'ReturnPurchase') {
          totalReturns += amount;
          returnCount++;
        }
      }

      return {
        'totalPurchases': totalPurchases,
        'totalReturns': totalReturns,
        'netPurchases': totalPurchases - totalReturns,
        'totalRemaining': totalRemaining,
        'totalPaid': totalPurchases - totalRemaining,
        'purchaseCount': purchaseCount,
        'returnCount': returnCount,
        'averagePurchase':
            purchaseCount > 0 ? totalPurchases / purchaseCount : 0,
      };
    } catch (e) {
      throw Exception('فشل في تحميل الإحصائيات: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getSupplierStatistics() async {
    try {
      final db = await _db.database;

      final result = await db.rawQuery('''
        SELECT 
          SupplierName,
          COUNT(*) as PurchaseCount,
          SUM(TotalAmount) as TotalAmount,
          SUM(RemainingAmount) as TotalRemaining,
          SUM(TotalAmount - RemainingAmount) as TotalPaid
        FROM Purchases
        WHERE Type = 'Purchase' AND SupplierName IS NOT NULL AND SupplierName != ''
        GROUP BY SupplierName
        ORDER BY TotalAmount DESC
      ''');

      return result;
    } catch (e) {
      throw Exception('فشل في تحميل إحصائيات الموردين: ${e.toString()}');
    }
  }

  Future<List<Purchase>> searchPurchases(String query) async {
    try {
      if (query.trim().isEmpty) {
        return await getAllPurchases();
      }

      final result = await _db.query(
        'Purchases',
        where: 'SupplierName LIKE ? OR Notes LIKE ? OR CAST(Id AS TEXT) LIKE ?',
        whereArgs: ['%$query%', '%$query%', '%$query%'],
        orderBy: 'Date DESC',
      );

      return result.map((map) => Purchase.fromMap(map)).toList();
    } catch (e) {
      throw Exception('فشل في البحث: ${e.toString()}');
    }
  }

  Future<double> getTotalDebt() async {
    try {
      final db = await _db.database;

      final result = await db.rawQuery('''
        SELECT COALESCE(SUM(RemainingAmount), 0) as TotalDebt
        FROM Purchases
        WHERE Type = 'Purchase' AND RemainingAmount > 0
      ''');

      if (result.isEmpty) return 0.0;
      return _toDouble(result.first['TotalDebt']);
    } catch (e) {
      throw Exception('فشل في حساب إجمالي الديون: ${e.toString()}');
    }
  }

  Future<List<String>> getAllSuppliers() async {
    try {
      final db = await _db.database;

      final result = await db.rawQuery('''
        SELECT DISTINCT SupplierName
        FROM Purchases
        WHERE SupplierName IS NOT NULL AND SupplierName != ''
        ORDER BY SupplierName ASC
      ''');

      return result.map((row) => row['SupplierName'] as String).toList();
    } catch (e) {
      throw Exception('فشل في تحميل قائمة الموردين: ${e.toString()}');
    }
  }

  // ==================== UPDATE OPERATIONS ====================

  Future<void> updatePurchase(Purchase purchase) async {
    if (purchase.id == null) {
      throw Exception('معرف الفاتورة مطلوب للتحديث');
    }

    try {
      final data = purchase.toMap();
      data.remove('Id');

      final rowsAffected = await _db.update(
        'Purchases',
        data,
        where: 'Id = ?',
        whereArgs: [purchase.id],
      );

      if (rowsAffected == 0) {
        throw Exception('الفاتورة غير موجودة');
      }
    } catch (e) {
      throw Exception('فشل في تحديث الفاتورة: ${e.toString()}');
    }
  }

  Future<void> updatePurchaseNote(int purchaseId, String note) async {
    try {
      final rowsAffected = await _db.update(
        'Purchases',
        {'Notes': note},
        where: 'Id = ?',
        whereArgs: [purchaseId],
      );

      if (rowsAffected == 0) {
        throw Exception('الفاتورة غير موجودة');
      }
    } catch (e) {
      throw Exception('فشل في تحديث الملاحظة: ${e.toString()}');
    }
  }

  Future<void> updatePurchaseImage(int purchaseId, String? imagePath) async {
    try {
      final rowsAffected = await _db.update(
        'Purchases',
        {'ImagePath': imagePath},
        where: 'Id = ?',
        whereArgs: [purchaseId],
      );

      if (rowsAffected == 0) {
        throw Exception('الفاتورة غير موجودة');
      }
    } catch (e) {
      throw Exception('فشل في تحديث صورة الفاتورة: ${e.toString()}');
    }
  }

  // ==================== DELETE OPERATIONS ====================

  Future<void> deletePurchase(int purchaseId) async {
    final db = await _db.database;

    try {
      await db.transaction((txn) async {
        print('=== Deleting Purchase ===');

        // Step 1: Get purchase type first
        final purchaseResult = await txn.query(
          'Purchases',
          where: 'Id = ?',
          whereArgs: [purchaseId],
          columns: ['Type'],
        );

        if (purchaseResult.isEmpty) {
          throw Exception('الفاتورة غير موجودة');
        }

        final typeStr = purchaseResult.first['Type'] as String?;
        final purchaseType = typeStr == 'ReturnPurchase'
            ? PurchaseType.ReturnPurchase
            : PurchaseType.Purchase;

        print('Deleting purchase $purchaseId of type $purchaseType');

        // Step 2: Get purchase details
        final details = await _getPurchaseDetailsInTransaction(txn, purchaseId);

        // Step 3: Restore product quantities
        for (var detail in details) {
          if (purchaseType == PurchaseType.Purchase) {
            // Was a purchase: DECREASE quantity to restore
            print('Restoring: DECREASING quantity by ${detail.quantity}');
            final rowsUpdated = await txn.rawUpdate('''
              UPDATE Products 
              SET Quantity = Quantity - ?,
                  UpdatedAt = CURRENT_TIMESTAMP
              WHERE Id = ?
            ''', [detail.quantity, detail.productId]);

            if (rowsUpdated == 0) {
              print('Warning: Product ${detail.productId} not found');
            }
          } else {
            // Was a return: INCREASE quantity to restore
            print('Restoring: INCREASING quantity by ${detail.quantity}');
            final rowsUpdated = await txn.rawUpdate('''
              UPDATE Products 
              SET Quantity = Quantity + ?,
                  UpdatedAt = CURRENT_TIMESTAMP
              WHERE Id = ?
            ''', [detail.quantity, detail.productId]);

            if (rowsUpdated == 0) {
              print('Warning: Product ${detail.productId} not found');
            }
          }
        }

        // Step 4: Delete purchase payments
        await txn.delete(
          'PurchasePayments',
          where: 'PurchaseId = ?',
          whereArgs: [purchaseId],
        );

        // Step 5: Delete purchase details
        await txn.delete(
          'PurchaseDetails',
          where: 'PurchaseId = ?',
          whereArgs: [purchaseId],
        );

        // Step 6: Delete purchase
        final rowsDeleted = await txn.delete(
          'Purchases',
          where: 'Id = ?',
          whereArgs: [purchaseId],
        );

        if (rowsDeleted == 0) {
          throw Exception('فشل في حذف الفاتورة');
        }

        print('=== Purchase Deleted Successfully ===');
      });
    } catch (e) {
      print('=== Delete Failed - Rolled Back ===');
      print('Error: $e');
      rethrow;
    }
  }

  Future<void> deletePayment(int paymentId) async {
    final db = await _db.database;

    try {
      await db.transaction((txn) async {
        final result = await txn.query(
          'PurchasePayments',
          where: 'Id = ?',
          whereArgs: [paymentId],
        );

        if (result.isEmpty) {
          throw Exception('الدفعة غير موجودة');
        }

        final payment = PurchasePayment.fromMap(result.first);

        await txn.delete(
          'PurchasePayments',
          where: 'Id = ?',
          whereArgs: [paymentId],
        );

        // Get current remaining and total
        final purchaseResult = await txn.query(
          'Purchases',
          where: 'Id = ?',
          whereArgs: [payment.purchaseId],
          columns: ['RemainingAmount', 'TotalAmount'],
        );

        if (purchaseResult.isNotEmpty) {
          final currentRemaining =
              _toDouble(purchaseResult.first['RemainingAmount']);
          final total = _toDouble(purchaseResult.first['TotalAmount']);
          final newRemaining = currentRemaining + payment.amount;

          String newPaymentType;
          if (newRemaining >= total) {
            newPaymentType = 'Credit';
          } else if (newRemaining > 0) {
            newPaymentType = 'Partial';
          } else {
            newPaymentType = 'Cash';
          }

          await txn.update(
            'Purchases',
            {
              'RemainingAmount': newRemaining,
              'PaymentType': newPaymentType,
            },
            where: 'Id = ?',
            whereArgs: [payment.purchaseId],
          );
        }
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> canDeletePurchase(int purchaseId) async {
    try {
      final payments = await getPurchasePayments(purchaseId);
      return payments.isEmpty;
    } catch (e) {
      return false;
    }
  }

  // ==================== HELPER METHODS ====================

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
