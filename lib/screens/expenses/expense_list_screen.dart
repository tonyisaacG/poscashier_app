import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/expense_provider.dart';
import '../../constants/expense_categories.dart';
import 'expense_add_screen.dart';
import 'expense_details_screen.dart';

class ExpenseListScreen extends StatefulWidget {
  @override
  _ExpenseListScreenState createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ExpenseProvider>(context, listen: false).loadExpenses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المصروفات'),
          backgroundColor: Colors.red[700],
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final added = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ExpenseAddScreen()),
                );
                if (added == true) {
                  Provider.of<ExpenseProvider>(context, listen: false)
                      .loadExpenses();
                }
              },
            ),
          ],
        ),
        body: Consumer<ExpenseProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.expenses.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.expenses.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.money_off,
                      size: 80,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'لا توجد مصروفات',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final added = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ExpenseAddScreen()),
                        );
                        if (added == true) {
                          provider.loadExpenses();
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('إضافة مصروف جديد'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                      ),
                    ),
                  ],
                ),
              );
            }

            // Group expenses by date
            final Map<String, List<dynamic>> groupedExpenses = {};
            for (var expense in provider.expenses) {
              final dateKey =
                  '${expense.date.day}/${expense.date.month}/${expense.date.year}';
              if (!groupedExpenses.containsKey(dateKey)) {
                groupedExpenses[dateKey] = [];
              }
              groupedExpenses[dateKey]!.add(expense);
            }

            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: groupedExpenses.length,
              itemBuilder: (context, index) {
                final dateKey = groupedExpenses.keys.elementAt(index);
                final expenses = groupedExpenses[dateKey]!;
                final dayTotal = expenses.fold<double>(
                    0, (sum, e) => sum + (e.amount as double));

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date Header
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dateKey,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red[50],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${dayTotal.toStringAsFixed(2)} ج.م',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.red[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Expense Cards
                    ...expenses.map((expense) => Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Color(ExpenseCategories.getColorValue(
                                            expense.type))
                                        .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  ExpenseCategories.getEmoji(expense.type),
                                  style: const TextStyle(fontSize: 24),
                                ),
                              ),
                            ),
                            title: Text(
                              expense.type,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: expense.notes != null
                                ? Text(
                                    expense.notes!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Colors.grey[600]),
                                  )
                                : null,
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${expense.amount.toStringAsFixed(2)} ج.م',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.red[700],
                                  ),
                                ),
                              ],
                            ),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ExpenseDetailsScreen(expense: expense),
                                ),
                              );
                              provider.loadExpenses();
                            },
                          ),
                        )),
                    if (index < groupedExpenses.length - 1)
                      const Divider(height: 24),
                  ],
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final added = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ExpenseAddScreen()),
            );
            if (added == true) {
              Provider.of<ExpenseProvider>(context, listen: false)
                  .loadExpenses();
            }
          },
          backgroundColor: Colors.red[700],
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
