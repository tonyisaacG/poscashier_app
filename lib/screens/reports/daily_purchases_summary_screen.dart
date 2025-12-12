import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/providers/report_provider.dart';

class DailyPurchasesSummaryScreen extends StatefulWidget {
  const DailyPurchasesSummaryScreen({super.key});

  @override
  State<DailyPurchasesSummaryScreen> createState() => _DailyPurchasesSummaryScreenState();
}

class _DailyPurchasesSummaryScreenState extends State<DailyPurchasesSummaryScreen> {
  final _numberFormat = intl.NumberFormat.currency(symbol: 'ر.س', decimalDigits: 2);
  final _dateFormat = intl.DateFormat('yyyy-MM-dd');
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
    await context.read<ReportProvider>().loadDailyPurchasesSummary(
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
        title: const Text('ملخص المشتريات اليومية'),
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
          if (provider.isLoading && provider.dailyPurchasesSummary.isEmpty) {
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

          if (provider.dailyPurchasesSummary.isEmpty) {
            return const Center(child: Text('لا توجد مشتريات في الفترة المحددة'));
          }

          // Calculate totals
          // Calculate totals
          final totalPurchases = provider.dailyPurchasesSummary.fold<double>(
            0,
            (sum, item) => sum + (item['totalPurchases'] as num).toDouble(),
          );

          final totalInvoices = provider.dailyPurchasesSummary.fold<int>(
            0,
            (sum, item) => sum + (item['purchaseCount'] as int),
          );

          return Column(
            children: [
              // Summary Cards
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    _buildSummaryCard(
                      'إجمالي المشتريات',
                      _numberFormat.format(totalPurchases),
                      Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    _buildSummaryCard(
                      'عدد الفواتير',
                      totalInvoices.toString(),
                      Colors.green,
                    ),
                  ],
                ),
              ),
              // Data Table
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('التاريخ')),
                      DataColumn(
                        label: Text('إجمالي المشتريات'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: Text('عدد الفواتير'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: Text('متوسط الفاتورة'),
                        numeric: true,
                      ),
                    ],
                    rows: provider.dailyPurchasesSummary.map((purchase) {
                      final date = DateTime.parse(purchase['date'] as String);
                      final avgPurchase = purchase['totalPurchases'] / (purchase['purchaseCount'] as int);
                      
                      return DataRow(
                        cells: [
                          DataCell(Text(_dateFormat.format(date))),
                          DataCell(Text(_numberFormat.format(purchase['totalPurchases']))),
                          DataCell(Text(purchase['purchaseCount'].toString())),
                          DataCell(Text(_numberFormat.format(avgPurchase))),
                        ],
                      );
                    }).toList(),
                  ),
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
