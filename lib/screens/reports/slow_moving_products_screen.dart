import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/providers/report_provider.dart';

class SlowMovingProductsScreen extends StatefulWidget {
  const SlowMovingProductsScreen({super.key});

  @override
  State<SlowMovingProductsScreen> createState() => _SlowMovingProductsScreenState();
}

class _SlowMovingProductsScreenState extends State<SlowMovingProductsScreen> {
  int _selectedDays = 30;
  final List<int> _dayOptions = [7, 14, 30, 60, 90];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ReportProvider>().loadSlowMovingProducts(days: _selectedDays);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المنتجات الراكدة'),
          backgroundColor: Colors.orange,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadData,
            ),
          ],
        ),
        body: Column(
          children: [
            // Filter Card
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text(
                      'منتجات لم تُباع منذ:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 16),
                    DropdownButton<int>(
                      value: _selectedDays,
                      items: _dayOptions.map((days) {
                        return DropdownMenuItem(
                          value: days,
                          child: Text('$days يوم'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedDays = value);
                          _loadData();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Products List
            Expanded(
              child: Consumer<ReportProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.error != null) {
                    return Center(child: Text('خطأ: ${provider.error}'));
                  }

                  final products = provider.slowMovingProducts;
                  if (products.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, size: 64, color: Colors.green),
                          SizedBox(height: 16),
                          Text(
                            'لا توجد منتجات راكدة!',
                            style: TextStyle(fontSize: 18),
                          ),
                          Text('جميع المنتجات تتحرك بشكل جيد'),
                        ],
                      ),
                    );
                  }

                  // Calculate total value
                  final totalValue = products.fold<double>(
                    0, 
                    (sum, p) => sum + ((p['stockValue'] as num?)?.toDouble() ?? 0),
                  );

                  return Column(
                    children: [
                      // Summary Card
                      Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: Colors.orange.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildSummaryItem(
                                'عدد المنتجات',
                                '${products.length}',
                                Icons.inventory_2,
                              ),
                              _buildSummaryItem(
                                'قيمة المخزون الراكد',
                                '${totalValue.toStringAsFixed(2)} ج.م',
                                Icons.attach_money,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // List
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            final quantity = (product['Quantity'] as num?)?.toDouble() ?? 0;
                            final costPrice = (product['CostPrice'] as num?)?.toDouble() ?? 0;
                            final stockValue = (product['stockValue'] as num?)?.toDouble() ?? 0;
                            final lastSaleDate = product['lastSaleDate']?.toString() ?? 'لم يُباع';

                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.orange.shade100,
                                  child: const Icon(Icons.warning, color: Colors.orange),
                                ),
                                title: Text(
                                  product['Name']?.toString() ?? '',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('الكمية: ${quantity.toStringAsFixed(0)}'),
                                    Text('آخر بيع: $lastSaleDate'),
                                    Text(
                                      'قيمة المخزون: ${stockValue.toStringAsFixed(2)} ج.م',
                                      style: const TextStyle(color: Colors.orange),
                                    ),
                                  ],
                                ),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.orange, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
