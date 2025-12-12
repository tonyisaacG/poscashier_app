import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/providers/report_provider.dart';

class SalesByProductScreen extends StatefulWidget {
  const SalesByProductScreen({super.key});

  @override
  State<SalesByProductScreen> createState() => _SalesByProductScreenState();
}

class _SalesByProductScreenState extends State<SalesByProductScreen> {
  final _numberFormat = intl.NumberFormat.currency(symbol: 'ر.س', decimalDigits: 2);
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ReportProvider>().loadSalesByProduct(
          startDate: _dateRange.start,
          endDate: _dateRange.end,
        );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المبيعات حسب المنتج'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: () => _selectDateRange(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Consumer<ReportProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.salesByProduct.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('حدث خطأ: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          if (provider.salesByProduct.isEmpty) {
            return const Center(child: Text('لا توجد بيانات متاحة'));
          }

          // Calculate totals
          final totalSales = provider.salesByProduct.fold<double>(
            0,
            (sum, item) => sum + (item['totalRevenue'] as num).toDouble(),
          );

          final totalProfit = provider.salesByProduct.fold<double>(
            0,
            (sum, item) => sum + (item['totalProfit'] as num).toDouble(),
          );

          return Column(
            children: [
              // Summary Cards
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    _buildSummaryCard(
                      'إجمالي المبيعات',
                      _numberFormat.format(totalSales),
                      Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    _buildSummaryCard(
                      'إجمالي الربح',
                      _numberFormat.format(totalProfit),
                      Colors.green,
                    ),
                  ],
                ),
              ),
              // Data Table
              Expanded(
                child: ListView.builder(
                  itemCount: provider.salesByProduct.length,
                  itemBuilder: (context, index) {
                    final item = provider.salesByProduct[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        title: Text(item['productName'] ?? 'غير معروف'),
                        subtitle: Text('الكمية: ${item['totalQuantity']}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _numberFormat.format(item['totalRevenue']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'ربح: ${_numberFormat.format(item['totalProfit'])}',
                              style: TextStyle(
                                color: (item['totalProfit'] as num).toDouble() >= 0
                                    ? Colors.green
                                    : Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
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
                  fontSize: 18,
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
}
