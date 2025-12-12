import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/providers/report_provider.dart';

class GrossMarginScreen extends StatefulWidget {
  const GrossMarginScreen({super.key});

  @override
  State<GrossMarginScreen> createState() => _GrossMarginScreenState();
}

class _GrossMarginScreenState extends State<GrossMarginScreen> {
  String _sortBy = 'margin'; // margin, profit, sold
  bool _descending = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ReportProvider>().loadGrossMarginPerProduct();
  }

  List<Map<String, dynamic>> _sortProducts(List<Map<String, dynamic>> products) {
    final sorted = List<Map<String, dynamic>>.from(products);
    sorted.sort((a, b) {
      double aVal = 0, bVal = 0;
      switch (_sortBy) {
        case 'margin':
          aVal = (a['marginPercentage'] as num?)?.toDouble() ?? 0;
          bVal = (b['marginPercentage'] as num?)?.toDouble() ?? 0;
          break;
        case 'profit':
          aVal = (a['totalProfit'] as num?)?.toDouble() ?? 0;
          bVal = (b['totalProfit'] as num?)?.toDouble() ?? 0;
          break;
        case 'sold':
          aVal = (a['totalSold'] as num?)?.toDouble() ?? 0;
          bVal = (b['totalSold'] as num?)?.toDouble() ?? 0;
          break;
      }
      return _descending ? bVal.compareTo(aVal) : aVal.compareTo(bVal);
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('هامش الربح'),
          backgroundColor: Colors.purple,
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.sort),
              onSelected: (value) {
                setState(() {
                  if (_sortBy == value) {
                    _descending = !_descending;
                  } else {
                    _sortBy = value;
                    _descending = true;
                  }
                });
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'margin',
                  child: Row(
                    children: [
                      if (_sortBy == 'margin')
                        Icon(
                          _descending ? Icons.arrow_downward : Icons.arrow_upward,
                          size: 16,
                        ),
                      const SizedBox(width: 8),
                      const Text('نسبة الهامش'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'profit',
                  child: Row(
                    children: [
                      if (_sortBy == 'profit')
                        Icon(
                          _descending ? Icons.arrow_downward : Icons.arrow_upward,
                          size: 16,
                        ),
                      const SizedBox(width: 8),
                      const Text('إجمالي الربح'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'sold',
                  child: Row(
                    children: [
                      if (_sortBy == 'sold')
                        Icon(
                          _descending ? Icons.arrow_downward : Icons.arrow_upward,
                          size: 16,
                        ),
                      const SizedBox(width: 8),
                      const Text('الكمية المباعة'),
                    ],
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadData,
            ),
          ],
        ),
        body: Consumer<ReportProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.error != null) {
              return Center(child: Text('خطأ: ${provider.error}'));
            }

            final products = _sortProducts(provider.grossMarginPerProduct);
            if (products.isEmpty) {
              return const Center(child: Text('لا توجد منتجات'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                final name = product['Name']?.toString() ?? '';
                final costPrice = (product['CostPrice'] as num?)?.toDouble() ?? 0;
                final salePrice = (product['SalePrice'] as num?)?.toDouble() ?? 0;
                final profitPerUnit = (product['profitPerUnit'] as num?)?.toDouble() ?? 0;
                final marginPercentage = (product['marginPercentage'] as num?)?.toDouble() ?? 0;
                final totalSold = (product['totalSold'] as num?)?.toDouble() ?? 0;
                final totalProfit = (product['totalProfit'] as num?)?.toDouble() ?? 0;

                // Color based on margin
                Color marginColor;
                if (marginPercentage >= 30) {
                  marginColor = Colors.green;
                } else if (marginPercentage >= 15) {
                  marginColor = Colors.orange;
                } else {
                  marginColor = Colors.red;
                }

                return Card(
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: marginColor.withOpacity(0.1),
                      child: Text(
                        '${marginPercentage.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: marginColor,
                        ),
                      ),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Row(
                      children: [
                        Text('ربح الوحدة: ${profitPerUnit.toStringAsFixed(2)} ج.م'),
                        const SizedBox(width: 8),
                        if (totalSold > 0)
                          Text(
                            '(بيع: ${totalSold.toStringAsFixed(0)})',
                            style: const TextStyle(color: Colors.grey),
                          ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${totalProfit.toStringAsFixed(0)} ج.م',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: totalProfit >= 0 ? Colors.green : Colors.red,
                          ),
                        ),
                        const Text(
                          'ربح إجمالي',
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            // Progress bar for margin
                            Row(
                              children: [
                                const Text('الهامش: '),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: (marginPercentage / 100).clamp(0.0, 1.0),
                                      backgroundColor: Colors.grey.shade200,
                                      valueColor: AlwaysStoppedAnimation<Color>(marginColor),
                                      minHeight: 10,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${marginPercentage.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: marginColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildDetailRow('سعر التكلفة', '${costPrice.toStringAsFixed(2)} ج.م'),
                            _buildDetailRow('سعر البيع', '${salePrice.toStringAsFixed(2)} ج.م'),
                            _buildDetailRow('ربح الوحدة', '${profitPerUnit.toStringAsFixed(2)} ج.م', color: Colors.green),
                            const Divider(),
                            _buildDetailRow('الكمية المباعة', '${totalSold.toStringAsFixed(0)}'),
                            _buildDetailRow('إجمالي الإيرادات', '${((product['totalRevenue'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)} ج.م'),
                            _buildDetailRow('إجمالي التكلفة', '${((product['totalCost'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)} ج.م'),
                            _buildDetailRow(
                              'إجمالي الربح',
                              '${totalProfit.toStringAsFixed(2)} ج.م',
                              color: totalProfit >= 0 ? Colors.green : Colors.red,
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
