import 'package:flutter/foundation.dart';
import 'package:pos_cashier/repositories/report_service.dart';
import 'package:pos_cashier/database/database_helper.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/services/app_logger.dart';

class ReportProvider with ChangeNotifier {
  final ReportService _reportService;
  final _numberFormat =
      intl.NumberFormat.currency(symbol: 'ر.س', decimalDigits: 2);

  // Loading and error states
  bool _isLoading = false;
  String? _error;

  // Report data
  Map<String, dynamic>? _dailyOverview;
  List<Map<String, dynamic>> _lowStockProducts = [];
  List<Map<String, dynamic>> _topSellingProducts = [];
  List<Map<String, dynamic>> _stockLevels = [];
  Map<String, dynamic>? _stockValuation;
  Map<String, dynamic>? _cashFlow;

  // Sales Reports
  List<Map<String, dynamic>> _dailySalesSummary = [];
  List<Map<String, dynamic>> _salesByProduct = [];
  List<Map<String, dynamic>> _salesByPaymentType = [];
  List<Map<String, dynamic>> _salesReturns = [];

  // Purchase Reports
  List<Map<String, dynamic>> _dailyPurchasesSummary = [];
  List<Map<String, dynamic>> _topSuppliers = [];
  List<Map<String, dynamic>> _purchasePayments = [];

  // Profit & Margin Reports
  List<Map<String, dynamic>> _productProfitability = [];
  List<Map<String, dynamic>> _dailyProfitSummary = [];

  // Customer & Supplier Reports
  List<Map<String, dynamic>> _customerOutstandingBalances = [];
  List<Map<String, dynamic>> _supplierOutstandingBalances = [];

  // Expense Reports
  List<Map<String, dynamic>> _expensesByType = [];
  List<Map<String, dynamic>> _dailyExpenseSummary = [];

  ReportProvider(DatabaseHelper dbHelper)
      : _reportService = ReportService(dbHelper);

  // Getters for loading and error states
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Dashboard Getters
  Map<String, dynamic>? get dailyOverview => _dailyOverview;
  List<Map<String, dynamic>> get lowStockProducts => _lowStockProducts;
  List<Map<String, dynamic>> get topSellingProducts => _topSellingProducts;
  List<Map<String, dynamic>> get stockLevels => _stockLevels;
  Map<String, dynamic>? get stockValuation => _stockValuation;
  Map<String, dynamic>? get cashFlow => _cashFlow;

  // Sales Reports Getters
  List<Map<String, dynamic>> get dailySalesSummary => _dailySalesSummary;
  List<Map<String, dynamic>> get salesByProduct => _salesByProduct;
  List<Map<String, dynamic>> get salesByPaymentType => _salesByPaymentType;
  List<Map<String, dynamic>> get salesReturns => _salesReturns;

  // Purchase Reports Getters
  List<Map<String, dynamic>> get dailyPurchasesSummary =>
      _dailyPurchasesSummary;
  List<Map<String, dynamic>> get topSuppliers => _topSuppliers;
  List<Map<String, dynamic>> get purchasePayments => _purchasePayments;

  // Profit & Margin Getters
  List<Map<String, dynamic>> get productProfitability => _productProfitability;
  List<Map<String, dynamic>> get dailyProfitSummary => _dailyProfitSummary;

  // Customer & Supplier Getters
  List<Map<String, dynamic>> get customerOutstandingBalances =>
      _customerOutstandingBalances;
  List<Map<String, dynamic>> get supplierOutstandingBalances =>
      _supplierOutstandingBalances;

  // Expense Getters
  List<Map<String, dynamic>> get expensesByType => _expensesByType;
  List<Map<String, dynamic>> get dailyExpenseSummary => _dailyExpenseSummary;

  // Load all reports
  Future<void> loadAllReports({DateTime? date}) async {
    _setLoading(true);
    final reportDate = date ?? DateTime.now();

    try {
      await Future.wait([
        // Dashboard reports
        loadDailyOverview(date: reportDate),
        loadLowStockProducts(),
        loadTopSellingProducts(),
        loadStockLevels(),
        loadStockValuation(),
        loadCashFlow(reportDate),

        // Sales reports
        loadDailySalesSummary(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),
        loadSalesByProduct(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),
        loadSalesByPaymentType(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),
        loadSalesReturns(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),

        // Purchase reports
        loadDailyPurchasesSummary(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),
        loadTopSuppliers(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),
        loadPurchasePaymentsReport(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),

        // Profit & margin reports
        loadProductProfitabilityReport(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),
        loadDailyProfitSummary(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),

        // Customer & supplier reports
        loadCustomerOutstandingBalances(),
        loadSupplierOutstandingBalances(),

        // Expense reports
        loadExpensesByType(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),
        loadDailyExpenseSummary(
          startDate: DateTime(reportDate.year, reportDate.month, 1),
          endDate: reportDate,
        ),
      ]);
      _error = null;
    } catch (e, stack) {
      _error = 'Failed to load reports: $e';
      AppLogger.error('Failed to load all reports', e, stack);
    } finally {
      _setLoading(false);
    }
  }

  // Load daily overview
  Future<void> loadDailyOverview({DateTime? date}) async {
    _setLoading(true);
    try {
      _dailyOverview =
          await _reportService.getDailyOverview(date ?? DateTime.now());
      _error = null;
    } catch (e, stack) {
      _error = 'Failed to load daily overview: $e';
      AppLogger.error('Failed to load daily overview', e, stack);
    } finally {
      _setLoading(false);
    }
  }

  // 2. Low Stock Products
  Future<void> loadLowStockProducts() async {
    _setLoading(true);
    try {
      _lowStockProducts = await _reportService.getLowStockProducts();
      _error = null;
    } catch (e) {
      _error = 'Failed to load low stock products: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 3. Top Selling Products
  Future<void> loadTopSellingProducts({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _setLoading(true);
    try {
      _topSellingProducts = await _reportService.getTopSellingProducts(
        startDate: startDate,
        endDate: endDate,
      );
      _error = null;
    } catch (e) {
      _error = 'Failed to load top selling products: $e';
      if (kDebugMode) {
        print(_error);
      }
    } finally {
      _setLoading(false);
    }
  }

  // Load stock levels
  Future<void> loadStockLevels() async {
    _setLoading(true);
    try {
      _stockLevels = await _reportService.getStockLevels();
      _error = null;
    } catch (e) {
      _error = 'Failed to load stock levels: $e';
      if (kDebugMode) {
        print(_error);
      }
    } finally {
      _setLoading(false);
    }
  }

  // Load stock valuation
  Future<void> loadStockValuation() async {
    _setLoading(true);
    try {
      _stockValuation = await _reportService.getStockValuation();
      _error = null;
    } catch (e) {
      _error = 'Failed to load stock valuation: $e';
      if (kDebugMode) {
        print(_error);
      }
    } finally {
      _setLoading(false);
    }
  }

  // Load cash flow for a specific date
  Future<void> loadCashFlow(DateTime date) async {
    _setLoading(true);
    try {
      _cashFlow = await _reportService.getDailyCashFlow(date);
      _error = null;
    } catch (e) {
      _error = 'Failed to load cash flow: $e';
      if (kDebugMode) {
        print(_error);
      }
    } finally {
      _setLoading(false);
    }
  }

  // ================= SALES REPORTS =================

  // 1. Daily Sales Summary
  Future<void> loadDailySalesSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _dailySalesSummary =
          await _reportService.getDailySalesSummary(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load daily sales summary: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 2. Sales by Product
  Future<void> loadSalesByProduct({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _salesByProduct =
          await _reportService.getSalesByProduct(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load sales by product: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 3. Sales by Payment Type
  Future<void> loadSalesByPaymentType({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _salesByPaymentType =
          await _reportService.getSalesByPaymentType(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load sales by payment type: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 4. Sales Return Report
  Future<void> loadSalesReturns({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _salesReturns =
          await _reportService.getSalesReturnReport(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load sales returns: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // ================= PURCHASE REPORTS =================

  // 5. Daily Purchases Summary
  Future<void> loadDailyPurchasesSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _dailyPurchasesSummary =
          await _reportService.getDailyPurchasesSummary(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load daily purchases summary: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 6. Top Suppliers
  Future<void> loadTopSuppliers({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _topSuppliers = await _reportService.getTopSuppliers(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load top suppliers: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 7. Purchase Payments Report
  Future<void> loadPurchasePaymentsReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _purchasePayments =
          await _reportService.getPurchasePaymentsReport(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load purchase payments: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // ================= PROFIT & MARGIN REPORTS =================

  // 8. Product Profitability Report
  Future<void> loadProductProfitabilityReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _productProfitability = await _reportService
          .getProductProfitabilityReport(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load product profitability: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 9. Daily Profit Summary
  Future<void> loadDailyProfitSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _dailyProfitSummary =
          await _reportService.getDailyProfitSummary(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load daily profit summary: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // ================= CUSTOMER & SUPPLIER REPORTS =================

  // 10. Customer Outstanding Balances
  Future<void> loadCustomerOutstandingBalances() async {
    _setLoading(true);
    try {
      _customerOutstandingBalances =
          await _reportService.getCustomerOutstandingBalances();
      _error = null;
    } catch (e) {
      _error = 'Failed to load customer balances: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 11. Supplier Outstanding Balances
  Future<void> loadSupplierOutstandingBalances() async {
    _setLoading(true);
    try {
      _supplierOutstandingBalances =
          await _reportService.getSupplierOutstandingBalances();
      _error = null;
    } catch (e) {
      _error = 'Failed to load supplier balances: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // ================= EXPENSE REPORTS =================

  // 12. Expense by Type
  Future<void> loadExpensesByType({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _expensesByType =
          await _reportService.getExpenseByType(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load expenses by type: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 13. Daily Expense Summary
  Future<void> loadDailyExpenseSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _dailyExpenseSummary =
          await _reportService.getDailyExpenseSummary(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load daily expense summary: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // ================= NEW REPORTS =================

  // New report data
  List<Map<String, dynamic>> _slowMovingProducts = [];
  List<Map<String, dynamic>> _stockMovement = [];
  List<Map<String, dynamic>> _profitPerInvoice = [];
  Map<String, dynamic>? _endOfDaySummary;
  List<Map<String, dynamic>> _monthlySalesComparison = [];
  List<Map<String, dynamic>> _grossMarginPerProduct = [];

  // Getters
  List<Map<String, dynamic>> get slowMovingProducts => _slowMovingProducts;
  List<Map<String, dynamic>> get stockMovement => _stockMovement;
  List<Map<String, dynamic>> get profitPerInvoice => _profitPerInvoice;
  Map<String, dynamic>? get endOfDaySummary => _endOfDaySummary;
  List<Map<String, dynamic>> get monthlySalesComparison => _monthlySalesComparison;
  List<Map<String, dynamic>> get grossMarginPerProduct => _grossMarginPerProduct;

  // 14. Slow Moving Products
  Future<void> loadSlowMovingProducts({int days = 30}) async {
    _setLoading(true);
    try {
      _slowMovingProducts = await _reportService.getSlowMovingProducts(days: days);
      _error = null;
    } catch (e) {
      _error = 'Failed to load slow moving products: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 15. Stock Movement
  Future<void> loadStockMovement({
    required int productId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _stockMovement = await _reportService.getStockMovement(productId, startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load stock movement: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 16. Profit Per Invoice
  Future<void> loadProfitPerInvoice({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _setLoading(true);
    try {
      _profitPerInvoice = await _reportService.getProfitPerInvoice(startDate, endDate);
      _error = null;
    } catch (e) {
      _error = 'Failed to load profit per invoice: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 17. End of Day Summary
  Future<void> loadEndOfDaySummary({DateTime? date}) async {
    _setLoading(true);
    try {
      _endOfDaySummary = await _reportService.getEndOfDaySummary(date ?? DateTime.now());
      _error = null;
    } catch (e) {
      _error = 'Failed to load end of day summary: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 18. Monthly Sales Comparison
  Future<void> loadMonthlySalesComparison({int months = 6}) async {
    _setLoading(true);
    try {
      _monthlySalesComparison = await _reportService.getMonthlySalesComparison(months: months);
      _error = null;
    } catch (e) {
      _error = 'Failed to load monthly sales comparison: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  // 19. Gross Margin Per Product
  Future<void> loadGrossMarginPerProduct() async {
    _setLoading(true);
    try {
      _grossMarginPerProduct = await _reportService.getGrossMarginPerProduct();
      _error = null;
    } catch (e) {
      _error = 'Failed to load gross margin per product: $e';
      if (kDebugMode) print(_error);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
