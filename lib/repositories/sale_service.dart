import 'package:sqflite/sqflite.dart';
import '../models/sale.dart';
import '../database/database_helper.dart';

class SaleService {
  static final SaleService _instance = SaleService._internal();
  Database? _database;

  factory SaleService() => _instance;
  SaleService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await DatabaseHelper.instance.database;
    return _database!;
  }

  // Add a new sale (normal or return)
  Future<int> addSale(Sale sale) async {
    final db = await database;

    return await db.transaction((txn) async {
      // Calculate payment type automatically
      final total = sale.totalAmount ?? 0;
      final remaining = sale.remainingAmount ?? total;
      String paymentType;
      if (remaining <= 0.01) {
        paymentType = 'Cash';
      } else if (remaining < total - 0.01) {
        paymentType = 'Partial';
      } else {
        paymentType = 'Credit';
      }

      // Validate stock for normal sales
      if (!sale.isReturn && sale.items != null) {
        for (var item in sale.items!) {
          final productResult = await txn.query(
            'Products',
            columns: ['Quantity', 'Name'],
            where: 'Id = ?',
            whereArgs: [item.productId],
          );
          if (productResult.isNotEmpty) {
            final currentQty = (productResult.first['Quantity'] as num?)?.toDouble() ?? 0;
            if (currentQty < item.quantity) {
              final productName = productResult.first['Name'] ?? 'المنتج';
              throw Exception('الكمية المتاحة من $productName ($currentQty) أقل من الكمية المطلوبة (${item.quantity})');
            }
          }
        }
      }

      // 1. Insert sale
      final saleId = await txn.insert(
        'Sales',
        {
          'Type': sale.isReturn ? 'ReturnSale' : 'Sale',
          'ReferenceId': sale.referenceId,
          'Date': sale.date!.toIso8601String(),
          'CustomerName': sale.customerName,
          'CustomerPhone': sale.customerPhone,
          'TotalAmount': total,
          'RemainingAmount': remaining,
          'Discount': sale.discount ?? 0,
          'PaymentType': paymentType,
          'Notes': sale.notes,
          'ImagePath': sale.imagePath,
          'CreatedAt': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // 2. Insert initial payment if any
      final initialPaid = total - remaining;
      if (initialPaid > 0.01) {
        await txn.insert(
          'SalePayments',
          {
            'SaleId': saleId,
            'Amount': initialPaid,
            'PaymentMethod': 'Cash', // Default method for initial payment
            'Date': sale.date!.toIso8601String(),
            'Notes': 'دفعة عند إنشاء الفاتورة',
            'CreatedAt': DateTime.now().toIso8601String(),
          },
        );
      }

      // 3. Insert sale details and update product quantities
      if (sale.items != null) {
        for (var item in sale.items!) {
          await txn.insert(
            'SaleDetails',
            {
              'SaleId': saleId,
              'ProductId': item.productId,
              'Quantity': item.quantity,
              'Price': item.price,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // Update product quantity: decrease for normal sale, increase for return
          final modifier = sale.isReturn ? 1 : -1;
          await txn.rawUpdate('''
            UPDATE Products
            SET Quantity = Quantity + ?
            WHERE Id = ?
          ''', [modifier * item.quantity, item.productId]);
        }
      }

      return saleId;
    });
  }

  // Get sale by ID
  Future<Sale?> getSaleById(int id) async {
    final db = await database;

    // 1. Get sale
    final saleMaps = await db.query(
      'Sales',
      where: 'Id = ?',
      whereArgs: [id],
    );

    if (saleMaps.isEmpty) return null;
    final sale = Sale.fromMap(saleMaps.first);

    // 2. Get sale details
    final items = await getSaleDetails(id);

    // 3. Get payments
    final payments = await getPaymentsForSale(id);

    // Recalculate remaining amount based on payments
    final totalPaid = payments.fold(0.0, (sum, p) => sum + p.amount);

    return sale.copyWith(
      items: items,
      payments: payments,
      remainingAmount: (sale.totalAmount ?? 0) - totalPaid,
    );
  }

  // Get all sales with optional filters
  Future<List<Sale>> getSales({
    DateTime? startDate,
    DateTime? endDate,
    bool? isReturn,
    String? customerName,
    int limit = 100,
    int offset = 0,
  }) async {
    final db = await database;

    final where = <String>[];
    final whereArgs = <dynamic>[];

    if (startDate != null) {
      where.add('Date >= ?');
      whereArgs.add(startDate.toIso8601String());
    }
    if (endDate != null) {
      where.add('Date <= ?');
      whereArgs.add(endDate.toIso8601String());
    }
    if (isReturn != null) {
      where.add('Type = ?');
      whereArgs.add(isReturn ? 'ReturnSale' : 'Sale');
    }
    if (customerName != null && customerName.isNotEmpty) {
      where.add('CustomerName LIKE ?');
      whereArgs.add('%$customerName%');
    }

    final salesMaps = await db.query(
      'Sales',
      where: where.isNotEmpty ? where.join(' AND ') : null,
      whereArgs: whereArgs,
      orderBy: 'Date DESC',
      limit: limit,
      offset: offset,
    );

    return Future.wait(salesMaps.map((saleMap) async {
      final sale = Sale.fromMap(saleMap);

      // Get total paid amount
      final paymentMaps = await db.rawQuery('''
        SELECT COALESCE(SUM(Amount),0) as paidAmount
        FROM SalePayments
        WHERE SaleId = ?
      ''', [sale.id]);

      final paidAmount = paymentMaps.first['paidAmount'] as num? ?? 0;

      return sale.copyWith(
        remainingAmount: (sale.totalAmount ?? 0) - paidAmount,
      );
    }));
  }

  // Add payment to sale
  Future<int> addPayment(SalePayment payment) async {
    final db = await database;

    return await db.transaction((txn) async {
      // 1. Insert payment
      final paymentId = await txn.insert(
        'SalePayments',
        {
          'SaleId': payment.saleId,
          'Amount': payment.amount,
          'PaymentMethod': payment.paymentMethod,
          'Date': payment.date.toIso8601String(),
          'Notes': payment.notes,
          'CreatedAt': DateTime.now().toIso8601String(),
        },
      );

      // 2. Update sale's remaining amount
      await txn.rawUpdate('''
        UPDATE Sales
        SET RemainingAmount = RemainingAmount - ?
        WHERE Id = ?
      ''', [payment.amount, payment.saleId]);

      // 3. Get updated sale info to calculate payment type
      final saleResult = await txn.query(
        'Sales',
        columns: ['TotalAmount', 'RemainingAmount'],
        where: 'Id = ?',
        whereArgs: [payment.saleId],
      );

      if (saleResult.isNotEmpty) {
        final total = (saleResult.first['TotalAmount'] as num?)?.toDouble() ?? 0;
        final remaining = (saleResult.first['RemainingAmount'] as num?)?.toDouble() ?? 0;

        String paymentType;
        if (remaining <= 0.01) {
          paymentType = 'Cash';  // Fully paid
        } else if (remaining < total - 0.01) {
          paymentType = 'Partial';  // Partially paid
        } else {
          paymentType = 'Credit';  // Not paid
        }

        await txn.update(
          'Sales',
          {'PaymentType': paymentType},
          where: 'Id = ?',
          whereArgs: [payment.saleId],
        );
      }

      return paymentId;
    });
  }

  // Get payments for a sale
  Future<List<SalePayment>> getPaymentsForSale(int saleId) async {
    final db = await database;

    final paymentMaps = await db.query(
      'SalePayments',
      where: 'SaleId = ?',
      whereArgs: [saleId],
      orderBy: 'Date DESC',
    );

    return paymentMaps.map((e) => SalePayment.fromMap(e)).toList();
  }

  // Delete sale (admin only)
  Future<int> deleteSale(int id) async {
    final db = await database;

    return await db.transaction((txn) async {
      // 1. Get sale details to update product quantities
      final details = await txn.query(
        'SaleDetails',
        where: 'SaleId = ?',
        whereArgs: [id],
      );

      // Get sale type to know how to reverse
      final saleResult = await txn.query(
        'Sales',
        columns: ['Type'],
        where: 'Id = ?',
        whereArgs: [id],
      );
      final isReturn = saleResult.isNotEmpty && saleResult.first['Type'] == 'ReturnSale';

      // 2. Update product quantities (reverse the operation)
      for (var item in details) {
        // For normal sale: add back quantity
        // For return: subtract quantity
        final modifier = isReturn ? -1 : 1;
        await txn.rawUpdate('''
          UPDATE Products
          SET Quantity = Quantity + ?
          WHERE Id = ?
        ''', [modifier * (item['Quantity'] as num), item['ProductId']]);
      }

      // 3. Delete sale details
      await txn.delete('SaleDetails', where: 'SaleId = ?', whereArgs: [id]);

      // 4. Delete payments
      await txn.delete('SalePayments', where: 'SaleId = ?', whereArgs: [id]);

      // 5. Delete sale
      return await txn.delete('Sales', where: 'Id = ?', whereArgs: [id]);
    });
  }

  // Get sale details
  Future<List<SaleDetail>> getSaleDetails(int saleId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT sd.*, p.Name as ProductName, p.Barcode as ProductBarcode
      FROM SaleDetails sd
      LEFT JOIN Products p ON sd.ProductId = p.Id
      WHERE sd.SaleId = ?
    ''', [saleId]);
    return maps.map((e) => SaleDetail.fromMap(e)).toList();
  }

  // Get all returns for a specific sale
  Future<List<Sale>> getReturnsForSale(int originalSaleId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'Sales',
      where: "Type = 'ReturnSale' AND ReferenceId = ?",
      whereArgs: [originalSaleId],
      orderBy: 'Date DESC',
    );
    return List.generate(maps.length, (i) => Sale.fromMap(maps[i]));
  }

  // Get returnable quantities for a sale (original - already returned)
  Future<Map<int, double>> getReturnableQuantities(int saleId) async {
    try {
      final db = await database;
      
      // Get original sale details
      final originalDetails = await getSaleDetails(saleId);
      
      // Get all returns for this sale
      final returns = await getReturnsForSale(saleId);
      
      // Calculate returned quantities per product
      Map<int, double> returnedQuantities = {};
      for (var returnSale in returns) {
        final returnDetails = await getSaleDetails(returnSale.id!);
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

  // Check if a sale can have more returns (not fully returned)
  Future<bool> canCreateReturnForSale(int saleId) async {
    final returnableQuantities = await getReturnableQuantities(saleId);
    return returnableQuantities.isNotEmpty;
  }

  // Update sale image
  Future<void> updateSaleImage(int saleId, String? imagePath) async {
    final db = await database;
    await db.update(
      'Sales',
      {'ImagePath': imagePath},
      where: 'Id = ?',
      whereArgs: [saleId],
    );
  }

  // Update payment type after payment added
  Future<void> updatePaymentType(int saleId) async {
    final db = await database;
    
    // Get sale info
    final saleResult = await db.query(
      'Sales',
      columns: ['TotalAmount', 'RemainingAmount'],
      where: 'Id = ?',
      whereArgs: [saleId],
    );
    
    if (saleResult.isNotEmpty) {
      final total = (saleResult.first['TotalAmount'] as num?)?.toDouble() ?? 0;
      final remaining = (saleResult.first['RemainingAmount'] as num?)?.toDouble() ?? 0;
      
      String paymentType;
      if (remaining <= 0.01) {
        paymentType = 'Cash';
      } else if (remaining < total - 0.01) {
        paymentType = 'Partial';
      } else {
        paymentType = 'Credit';
      }
      
      await db.update(
        'Sales',
        {'PaymentType': paymentType},
        where: 'Id = ?',
        whereArgs: [saleId],
      );
    }
  }
}
