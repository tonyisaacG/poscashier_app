import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/providers/report_provider.dart';

class TopProductsScreen extends StatefulWidget {
  const TopProductsScreen({super.key});

  @override
  State<TopProductsScreen> createState() => _TopProductsScreenState();
}

class _TopProductsScreenState extends State<TopProductsScreen> {
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadTopProducts();
  }

  Future<void> _loadTopProducts() async {
    await context.read<ReportProvider>().loadTopSellingProducts(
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
      });
      await _loadTopProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = intl.DateFormat('yyyy-MM-dd');

    return Directionality(
      textDirection: TextDirection.rtl, // Using Flutter's TextDirection
      child: Scaffold(
        appBar: AppBar(
          title: const Text('أفضل المنتجات مبيعاً'),
          backgroundColor: Colors.green,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadTopProducts,
            ),
          ],
        ),
        body: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('الفترة من:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Text(dateFormat.format(_dateRange.start)),
                        const Spacer(),
                        const Text('إلى:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Text(dateFormat.format(_dateRange.end)),
                        IconButton(
                          icon: const Icon(Icons.calendar_today, size: 20),
                          onPressed: () => _selectDateRange(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Form(
                      key: _formKey,
                      child: Row(
                        children: [
                          const Text(''),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () {
                              _loadTopProducts();
                              if (_formKey.currentState?.validate() ?? false) {
                                _loadTopProducts();
                              }
                            },
                            icon: const Icon(Icons.search),
                            label: const Text('تطبيق'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Consumer<ReportProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.error != null) {
                    return Center(
                      child: Text('حدث خطأ: ${provider.error}'),
                    );
                  }

                  final products = provider.topSellingProducts;
                  if (products.isEmpty) {
                    return const Center(
                      child: Text('لا توجد بيانات متاحة'),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final totalQuantity = (product['totalQuantity'] as num).toDouble();
                      final totalRevenue =
                          (product['totalRevenue'] as num).toDouble();

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green.shade100,
                            child: Text('${index + 1}'),
                          ),
                          title: Text(
                            product['productName']?.toString() ?? 'منتج غير معروف',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('الكمية المباعة: ${totalQuantity.toStringAsFixed(2)}'),
                              const SizedBox(height: 2),
                              Text(
                                  'إجمالي المبيعات: ${totalRevenue.toStringAsFixed(2)} ج.م'),
                            ],
                          ),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
