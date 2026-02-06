import 'package:flutter/foundation.dart';
import '../models/sale.dart';
import '../repositories/sale_service.dart';
import '../services/app_logger.dart';

class SaleProvider with ChangeNotifier {
  final SaleService _saleService = SaleService();

  // State
  List<Sale> _sales = [];
  List<Sale> _returnSales = [];
  bool _isLoading = false;
  String? _error;
  Sale? _currentSale;

  // Getters
  List<Sale> get sales => _sales;
  List<Sale> get returnSales => _returnSales;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Sale? get currentSale => _currentSale;

  // Get sale by ID
  Future<Sale> getSaleById(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final sale = await _saleService.getSaleById(id);
      if (sale == null) {
        throw Exception('Sale not found');
      }
      _currentSale = sale;
      notifyListeners();
      return sale;
    } catch (e, stack) {
      _error = 'Failed to load sale: $e';
      AppLogger.error(_error!, e, stack);
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load all sales with optional filters
  Future<void> loadSales({
    DateTime? startDate,
    DateTime? endDate,
    String? customerName,
    bool loadMore = false,
  }) async {
    if (!loadMore) {
      _sales = [];
      _returnSales = [];
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load regular sales
      final salesList = await _saleService.getSales(
        startDate: startDate,
        endDate: endDate,
        isReturn: false,
        customerName: customerName,
        limit: 20,
        offset: loadMore ? _sales.length : 0,
      );

      // Load return sales
      final returnList = await _saleService.getSales(
        startDate: startDate,
        endDate: endDate,
        isReturn: true,
        customerName: customerName,
        limit: 20,
        offset: loadMore ? _returnSales.length : 0,
      );

      if (loadMore) {
        _sales.addAll(salesList);
        _returnSales.addAll(returnList);
      } else {
        _sales = salesList;
        _returnSales = returnList;
      }
    } catch (e, stack) {
      _error = 'فشل تحميل المبيعات: $e';
      AppLogger.error('Error loading sales', e, stack);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load a single sale by ID
  Future<void> loadSaleById(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final sale = await _saleService.getSaleById(id);
      if (sale != null) {
        _currentSale = sale;
      } else {
        _error = 'لم يتم العثور على الفاتورة';
      }
    } catch (e, stack) {
      _error = 'فشل تحميل تفاصيل الفاتورة: $e';
      AppLogger.error('Error loading sale by ID', e, stack);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new sale
  Future<int> addSale(Sale sale) async {
    try {
      final saleId = await _saleService.addSale(sale);
      // Reload sales after adding
      await loadSales();
      return saleId;
    } catch (e) {
      debugPrint('Error adding sale: $e');
      rethrow;
    }
  }

  // Add payment to a sale
  Future<bool> addSalePayment(SalePayment payment) async {
    try {
      await _saleService.addPayment(payment);
      // Reload sales to update remainingAmount
      await loadSales();
      return true;
    } catch (e) {
      debugPrint('Error adding sale payment: $e');
      return false;
    }
  }

  // Get payments for a sale
  Future<List<SalePayment>> getSalePayments(int saleId) async {
    try {
      return await _saleService.getPaymentsForSale(saleId);
    } catch (e) {
      debugPrint('Error getting sale payments: $e');
      rethrow;
    }
  }

  // Delete a sale
  Future<void> deleteSale(int id) async {
    try {
      await _saleService.deleteSale(id);
      // Reload sales after deletion
      await loadSales();
    } catch (e) {
      debugPrint('Error deleting sale: $e');
      rethrow;
    }
  }

  // Check if a sale can have returns
  Future<bool> canCreateReturnForSale(int saleId) async {
    try {
      return await _saleService.canCreateReturnForSale(saleId);
    } catch (e) {
      debugPrint('Error checking can create return: $e');
      return false;
    }
  }

  // Get returnable quantities for a sale
  Future<Map<int, double>> getReturnableQuantities(int saleId) async {
    try {
      return await _saleService.getReturnableQuantities(saleId);
    } catch (e) {
      debugPrint('Error getting returnable quantities: $e');
      return {};
    }
  }

  // Update sale image
  Future<bool> updateSaleImage(int saleId, String? imagePath) async {
    try {
      await _saleService.updateSaleImage(saleId, imagePath);
      await loadSales();
      return true;
    } catch (e) {
      debugPrint('Error updating sale image: $e');
      return false;
    }
  }

  // Get sale details
  Future<List<SaleDetail>> getSaleDetails(int saleId) async {
    try {
      return await _saleService.getSaleDetails(saleId);
    } catch (e) {
      debugPrint('Error getting sale details: $e');
      return [];
    }
  }
}
