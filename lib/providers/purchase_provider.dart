// lib/providers/purchase_provider.dart
import 'package:flutter/foundation.dart';
import '../models/purchase.dart';
import '../models/purchase_stats.dart';
import '../repositories/PurchaseService.dart';
import '../services/app_logger.dart';

class PurchaseProvider with ChangeNotifier {
  final PurchaseService _purchaseService = PurchaseService();

  // state
  List<Purchase> _purchases = [];
  List<Purchase> _returns = [];
  bool _isLoading = false;
  bool _isStatsLoading = false;
  String? _error;

  // Stats
  PurchaseStats? _purchaseStats;
  PurchaseStats? _returnStats;
  List<Map<String, dynamic>> _supplierStats = [];
  bool _isSupplierStatsLoading = false;
  Map<String, dynamic> _stats = {};
  Future<Map<String, dynamic>>? _statsFuture;

  // disposed flag to avoid calling notifyListeners after dispose
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // Getters
  bool get isLoading => _isLoading;
  bool get isStatsLoading => _isStatsLoading;
  List<Purchase> get purchases => List.unmodifiable(_purchases);
  List<Purchase> get returns => List.unmodifiable(_returns);
  String? get error => _error;
  PurchaseStats? get purchaseStats => _purchaseStats;
  PurchaseStats? get returnStats => _returnStats;
  List<Map<String, dynamic>> get supplierStats =>
      List.unmodifiable(_supplierStats);
  bool get isSupplierStatsLoading => _isSupplierStatsLoading;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  // ========== PRIVATE HELPERS ==========

  /// Helper method to execute an async operation with loading state management
  Future<T> _executeWithLoading<T>({
    required Future<T> Function() action,
    String? errorMessage,
    bool isStatsLoading = false,
  }) async {
    if (isStatsLoading) {
      _isStatsLoading = true;
    } else {
      _isLoading = true;
    }

    _error = null;
    _safeNotify();

    try {
      return await action();
    } catch (e, stack) {
      _error = errorMessage != null
          ? '$errorMessage: ${e.toString()}'
          : e.toString();
      AppLogger.error(errorMessage ?? 'Operation failed', e, stack);
      rethrow;
    } finally {
      if (isStatsLoading) {
        _isStatsLoading = false;
      } else {
        _isLoading = false;
      }
      _safeNotify();
    }
  }

  // ========== LOADING METHODS ==========

  /// Refresh purchase statistics
  Future<void> refreshStats() async {
    await getPurchaseStats(force: true);
  }

  /// Load supplier statistics
  Future<void> loadSupplierStatistics() async {
    if (_isSupplierStatsLoading) return;

    await _executeWithLoading(
      action: () async {
        _supplierStats = await _purchaseService.getSupplierStatistics();
      },
      errorMessage: 'Failed to load supplier statistics',
      isStatsLoading: true,
    );
  }

  /// Get purchase statistics
  Future<Map<String, dynamic>> getPurchaseStats({bool force = false}) async {
    if (!force && _statsFuture != null) return _statsFuture!;

    try {
      _statsFuture = _executeWithLoading<Map<String, dynamic>>(
        action: () async {
          final results = await Future.wait([
            _purchaseService.getPurchaseStats(),
            _purchaseService.getReturnStats(),
          ]);

          _purchaseStats = results[0] as PurchaseStats?;
          _returnStats = results[1] as PurchaseStats?;

          // Convert PurchaseStats to map using reflection or direct property access
          Map<String, dynamic> _purchaseStatsToMap(PurchaseStats? stats) {
            if (stats == null) return {};

            // Access properties directly since we can't use toJson()
            // This assumes PurchaseStats has these properties
            return {
              'totalAmount': stats.totalAmount,
              'paidAmount': stats.paidAmount,
              'remainingAmount': stats.remainingAmount,
              // Add other properties as needed
            };
          }

          // Update the stats cache
          _stats = {
            'purchaseStats': _purchaseStatsToMap(_purchaseStats),
            'returnStats': _purchaseStatsToMap(_returnStats),
          };

          return _stats;
        },
        errorMessage: 'Failed to get purchase stats',
        isStatsLoading: true,
      );

      return _statsFuture!;
    } catch (e, stack) {
      _stats = <String, dynamic>{};
      _error = 'Failed to load purchase stats: ${e.toString()}';
      AppLogger.error('Failed to load purchase stats', e, stack);
      rethrow;
    }
  }

  /// Add a new purchase
  Future<bool> addPurchase(Purchase purchase) async {
    try {
      await _executeWithLoading(
        action: () async {
          final newPurchase = await _purchaseService.addPurchase(purchase);
          _purchases.insert(0, newPurchase);
          await refreshStats();
          return true;
        },
        errorMessage: 'Failed to add purchase',
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Add a new purchase return
  Future<bool> addReturn(Purchase purchaseReturn) async {
    try {
      await _executeWithLoading(
        action: () async {
          final newReturn =
              await _purchaseService.addPurchaseReturn(purchaseReturn);
          _returns.insert(0, newReturn);
          await refreshStats();
          return true;
        },
        errorMessage: 'Failed to add return',
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  // ========== PAYMENT METHODS ==========

  /// Process a payment for a purchase
  Future<bool> processPayment({
    required int purchaseId,
    required double amount,
    required String paymentMethod,
    String? notes,
  }) async {
    try {
      await _executeWithLoading(
        action: () async {
          final purchase = [..._purchases, ..._returns]
              .firstWhere((p) => p.id == purchaseId);
          final remainingAmount = purchase.remainingAmount;

          if (amount <= 0 || amount > remainingAmount) {
            throw Exception('Invalid payment amount');
          }

          // Add payment through service
          await _purchaseService.addPayment(
            purchaseId,
            amount,
            paymentMethod,
            DateTime.now(),
            notes,
          );

          // Refresh data
          await loadPurchases(force: true);
          return true;
        },
        errorMessage: 'Failed to process payment',
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  // ========== STATISTICS ==========

  /// Get purchase statistics
  Map<String, dynamic> getStatistics() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final thisMonth = DateTime(now.year, now.month, 1);

    double totalPurchases = 0;
    double todayPurchases = 0;
    double monthlyPurchases = 0;
    double totalRemaining = 0;
    int purchaseCount = 0;
    int returnCount = 0;

    for (var purchase in _purchases) {
      if (purchase.isReturn) {
        returnCount++;
        continue;
      }

      purchaseCount++;
      totalPurchases += purchase.totalAmount;
      totalRemaining += purchase.remainingAmount ?? 0;

      if (purchase.date.isAfter(today)) {
        todayPurchases += purchase.totalAmount;
      }

      if (purchase.date.isAfter(thisMonth)) {
        monthlyPurchases += purchase.totalAmount;
      }
    }

    return {
      'totalPurchases': totalPurchases,
      'todayPurchases': todayPurchases,
      'monthlyPurchases': monthlyPurchases,
      'totalRemaining': totalRemaining,
      'purchaseCount': purchaseCount,
      'returnCount': returnCount,
    };
  }

  // ========== FILTER METHODS ==========

  /// Get filtered purchases based on search query and credit filter
  List<Purchase> getFilteredPurchases({
    required String query,
    required bool showCreditOnly,
    bool includeReturns = false,
  }) {
    return _purchases.where((purchase) {
      // Filter by return status
      if (!includeReturns && purchase.isReturn) return false;

      // Filter by credit status
      if (showCreditOnly && (purchase.remainingAmount ?? 0) <= 0) return false;

      // Filter by search query
      if (query.isNotEmpty) {
        final queryLower = query.toLowerCase();
        final matchesSupplier =
            purchase.supplierName?.toLowerCase().contains(queryLower) ?? false;
        final matchesNotes =
            purchase.notes?.toLowerCase().contains(queryLower) ?? false;
        final matchesId = purchase.id?.toString().contains(query) ?? false;

        if (!matchesSupplier && !matchesNotes && !matchesId) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // ========== LOAD LIST ==========
  /// Load all purchases and returns
  Future<void> loadPurchases({bool force = false}) async {
    if (_isLoading && !force) return;

    await _executeWithLoading(
      action: () async {
        final items = await _purchaseService.getAllPurchases();
        _purchases = items.where((p) => !p.isReturn).toList();
        _returns = items.where((p) => p.isReturn).toList();
      },
      errorMessage: 'Failed to load purchases',
    );
  }

  // ========== CRUD (create/returns/payments/delete) ==========
  Future<bool> createPurchase({
    required DateTime date,
    required String supplierName,
    required List<PurchaseDetail> items,
    required double totalAmount,
    required String paymentType,
    double discount = 0,
    double paidAmount = 0,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    try {
      final remainingAmount = totalAmount - paidAmount;

      final actualPaymentType = (paidAmount >= totalAmount)
          ? PaymentType.Cash
          : (paidAmount > 0 ? PaymentType.Partial : PaymentType.Credit);

      final purchase = Purchase(
        date: date,
        supplierName: supplierName,
        discount: discount,
        remainingAmount: remainingAmount,
        paymentType: actualPaymentType,
        type: PurchaseType.Purchase,
        notes: notes,
        items: items,
      );

      await _purchaseService.createPurchase(
        purchase,
        items,
        initialPayment: paidAmount > 0 ? paidAmount : null,
        paymentMethod: paidAmount > 0 ? 'Cash' : null,
      );

      // refresh list & stats after create
      await Future.wait([
        loadPurchases(force: true),
        getPurchaseStats(force: true),
      ]);

      return true;
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> createReturnPurchase({
    required int originalPurchaseId,
    required DateTime date,
    required String supplierName,
    required List<PurchaseDetail> items,
    required double totalAmount,
    required String paymentType,
    double discount = 0,
    double paidAmount = 0,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    try {
      final remainingAmount = totalAmount - paidAmount;

      final actualPaymentType = (paidAmount >= totalAmount)
          ? PaymentType.Cash
          : (paidAmount > 0 ? PaymentType.Partial : PaymentType.Credit);

      final returnPurchase = Purchase(
        date: date,
        supplierName: supplierName,
        remainingAmount: remainingAmount,
        discount: discount,
        paymentType: actualPaymentType,
        type: PurchaseType.ReturnPurchase,
        notes: notes != null
            ? 'مرتجع من فاتورة #$originalPurchaseId - $notes'
            : 'مرتجع من فاتورة #$originalPurchaseId',
        items: items,
      );

      await _purchaseService.createPurchase(
        returnPurchase,
        items,
        initialPayment: paidAmount > 0 ? paidAmount : null,
        paymentMethod: paidAmount > 0 ? 'Cash' : null,
      );

      await Future.wait([
        loadPurchases(force: true),
        getPurchaseStats(force: true),
      ]);

      return true;
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> addPayment({
    required int purchaseId,
    required double amount,
    required String paymentMethod,
    required DateTime date,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    try {
      await _purchaseService.addPayment(
          purchaseId, amount, paymentMethod, date, notes);

      await Future.wait([
        loadPurchases(force: true),
        getPurchaseStats(force: true),
      ]);

      return true;
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> deletePurchase(int purchaseId) async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    try {
      await _purchaseService.deletePurchase(purchaseId);

      await Future.wait([
        loadPurchases(force: true),
        getPurchaseStats(force: true),
      ]);

      return true;
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> deletePayment(int paymentId) async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    try {
      await _purchaseService.deletePayment(paymentId);

      await Future.wait([
        loadPurchases(force: true),
        getPurchaseStats(force: true),
      ]);

      return true;
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  // READ helpers
  Future<Purchase?> getPurchaseById(int id) async {
    try {
      final purchase = await _purchaseService.getPurchaseById(id);
      final items = await _purchaseService.getPurchaseDetails(id);
      return purchase.copyWith(items: items);
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return null;
    }
  }

  Future<List<PurchasePayment>> getPurchasePayments(int purchaseId) async {
    try {
      return await _purchaseService.getPurchasePayments(purchaseId);
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return [];
    }
  }

  Future<List<Purchase>> getCreditPurchases() async {
    try {
      return await _purchaseService.getCreditPurchases();
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return [];
    }
  }

  /// Check if a purchase can have more returns (not fully returned)
  Future<bool> canCreateReturnForPurchase(int purchaseId) async {
    try {
      return await _purchaseService.canCreateReturnForPurchase(purchaseId);
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return false;
    }
  }

  /// Get returnable quantities for a purchase
  Future<Map<int, double>> getReturnableQuantities(int purchaseId) async {
    try {
      return await _purchaseService.getReturnableQuantities(purchaseId);
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return {};
    }
  }

  /// Update purchase image
  Future<bool> updatePurchaseImage(int purchaseId, String? imagePath) async {
    try {
      await _purchaseService.updatePurchaseImage(purchaseId, imagePath);
      await loadPurchases(force: true);
      return true;
    } catch (e) {
      _error = e.toString();
      _safeNotify();
      return false;
    }
  }
}
