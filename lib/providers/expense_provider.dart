import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../repositories/ExpenseService.dart';
import '../services/app_logger.dart';

class ExpenseProvider with ChangeNotifier {
  final ExpenseService _expenseService = ExpenseService();

  List<Expense> _expenses = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ==================== LOAD DATA ====================

  /// Load all expenses
  Future<void> loadExpenses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _expenses = await _expenseService.getAllExpenses();
      _error = null;
    } catch (e, stack) {
      _error = e.toString();
      AppLogger.error('Failed to load expenses', e, stack);
      _expenses = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==================== STATISTICS ====================

  /// Get expense statistics
  Future<Map<String, dynamic>> getExpenseStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final stats = await _expenseService.getExpenseStats();
      _error = null;
      _isLoading = false;
      notifyListeners();
      return stats;
    } catch (e, stack) {
      _error = e.toString();
      AppLogger.error('Failed to get expense stats', e, stack);
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // ==================== CRUD OPERATIONS ====================

  /// Create a new expense
  Future<Expense?> createExpense(Expense expense) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final id = await _expenseService.createExpense(expense);
      if (id != null) {
        final newExpense = expense.copyWith(id: id);
        await loadExpenses();
        return newExpense;
      }
      return null;
    } catch (e, stack) {
      _error = e.toString();
      AppLogger.error('Failed to create expense', e, stack);
      notifyListeners();
      return null;
    }
  }

  /// Update an existing expense
  Future<bool> updateExpense(Expense expense) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final rowsUpdated = await _expenseService.updateExpense(expense);
      if (rowsUpdated > 0) {
        await loadExpenses();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete an expense
  Future<bool> deleteExpense(int id) async {
    try {
      final rowsDeleted = await _expenseService.deleteExpense(id);
      if (rowsDeleted > 0) {
        await loadExpenses();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
