import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/expense.dart';

class ExpenseService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // ==================== STATISTICS ====================

  /// Get expense statistics
  Future<Map<String, dynamic>> getExpenseStats() async {
    try {
      final db = await _db.database;
      
      // Get total expenses amount
      final totalExpensesResult = await db.rawQuery('''
        SELECT COALESCE(SUM(Amount), 0) as total 
        FROM Expenses
      ''');
      
      // Get expenses count
      final expensesCountResult = await db.rawQuery('''
        SELECT COUNT(*) as count 
        FROM Expenses
      ''');
      
      // Get expenses by type
      final expensesByTypeResult = await db.rawQuery('''
        SELECT 
          COALESCE(Type, 'غير مصنف') as category,
          SUM(Amount) as total
        FROM Expenses
        GROUP BY Type
        ORDER BY total DESC
      ''');

      return {
        'totalExpenses': (totalExpensesResult.first['total'] as num).toDouble(),
        'expensesCount': (expensesCountResult.first['count'] as int),
        'expensesByCategory': expensesByTypeResult,
      };
    } catch (e) {
      throw Exception('Failed to get expense stats: $e');
    }
  }

  // ==================== CRUD OPERATIONS ====================

  /// Get all expenses
  Future<List<Expense>> getAllExpenses() async {
    try {
      final db = await _db.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'Expenses',
        orderBy: 'Date DESC',
      );
      return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
    } catch (e) {
      throw Exception('Failed to load expenses: $e');
    }
  }

  /// Get expense by ID
  Future<Expense?> getExpenseById(int id) async {
    try {
      final db = await _db.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'Expenses',
        where: 'Id = ?',
        whereArgs: [id],
      );
      if (maps.isNotEmpty) {
        return Expense.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load expense: $e');
    }
  }

  /// Create a new expense
  Future<int> createExpense(Expense expense) async {
    try {
      final db = await _db.database;
      return await db.insert('Expenses', expense.toMap());
    } catch (e) {
      throw Exception('Failed to create expense: $e');
    }
  }

  /// Update an existing expense
  Future<int> updateExpense(Expense expense) async {
    try {
      final db = await _db.database;
      return await db.update(
        'Expenses',
        expense.toMap(),
        where: 'Id = ?',
        whereArgs: [expense.id],
      );
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  /// Delete an expense
  Future<int> deleteExpense(int id) async {
    try {
      final db = await _db.database;
      return await db.delete(
        'Expenses',
        where: 'Id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  /// Search expenses by type or notes
  Future<List<Expense>> searchExpenses(String query) async {
    try {
      final db = await _db.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'Expenses',
        where: 'Type LIKE ? OR Notes LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'Date DESC',
      );
      return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
    } catch (e) {
      throw Exception('Failed to search expenses: $e');
    }
  }

  /// Get expenses between two dates
  Future<List<Expense>> getExpensesByDateRange(DateTime start, DateTime end) async {
    try {
      final db = await _db.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'Expenses',
        where: 'Date BETWEEN ? AND ?',
        whereArgs: [start.toIso8601String(), end.toIso8601String()],
        orderBy: 'Date DESC',
      );
      return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
    } catch (e) {
      throw Exception('Failed to get expenses by date range: $e');
    }
  }
}
