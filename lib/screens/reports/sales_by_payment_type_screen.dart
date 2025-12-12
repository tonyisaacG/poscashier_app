import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/providers/report_provider.dart';

class SalesByPaymentTypeScreen extends StatefulWidget {
  const SalesByPaymentTypeScreen({super.key});

  @override
  State<SalesByPaymentTypeScreen> createState() => _SalesByPaymentTypeScreenState();
}

class _SalesByPaymentTypeScreenState extends State<SalesByPaymentTypeScreen> {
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
    await context.read<ReportProvider>().loadSalesByPaymentType(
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

  String _getPaymentTypeName(String type) {
    switch (type.toLowerCase()) {
      case 'cash':
        return 'نقدي';
      case 'card':
        return 'بطاقة';
      case 'wallet':
        return 'محفظة';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المبيعات حسب طريقة الدفع'),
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
          if (provider.isLoading && provider.salesByPaymentType.isEmpty) {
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

          if (provider.salesByPaymentType.isEmpty) {
            return const Center(child: Text('لا توجد بيانات متاحة'));
          }

          // Calculate total
          final totalAmount = provider.salesByPaymentType.fold<double>(
            0,
            (sum, item) => sum + (item['totalAmount'] as num).toDouble(),
          );

          return Column(
            children: [
              // Summary Card
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: _buildSummaryCard(
                  'إجمالي المبيعات',
                  _numberFormat.format(totalAmount),
                  Colors.blue,
                ),
              ),
              // Pie Chart
              SizedBox(
                height: 200,
                child: _buildPieChart(provider.salesByPaymentType, totalAmount),
              ),
              // Data Table
              Expanded(
                child: ListView.builder(
                  itemCount: provider.salesByPaymentType.length,
                  itemBuilder: (context, index) {
                    final item = provider.salesByPaymentType[index];
                    final percentage = (item['totalAmount'] as num).toDouble() /
                        totalAmount *
                        100;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        title: Text(_getPaymentTypeName(item['paymentType'] ?? '')),
                        subtitle: LinearProgressIndicator(
                          value: percentage / 100,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getColorForIndex(index),
                          ),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _numberFormat.format(item['totalAmount']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${percentage.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: Colors.grey,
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

  Widget _buildPieChart(List<Map<String, dynamic>> data, double total) {
    // For a real app, consider using a proper charting library like fl_chart
    return Center(
      child: Text(
        'Pie Chart Visualization\n(Use a charting library like fl_chart for better visualization)',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey[600]),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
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
    ];
    return colors[index % colors.length];
  }
}
