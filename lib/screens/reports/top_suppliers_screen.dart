import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/providers/report_provider.dart';

class TopSuppliersScreen extends StatefulWidget {
  const TopSuppliersScreen({super.key});

  @override
  State<TopSuppliersScreen> createState() => _TopSuppliersScreenState();
}

class _TopSuppliersScreenState extends State<TopSuppliersScreen> {
  final _numberFormat = intl.NumberFormat.currency(symbol: 'ر.س', decimalDigits: 2);
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 90)),
    end: DateTime.now(),
  );
  int _limit = 10;
  final List<int> _limitOptions = [5, 10, 20, 50];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ReportProvider>().loadTopSuppliers(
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
        title: const Text('أفضل الموردين'),
        actions: [
          // Limit dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 14.0),
            child: DropdownButton<int>(
              value: _limit,
              dropdownColor: Theme.of(context).cardColor,
              items: _limitOptions.map((int value) {
                return DropdownMenuItem<int>(
                  value: value,
                  child: Text('عرض $value'),
                );
              }).toList(),
              onChanged: (int? newValue) {
                if (newValue != null) {
                  setState(() {
                    _limit = newValue;
                  });
                }
              },
            ),
          ),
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
          if (provider.isLoading && provider.topSuppliers.isEmpty) {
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

          if (provider.topSuppliers.isEmpty) {
            return const Center(child: Text('لا توجد بيانات للموردين'));
          }

          // Apply limit
          final limitedSuppliers = provider.topSuppliers.take(_limit).toList();
          
          // Calculate total purchases for percentage calculation
          final totalPurchases = limitedSuppliers.fold<double>(
            0,
            (sum, supplier) => sum + (supplier['totalPurchases'] as num).toDouble(),
          );

          return Column(
            children: [
              // Summary Card
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: _buildSummaryCard(
                  'إجمالي المشتريات',
                  _numberFormat.format(totalPurchases),
                  Colors.blue,
                ),
              ),
              // Suppliers List
              Expanded(
                child: ListView.builder(
                  itemCount: limitedSuppliers.length,
                  itemBuilder: (context, index) {
                    final supplier = limitedSuppliers[index];
                    final percentage = (supplier['totalPurchases'] as num).toDouble() / 
                        totalPurchases * 100;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getColorForIndex(index).withOpacity(0.2),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: _getColorForIndex(index),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          supplier['supplierName'] ?? 'مورد غير معروف',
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
                              '${percentage.toStringAsFixed(1)}% من إجمالي المشتريات',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _numberFormat.format(supplier['totalPurchases']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '${supplier['purchaseCount']} عملية شراء',
                              style: const TextStyle(fontSize: 12),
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
      Colors.amber,
      Colors.blueGrey,
      Colors.pink,
      Colors.indigo,
    ];
    return colors[index % colors.length];
  }
}
