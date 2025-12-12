import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pos_cashier/providers/report_provider.dart';

class ExpenseReportsScreen extends StatefulWidget {
  const ExpenseReportsScreen({super.key});

  @override
  State<ExpenseReportsScreen> createState() => _ExpenseReportsScreenState();
}

class _ExpenseReportsScreenState extends State<ExpenseReportsScreen> {
  final _numberFormat = intl.NumberFormat.currency(symbol: 'ر.س', decimalDigits: 2);
  final _dateFormat = intl.DateFormat('yyyy-MM-dd');
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );
  String _reportType = 'byType'; // 'byType', 'daily', 'category'
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      context.read<ReportProvider>().loadExpensesByType(
            startDate: _dateRange.start,
            endDate: _dateRange.end,
          ),
      context.read<ReportProvider>().loadDailyExpenseSummary(
            startDate: _dateRange.start,
            endDate: _dateRange.end,
          ),
    ]);
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      initialDateRange: _dateRange,
    );

    if (picked != null && picked != _dateRange) {
      setState(() {
        _dateRange = picked;
        _loadData();
      });
    }
  }

  Future<void> _exportToCsv() async {
    setState(() {
      _isExporting = true;
    });

    try {
      final provider = context.read<ReportProvider>();
      final data = _reportType == 'byType' 
          ? provider.expensesByType 
          : _reportType == 'daily'
              ? provider.dailyExpenseSummary
              : [];

      if (data.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد بيانات للتصدير')),
        );
        return;
      }

      // Create CSV content
      String csvContent = '';
      
      // Add headers
      if (_reportType == 'byType') {
        csvContent += 'نوع المصروف,المبلغ\n';
        for (var item in data) {
          csvContent += '"${item['expenseType']}",${item['totalAmount']}\n';
        }
      } else if (_reportType == 'daily') {
        csvContent += 'التاريخ,المبلغ,عدد المصروفات\n';
        for (var item in data) {
          csvContent += '"${_dateFormat.format(DateTime.parse(item['date']))}",${item['totalAmount']},${item['transactionCount']}\n';
        }
      }

      // Get directory for saving the file
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/expense_report_${DateTime.now().millisecondsSinceEpoch}.csv');
      
      // Write to file
      await file.writeAsString(csvContent);
      
      // Share the file
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'تقرير المصروفات',
        text: 'مرفق تقرير المصروفات',
      );
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تصدير الملف: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تقارير المصروفات'),
          actions: [
            if (!_isExporting)
              IconButton(
                icon: const Icon(Icons.file_download),
                onPressed: _exportToCsv,
                tooltip: 'تصدير إلى CSV',
              ),
            IconButton(
              icon: const Icon(Icons.date_range),
              onPressed: _isExporting ? null : () => _selectDateRange(context),
              tooltip: 'اختر النطاق الزمني',
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _isExporting ? null : _loadData,
              tooltip: 'تحديث البيانات',
            ),
          ],
          bottom: TabBar(
            onTap: (index) {
              setState(() {
                _reportType = index == 0 ? 'byType' : 'daily';
              });
            },
            tabs: const [
              Tab(text: 'حسب النوع'),
              Tab(text: 'يومي'),
            ],
          ),
        ),
        body: _isExporting
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildExpenseByTypeTab(),
                  _buildDailyExpenseTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildExpenseByTypeTab() {
    return Consumer<ReportProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.expensesByType.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return _buildErrorWidget(provider.error!);
        }

        if (provider.expensesByType.isEmpty) {
          return const Center(child: Text('لا توجد مصروفات في الفترة المحددة'));
        }

        final totalExpenses = provider.expensesByType.fold<double>(
          0,
          (sum, item) => sum + (item['totalAmount'] as num).toDouble(),
        );

        return Column(
          children: [
            // Summary Card
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: _buildSummaryCard(
                'إجمالي المصروفات',
                _numberFormat.format(totalExpenses),
                Colors.deepPurple,
              ),
            ),
            // Expenses by Type List
            Expanded(
              child: ListView.builder(
                itemCount: provider.expensesByType.length,
                itemBuilder: (context, index) {
                  final expense = provider.expensesByType[index];
                  final percentage = (expense['totalAmount'] as num).toDouble() / totalExpenses * 100;

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ListTile(
                      title: Text(
                        expense['expenseType'] ?? 'غير مصنف',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: percentage / 100,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getColorForIndex(index),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${percentage.toStringAsFixed(1)}% من إجمالي المصروفات',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      trailing: Text(
                        _numberFormat.format(expense['totalAmount']),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDailyExpenseTab() {
    return Consumer<ReportProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.dailyExpenseSummary.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return _buildErrorWidget(provider.error!);
        }

        if (provider.dailyExpenseSummary.isEmpty) {
          return const Center(child: Text('لا توجد مصروفات في الفترة المحددة'));
        }

        final totalExpenses = provider.dailyExpenseSummary.fold<double>(
          0,
          (sum, item) => sum + (item['totalAmount'] as num).toDouble(),
        );

        final averageDailyExpense = totalExpenses / provider.dailyExpenseSummary.length;

        return Column(
          children: [
            // Summary Cards
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  _buildSummaryCard(
                    'إجمالي المصروفات',
                    _numberFormat.format(totalExpenses),
                    Colors.deepPurple,
                  ),
                  const SizedBox(width: 8),
                  _buildSummaryCard(
                    'متوسط المصروف اليومي',
                    _numberFormat.format(averageDailyExpense),
                    Colors.indigo,
                  ),
                ],
              ),
            ),
            // Daily Expenses List
            Expanded(
              child: ListView.builder(
                itemCount: provider.dailyExpenseSummary.length,
                itemBuilder: (context, index) {
                  final daily = provider.dailyExpenseSummary[index];
                  final date = DateTime.parse(daily['date']);
                  
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ListTile(
                      title: Text(
                        _dateFormat.format(date),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('${daily['transactionCount']} مصروف'),
                      trailing: Text(
                        _numberFormat.format(daily['totalAmount']),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('حدث خطأ: $error'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadData,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorForIndex(int index) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.purple,
      Colors.teal,
      Colors.amber,
      Colors.blueGrey,
      Colors.pink,
      Colors.indigo,
    ];
    return colors[index % colors.length];
  }
}
