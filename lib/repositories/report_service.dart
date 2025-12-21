import 'package:pos_cashier/database/database_helper.dart';

class ReportService {
  final DatabaseHelper _dbHelper;

  ReportService(this._dbHelper);

  // Get daily business overview (sales, purchases, expenses, profit)
  Future<Map<String, dynamic>> getDailyOverview(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().split('T')[0];

    // Get sales total for the day
    final salesResult = await db.rawQuery('''
      SELECT COALESCE(SUM(TotalAmount - Discount), 0) as total
      FROM Sales
      WHERE date(Date) = date(?)
      AND Type = 'Sale'
    ''', [dateStr]);

    // Get purchases total for the day
    final purchasesResult = await db.rawQuery('''
      SELECT COALESCE(SUM(TotalAmount), 0) as total
      FROM Purchases
      WHERE date(Date) = date(?)
      AND Type = 'Purchase'
    ''', [dateStr]);

    // Get expenses total for the day
    final expensesResult = await db.rawQuery('''
      SELECT COALESCE(SUM(Amount), 0) as total
      FROM Expenses
      WHERE date(Date) = date(?)
    ''', [dateStr]);

    // Calculate Cost of Goods Sold (COGS) for the day's sales to get accurate profit
    // Note: This uses current cost price, which might differ from cost at time of sale
    final costResult = await db.rawQuery('''
      SELECT COALESCE(SUM(sd.Quantity * p.CostPrice), 0) as totalCost
      FROM SaleDetails sd
      JOIN Sales s ON sd.SaleId = s.Id
      JOIN Products p ON sd.ProductId = p.Id
      WHERE date(s.Date) = date(?)
      AND s.Type = 'Sale'
    ''', [dateStr]);

    final sales = (salesResult.first['total'] as num).toDouble();
    final purchases = (purchasesResult.first['total'] as num).toDouble();
    final expenses = (expensesResult.first['total'] as num).toDouble();
    final cogs = (costResult.first['totalCost'] as num).toDouble();
    
    // Gross Profit = Sales - COGS
    // Net Profit = Gross Profit - Expenses
    final grossProfit = sales - cogs;
    final netProfit = grossProfit - expenses;

    return {
      'sales': sales,
      'purchases': purchases,
      'expenses': expenses,
      'profit': netProfit,
      'date': date,
    };
  }

  // Get low stock products
  Future<List<Map<String, dynamic>>> getLowStockProducts() async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
      SELECT Id, Name, Barcode, Quantity, MinQuantity
      FROM Products
      WHERE Quantity <= MinQuantity
      ORDER BY Quantity ASC
    ''');
  }

  // Get top selling products
  Future<List<Map<String, dynamic>>> getTopSellingProducts({DateTime? startDate, DateTime? endDate}) async {
    final db = await _dbHelper.database;
    
    final whereClause = StringBuffer("WHERE s.Type = 'Sale'");
    final args = <String>[];

    if (startDate != null) {
      whereClause.write(" AND date(s.Date) >= date(?)");
      args.add(startDate.toIso8601String().split('T')[0]);
    }
    if (endDate != null) {
      whereClause.write(" AND date(s.Date) <= date(?)");
      args.add(endDate.toIso8601String().split('T')[0]);
    }

    final result = await db.rawQuery('''
      SELECT 
        p.Id,
        p.Name as productName,
        p.Barcode,
        SUM(sd.Quantity) as totalQuantity,
        SUM(sd.Quantity * sd.Price) as totalRevenue
      FROM SaleDetails sd
      JOIN Sales s ON sd.SaleId = s.Id
      JOIN Products p ON sd.ProductId = p.Id
      $whereClause
      GROUP BY p.Id
      ORDER BY totalQuantity DESC
      LIMIT 10
    ''', args);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // Get current stock levels
  Future<List<Map<String, dynamic>>> getStockLevels() async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        Id,
        Barcode,
        Name,
        Quantity,
        CostPrice,
        SalePrice,
        MinQuantity,
        (Quantity * CostPrice) as TotalValue
      FROM Products
      ORDER BY Name
    ''');
    
    return List<Map<String, dynamic>>.from(result);
  }

  // Get stock valuation summary
  Future<Map<String, dynamic>> getStockValuation() async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as totalItems,
        SUM(Quantity) as totalQuantity,
        SUM(Quantity * CostPrice) as totalValue
      FROM Products
    ''');
    
    return {
      'totalItems': result.first['totalItems'] ?? 0,
      'totalQuantity': result.first['totalQuantity'] ?? 0,
      'totalValue': (result.first['totalValue'] as num?)?.toDouble() ?? 0.0,
    };
  }

  // Get daily cash flow
  Future<Map<String, dynamic>> getDailyCashFlow(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().split('T')[0];
    
    // We don't have DailyBalances, so we'll just show daily movement
    
    // Income (Sales Payments)
    final incomeResult = await db.rawQuery('''
      SELECT COALESCE(SUM(Amount), 0) as total
      FROM SalePayments
      WHERE date(Date) = date(?)
    ''', [dateStr]);
    
    final income = (incomeResult.first['total'] as num).toDouble();
    
    // Outflow (Purchase Payments + Expenses)
    final purchasePaymentsResult = await db.rawQuery('''
      SELECT COALESCE(SUM(Amount), 0) as total
      FROM PurchasePayments
      WHERE date(Date) = date(?)
    ''', [dateStr]);
    
    final expensesResult = await db.rawQuery('''
      SELECT COALESCE(SUM(Amount), 0) as total
      FROM Expenses
      WHERE date(Date) = date(?)
    ''', [dateStr]);
    
    final purchasePayments = (purchasePaymentsResult.first['total'] as num).toDouble();
    final expenses = (expensesResult.first['total'] as num).toDouble();
    final totalOutflow = purchasePayments + expenses;
    final netCashFlow = income - totalOutflow;
    
    // Get transactions for the day
    final transactionsResult = await db.rawQuery('''
      SELECT 
        'sale_payment' as type,
        'تحصيل مبيعات' as description,
        Date,
        Amount as amount
      FROM SalePayments
      WHERE date(Date) = date(?)
      
      UNION ALL
      
      SELECT 
        'purchase_payment' as type,
        'دفع مشتريات' as description,
        Date,
        -Amount as amount
      FROM PurchasePayments
      WHERE date(Date) = date(?)
      
      UNION ALL
      
      SELECT 
        'expense' as type,
        'مصروف: ' || Type as description,
        Date,
        -Amount as amount
      FROM Expenses
      WHERE date(Date) = date(?)
      
      ORDER BY Date
    ''', [dateStr, dateStr, dateStr]);
    
    return {
      'date': date,
      'totalIncome': income,
      'totalExpenses': totalOutflow,
      'netCashFlow': netCashFlow,
      'transactions': List<Map<String, dynamic>>.from(transactionsResult),
    };
  }

  // ================= SALES REPORTS =================
  
  // 1. Daily Sales Summary
  Future<List<Map<String, dynamic>>> getDailySalesSummary(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        date(s.Date) as date,
        COUNT(DISTINCT s.Id) as salesCount,
        SUM(s.TotalAmount - s.Discount) as totalSales,
        SUM(sd.Quantity * p.CostPrice) as totalCost,
        SUM((s.TotalAmount - s.Discount) - (sd.Quantity * p.CostPrice)) as totalProfit
      FROM Sales s
      JOIN SaleDetails sd ON s.Id = sd.SaleId
      JOIN Products p ON sd.ProductId = p.Id
      WHERE date(s.Date) BETWEEN date(?) AND date(?)
        AND s.Type = 'Sale'
      GROUP BY date(s.Date)
      ORDER BY date(s.Date) DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 2. Sales by Product
  Future<List<Map<String, dynamic>>> getSalesByProduct(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        p.Id as productId,
        p.Name as productName,
        p.Barcode,
        SUM(sd.Quantity) as totalQuantity,
        SUM(sd.Quantity * sd.Price) as totalRevenue,
        SUM(sd.Quantity * p.CostPrice) as totalCost,
        SUM((sd.Quantity * sd.Price) - (sd.Quantity * p.CostPrice)) as totalProfit
      FROM SaleDetails sd
      JOIN Sales s ON sd.SaleId = s.Id
      JOIN Products p ON sd.ProductId = p.Id
      WHERE date(s.Date) BETWEEN date(?) AND date(?)
        AND s.Type = 'Sale'
      GROUP BY p.Id
      ORDER BY totalQuantity DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 3. Sales by Payment Type
  Future<List<Map<String, dynamic>>> getSalesByPaymentType(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        PaymentType as paymentType,
        COUNT(*) as transactionCount,
        SUM(TotalAmount - Discount) as totalAmount
      FROM Sales
      WHERE date(Date) BETWEEN date(?) AND date(?)
        AND Type = 'Sale'
      GROUP BY PaymentType
      ORDER BY totalAmount DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 4. Sales Return Report
  Future<List<Map<String, dynamic>>> getSalesReturnReport(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        date(Date) as date,
        CustomerName as customerName,
        TotalAmount as totalAmount,
        Notes as reason
      FROM Sales
      WHERE date(Date) BETWEEN date(?) AND date(?)
        AND Type = 'ReturnSale'
      ORDER BY Date DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // ================= PURCHASE REPORTS =================
  
  // 5. Daily Purchases Summary
  Future<List<Map<String, dynamic>>> getDailyPurchasesSummary(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        date(Date) as date,
        COUNT(*) as purchaseCount,
        SUM(TotalAmount) as totalPurchases,
        SUM(TotalAmount - RemainingAmount) as totalPaid,
        SUM(RemainingAmount) as totalDue
      FROM Purchases
      WHERE date(Date) BETWEEN date(?) AND date(?)
        AND Type = 'Purchase'
      GROUP BY date(Date)
      ORDER BY date(Date) DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 6. Top Suppliers
  Future<List<Map<String, dynamic>>> getTopSuppliers(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        SupplierName,
        COUNT(Id) as purchaseCount,
        SUM(TotalAmount) as totalPurchases,
        SUM(TotalAmount - RemainingAmount) as totalPaid,
        SUM(RemainingAmount) as totalDue
      FROM Purchases
      WHERE date(Date) BETWEEN date(?) AND date(?)
        AND Type = 'Purchase'
        AND SupplierName IS NOT NULL
      GROUP BY SupplierName
      ORDER BY totalPurchases DESC
      LIMIT 10
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 7. Purchase Payments Report
  Future<List<Map<String, dynamic>>> getPurchasePaymentsReport(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        Id as purchaseId,
        date(Date) as date,
        SupplierName as supplierName,
        TotalAmount as totalAmount,
        RemainingAmount as remainingAmount,
        (TotalAmount - RemainingAmount) as paidAmount,
        PaymentType as paymentMethod,
        Notes as notes
      FROM Purchases
      WHERE date(Date) BETWEEN date(?) AND date(?)
        AND Type = 'Purchase'
      ORDER BY Date DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // ================= PROFIT & MARGIN REPORTS =================
  
  // 8. Product Profitability Report
  Future<List<Map<String, dynamic>>> getProductProfitabilityReport(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        p.Id as productId,
        p.Name as productName,
        p.Barcode,
        COALESCE(sales.totalSold, 0) as quantitySold,
        p.SalePrice,
        p.CostPrice,
        COALESCE(sales.totalSales, 0) as totalSales,
        (COALESCE(sales.totalSold, 0) * p.CostPrice) as totalCost,
        (COALESCE(sales.totalSales, 0) - (COALESCE(sales.totalSold, 0) * p.CostPrice)) as profit
      FROM Products p
      LEFT JOIN (
        SELECT 
          sd.ProductId,
          SUM(sd.Quantity) as totalSold,
          SUM(sd.Quantity * sd.Price) as totalSales
        FROM SaleDetails sd
        JOIN Sales s ON sd.SaleId = s.Id
        WHERE date(s.Date) BETWEEN date(?) AND date(?)
          AND s.Type = 'Sale'
        GROUP BY sd.ProductId
      ) sales ON p.Id = sales.ProductId
      WHERE COALESCE(sales.totalSold, 0) > 0
      ORDER BY profit DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 9. Daily Profit Summary
  Future<List<Map<String, dynamic>>> getDailyProfitSummary(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        date(s.Date) as date,
        COUNT(DISTINCT s.Id) as totalSales,
        SUM(sd.Quantity) as totalItemsSold,
        SUM(s.TotalAmount - s.Discount) as totalRevenue,
        SUM(sd.Quantity * p.CostPrice) as totalCost,
        SUM((s.TotalAmount - s.Discount) - (sd.Quantity * p.CostPrice)) as grossProfit,
        SUM(s.Discount) as totalDiscount
      FROM Sales s
      JOIN SaleDetails sd ON s.Id = sd.SaleId
      JOIN Products p ON sd.ProductId = p.Id
      WHERE date(s.Date) BETWEEN date(?) AND date(?)
        AND s.Type = 'Sale'
      GROUP BY date(s.Date)
      ORDER BY date(s.Date) DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // ================= CUSTOMER & SUPPLIER REPORTS =================
  
  // 10. Customer Outstanding Balances
  Future<List<Map<String, dynamic>>> getCustomerOutstandingBalances() async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        CustomerName,
        COALESCE(SUM(RemainingAmount), 0) as outstandingBalance,
        COUNT(Id) as totalInvoices
      FROM Sales
      WHERE RemainingAmount > 0
      AND CustomerName IS NOT NULL
      GROUP BY CustomerName
      ORDER BY outstandingBalance DESC
    ''');
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 11. Supplier Outstanding Balances
  Future<List<Map<String, dynamic>>> getSupplierOutstandingBalances() async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        SupplierName,
        COALESCE(SUM(RemainingAmount), 0) as outstandingBalance,
        COUNT(Id) as totalInvoices
      FROM Purchases
      WHERE RemainingAmount > 0
      AND SupplierName IS NOT NULL
      GROUP BY SupplierName
      ORDER BY outstandingBalance DESC
    ''');
    
    return List<Map<String, dynamic>>.from(result);
  }

  // ================= EXPENSE REPORTS =================
  
  // 12. Expense by Type
  Future<List<Map<String, dynamic>>> getExpenseByType(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        Type as expenseType,
        COUNT(*) as transactionCount,
        SUM(Amount) as totalAmount
      FROM Expenses
      WHERE date(Date) BETWEEN date(?) AND date(?)
      GROUP BY Type
      ORDER BY totalAmount DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 13. Daily Expense Summary
  Future<List<Map<String, dynamic>>> getDailyExpenseSummary(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        date(Date) as date,
        COUNT(*) as transactionCount,
        SUM(Amount) as totalAmount
      FROM Expenses
      WHERE date(Date) BETWEEN date(?) AND date(?)
      GROUP BY date(Date)
      ORDER BY date(Date) DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // ================= NEW REPORTS =================

  // 14. Slow Moving Products (Products with no sales in period)
  Future<List<Map<String, dynamic>>> getSlowMovingProducts({int days = 30}) async {
    final db = await _dbHelper.database;
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    final result = await db.rawQuery('''
      SELECT 
        p.Id,
        p.Name,
        p.Barcode,
        p.Quantity,
        p.CostPrice,
        p.SalePrice,
        (p.Quantity * p.CostPrice) as stockValue,
        COALESCE(lastSale.lastSaleDate, 'لم يُباع') as lastSaleDate,
        COALESCE(lastSale.totalSold, 0) as totalSold
      FROM Products p
      LEFT JOIN (
        SELECT 
          sd.ProductId,
          MAX(s.Date) as lastSaleDate,
          SUM(sd.Quantity) as totalSold
        FROM SaleDetails sd
        JOIN Sales s ON sd.SaleId = s.Id
        WHERE s.Type = 'Sale'
        GROUP BY sd.ProductId
      ) lastSale ON p.Id = lastSale.ProductId
      WHERE lastSale.lastSaleDate IS NULL 
         OR date(lastSale.lastSaleDate) < date(?)
      ORDER BY p.Quantity DESC
    ''', [cutoffDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 15. Stock Movement Report (for a specific product)
  Future<List<Map<String, dynamic>>> getStockMovement(int productId, DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    final startStr = startDate.toIso8601String().split('T')[0];
    final endStr = endDate.toIso8601String().split('T')[0];
    
    final result = await db.rawQuery('''
      SELECT 'شراء' as type, p.Date as date, pd.Quantity as quantity, pd.Price as unitPrice,
             (pd.Quantity * pd.Price) as total, '+ إضافة' as effect
      FROM PurchaseDetails pd
      JOIN Purchases p ON pd.PurchaseId = p.Id
      WHERE pd.ProductId = ? AND p.Type = 'Purchase' AND date(p.Date) BETWEEN date(?) AND date(?)
      
      UNION ALL
      
      SELECT 'مرتجع شراء' as type, p.Date as date, pd.Quantity as quantity, pd.Price as unitPrice,
             (pd.Quantity * pd.Price) as total, '- خصم' as effect
      FROM PurchaseDetails pd
      JOIN Purchases p ON pd.PurchaseId = p.Id
      WHERE pd.ProductId = ? AND p.Type = 'ReturnPurchase' AND date(p.Date) BETWEEN date(?) AND date(?)
      
      UNION ALL
      
      SELECT 'بيع' as type, s.Date as date, sd.Quantity as quantity, sd.Price as unitPrice,
             (sd.Quantity * sd.Price) as total, '- خصم' as effect
      FROM SaleDetails sd
      JOIN Sales s ON sd.SaleId = s.Id
      WHERE sd.ProductId = ? AND s.Type = 'Sale' AND date(s.Date) BETWEEN date(?) AND date(?)
      
      UNION ALL
      
      SELECT 'مرتجع بيع' as type, s.Date as date, sd.Quantity as quantity, sd.Price as unitPrice,
             (sd.Quantity * sd.Price) as total, '+ إضافة' as effect
      FROM SaleDetails sd
      JOIN Sales s ON sd.SaleId = s.Id
      WHERE sd.ProductId = ? AND s.Type = 'ReturnSale' AND date(s.Date) BETWEEN date(?) AND date(?)
      
      ORDER BY date DESC
    ''', [productId, startStr, endStr, productId, startStr, endStr, productId, startStr, endStr, productId, startStr, endStr]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 16. Profit Per Invoice
  Future<List<Map<String, dynamic>>> getProfitPerInvoice(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        s.Id as invoiceId,
        s.Date as date,
        s.CustomerName as customerName,
        (s.TotalAmount - s.Discount) as totalSales,
        (
          SELECT COALESCE(SUM(sd.Quantity * p.CostPrice), 0)
          FROM SaleDetails sd
          JOIN Products p ON sd.ProductId = p.Id
          WHERE sd.SaleId = s.Id
        ) as totalCost,
        ((s.TotalAmount - s.Discount) - (
          SELECT COALESCE(SUM(sd.Quantity * p.CostPrice), 0)
          FROM SaleDetails sd
          JOIN Products p ON sd.ProductId = p.Id
          WHERE sd.SaleId = s.Id
        )) as profit,
        s.PaymentType as paymentType
      FROM Sales s
      WHERE s.Type = 'Sale' AND date(s.Date) BETWEEN date(?) AND date(?)
      ORDER BY profit DESC
    ''', [startDate.toIso8601String().split('T')[0], endDate.toIso8601String().split('T')[0]]);
    
    return List<Map<String, dynamic>>.from(result);
  }

  // 17. End of Day Summary (Comprehensive)
  Future<Map<String, dynamic>> getEndOfDaySummary(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().split('T')[0];
    
    // Sales
    final salesResult = await db.rawQuery('''
      SELECT 
        COUNT(*) as salesCount,
        COALESCE(SUM(TotalAmount - Discount), 0) as totalSales
      FROM Sales
      WHERE date(Date) = date(?) AND Type = 'Sale'
    ''', [dateStr]);
    
    // Sales Returns
    final returnsResult = await db.rawQuery('''
      SELECT 
        COUNT(*) as returnsCount,
        COALESCE(SUM(TotalAmount), 0) as totalReturns
      FROM Sales
      WHERE date(Date) = date(?) AND Type = 'ReturnSale'
    ''', [dateStr]);
    
    // Cash Received (Sale Payments)
    final cashReceivedResult = await db.rawQuery('''
      SELECT COALESCE(SUM(Amount), 0) as total
      FROM SalePayments
      WHERE date(Date) = date(?)
    ''', [dateStr]);
    
    // Purchases
    final purchasesResult = await db.rawQuery('''
      SELECT 
        COUNT(*) as purchasesCount,
        COALESCE(SUM(TotalAmount), 0) as totalPurchases
      FROM Purchases
      WHERE date(Date) = date(?) AND Type = 'Purchase'
    ''', [dateStr]);
    
    // Cash Paid (Purchase Payments)
    final cashPaidResult = await db.rawQuery('''
      SELECT COALESCE(SUM(Amount), 0) as total
      FROM PurchasePayments
      WHERE date(Date) = date(?)
    ''', [dateStr]);
    
    // Expenses
    final expensesResult = await db.rawQuery('''
      SELECT 
        COUNT(*) as expensesCount,
        COALESCE(SUM(Amount), 0) as totalExpenses
      FROM Expenses
      WHERE date(Date) = date(?)
    ''', [dateStr]);
    
    // Calculate COGS for profit
    final cogsResult = await db.rawQuery('''
      SELECT COALESCE(SUM(sd.Quantity * p.CostPrice), 0) as totalCost
      FROM SaleDetails sd
      JOIN Sales s ON sd.SaleId = s.Id
      JOIN Products p ON sd.ProductId = p.Id
      WHERE date(s.Date) = date(?) AND s.Type = 'Sale'
    ''', [dateStr]);
    
    // Credit Sales (unpaid)
    final creditSalesResult = await db.rawQuery('''
      SELECT 
        COUNT(*) as count,
        COALESCE(SUM(RemainingAmount), 0) as total
      FROM Sales
      WHERE date(Date) = date(?) AND Type = 'Sale' AND RemainingAmount > 0
    ''', [dateStr]);
    
    final totalSales = (salesResult.first['totalSales'] as num?)?.toDouble() ?? 0;
    final totalReturns = (returnsResult.first['totalReturns'] as num?)?.toDouble() ?? 0;
    final netSales = totalSales - totalReturns;
    final cogs = (cogsResult.first['totalCost'] as num?)?.toDouble() ?? 0;
    final expenses = (expensesResult.first['totalExpenses'] as num?)?.toDouble() ?? 0;
    final grossProfit = netSales - cogs;
    final netProfit = grossProfit - expenses;
    final cashReceived = (cashReceivedResult.first['total'] as num?)?.toDouble() ?? 0;
    final cashPaid = (cashPaidResult.first['total'] as num?)?.toDouble() ?? 0 + expenses;
    final netCash = cashReceived - cashPaid;
    
    return {
      'date': date,
      'salesCount': salesResult.first['salesCount'] ?? 0,
      'totalSales': totalSales,
      'returnsCount': returnsResult.first['returnsCount'] ?? 0,
      'totalReturns': totalReturns,
      'netSales': netSales,
      'purchasesCount': purchasesResult.first['purchasesCount'] ?? 0,
      'totalPurchases': (purchasesResult.first['totalPurchases'] as num?)?.toDouble() ?? 0,
      'expensesCount': expensesResult.first['expensesCount'] ?? 0,
      'totalExpenses': expenses,
      'cogs': cogs,
      'grossProfit': grossProfit,
      'netProfit': netProfit,
      'cashReceived': cashReceived,
      'cashPaid': cashPaid,
      'netCash': netCash,
      'creditSalesCount': creditSalesResult.first['count'] ?? 0,
      'creditSalesAmount': (creditSalesResult.first['total'] as num?)?.toDouble() ?? 0,
    };
  }

  // 18. Monthly Sales Comparison
  Future<List<Map<String, dynamic>>> getMonthlySalesComparison({int months = 6}) async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        strftime('%Y-%m', Date) as month,
        COUNT(DISTINCT Id) as salesCount,
        COALESCE(SUM(TotalAmount - Discount), 0) as totalSales,
        (
          SELECT COALESCE(SUM(sd.Quantity * p.CostPrice), 0)
          FROM SaleDetails sd
          JOIN Sales s2 ON sd.SaleId = s2.Id
          JOIN Products p ON sd.ProductId = p.Id
          WHERE strftime('%Y-%m', s2.Date) = strftime('%Y-%m', Sales.Date) AND s2.Type = 'Sale'
        ) as totalCost
      FROM Sales
      WHERE Type = 'Sale' AND Date >= date('now', '-' || ? || ' months')
      GROUP BY strftime('%Y-%m', Date)
      ORDER BY month DESC
    ''', [months]);
    
    // Calculate profit and growth
    final List<Map<String, dynamic>> resultWithGrowth = [];
    for (var i = 0; i < result.length; i++) {
      final current = result[i];
      final sales = (current['totalSales'] as num?)?.toDouble() ?? 0;
      final cost = (current['totalCost'] as num?)?.toDouble() ?? 0;
      final profit = sales - cost;
      
      double growth = 0;
      if (i < result.length - 1) {
        final previousSales = (result[i + 1]['totalSales'] as num?)?.toDouble() ?? 0;
        if (previousSales > 0) {
          growth = ((sales - previousSales) / previousSales) * 100;
        }
      }
      
      resultWithGrowth.add({
        ...current,
        'profit': profit,
        'growth': growth,
      });
    }
    
    return resultWithGrowth;
  }

  // 19. Gross Margin Per Product
  Future<List<Map<String, dynamic>>> getGrossMarginPerProduct() async {
    final db = await _dbHelper.database;
    
    final result = await db.rawQuery('''
      SELECT 
        p.Id,
        p.Name,
        p.Barcode,
        p.CostPrice,
        p.SalePrice,
        (p.SalePrice - p.CostPrice) as profitPerUnit,
        CASE 
          WHEN p.CostPrice > 0 THEN 
            ROUND(((p.SalePrice - p.CostPrice) / p.CostPrice) * 100, 2)
          ELSE 0 
        END as marginPercentage,
        COALESCE(sales.totalSold, 0) as totalSold,
        COALESCE(sales.totalRevenue, 0) as totalRevenue,
        COALESCE(sales.totalSold, 0) * p.CostPrice as totalCost,
        COALESCE(sales.totalRevenue, 0) - (COALESCE(sales.totalSold, 0) * p.CostPrice) as totalProfit
      FROM Products p
      LEFT JOIN (
        SELECT 
          sd.ProductId,
          SUM(sd.Quantity) as totalSold,
          SUM(sd.Quantity * sd.Price) as totalRevenue
        FROM SaleDetails sd
        JOIN Sales s ON sd.SaleId = s.Id
        WHERE s.Type = 'Sale'
        GROUP BY sd.ProductId
      ) sales ON p.Id = sales.ProductId
      ORDER BY marginPercentage DESC
    ''');
    
    return List<Map<String, dynamic>>.from(result);
  }
}

