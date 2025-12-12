import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/expense.dart';
import '../../providers/expense_provider.dart';
import 'expense_add_screen.dart';

class ExpenseDetailsScreen extends StatelessWidget {
  final Expense expense;
  ExpenseDetailsScreen({required this.expense});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text('تفاصيل المصروف'),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () async {
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ExpenseAddScreen(expense: expense),
                ),
              );
              if (updated == true) provider.loadExpenses();
            },
          ),
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text('تأكيد الحذف'),
                  content: Text('هل تريد حذف هذا المصروف؟'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text('إلغاء')),
                    ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text('حذف')),
                  ],
                ),
              );
              if (confirm == true) {
                await provider.deleteExpense(expense.id!);
                Navigator.pop(context, true);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('النوع: ${expense.type}', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('المبلغ: ${expense.amount.toStringAsFixed(2)} ج.م',
                style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('التاريخ: ${expense.date.toLocal().toString().split(' ')[0]}',
                style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text('ملاحظات: ${expense.notes ?? '-'}',
                style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
