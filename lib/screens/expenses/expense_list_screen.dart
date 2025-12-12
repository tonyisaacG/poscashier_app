import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/expense_provider.dart';
import 'expense_add_screen.dart';
import 'expense_details_screen.dart';

class ExpenseListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('المصروفات'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () async {
              final added = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ExpenseAddScreen()),
              );
              if (added == true) provider.loadExpenses();
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: provider.loadExpenses(),
        builder: (context, snapshot) {
          if (provider.expenses.isEmpty) {
            return Center(child: Text('لا توجد مصروفات'));
          }
          return ListView.builder(
            itemCount: provider.expenses.length,
            itemBuilder: (context, index) {
              final expense = provider.expenses[index];
              return ListTile(
                        title: Text(expense.type),
                subtitle: Text(
                    '${expense.amount.toStringAsFixed(2)} ج.م - ${expense.date.toLocal().toString().split(' ')[0]}'),
                trailing: Icon(Icons.arrow_forward_ios),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpenseDetailsScreen(expense: expense),
                    ),
                  );
                  provider.loadExpenses();
                },
              );
            },
          );
        },
      ),
    );
  }
}
