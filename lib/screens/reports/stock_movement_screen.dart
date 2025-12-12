import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/providers/report_provider.dart';
import 'package:pos_cashier/providers/product_provider.dart';
import 'package:pos_cashier/models/product.dart';

class StockMovementScreen extends StatefulWidget {
  final int? initialProductId;
  
  const StockMovementScreen({super.key, this.initialProductId});

  @override
  State<StockMovementScreen> createState() => _StockMovementScreenState();
}

class _StockMovementScreenState extends State<StockMovementScreen> {
  Product? _selectedProduct;
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );
  final _dateFormat = intl.DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    if (widget.initialProductId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadProductAndData(widget.initialProductId!);
      });
    }
  }

  Future<void> _loadProductAndData(int productId) async {
    final products = context.read<ProductProvider>().products;
    final product = products.firstWhere(
      (p) => p.id == productId,
      orElse: () => products.first,
    );
    setState(() => _selectedProduct = product);
    await _loadData();
  }

  Future<void> _loadData() async {
    if (_selectedProduct == null) return;
    await context.read<ReportProvider>().loadStockMovement(
      productId: _selectedProduct!.id!,
      startDate: _dateRange.start,
      endDate: _dateRange.end,
    );
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('حركة المخزون'),
          backgroundColor: Colors.teal,
          actions: [
            IconButton(
              icon: const Icon(Icons.date_range),
              onPressed: _selectDateRange,
            ),
            if (_selectedProduct != null)
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadData,
              ),
          ],
        ),
        body: Column(
          children: [
            // Product Selector
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'اختر المنتج:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Consumer<ProductProvider>(
                      builder: (context, provider, _) {
                        return DropdownButtonFormField<Product>(
                          value: _selectedProduct,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          hint: const Text('اختر منتج'),
                          isExpanded: true,
                          items: provider.products.map((product) {
                            return DropdownMenuItem(
                              value: product,
                              child: Text('${product.name} (${product.barcode})'),
                            );
                          }).toList(),
                          onChanged: (product) {
                            setState(() => _selectedProduct = product);
                            _loadData();
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('الفترة: '),
                        TextButton.icon(
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(
                            '${_dateFormat.format(_dateRange.start)} - ${_dateFormat.format(_dateRange.end)}',
                          ),
                          onPressed: _selectDateRange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Movement List
            Expanded(
              child: _selectedProduct == null
                  ? const Center(
                      child: Text('اختر منتج لعرض حركته'),
                    )
                  : Consumer<ReportProvider>(
                      builder: (context, provider, _) {
                        if (provider.isLoading) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (provider.error != null) {
                          return Center(child: Text('خطأ: ${provider.error}'));
                        }

                        final movements = provider.stockMovement;
                        if (movements.isEmpty) {
                          return const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.inbox, size: 64, color: Colors.grey),
                                SizedBox(height: 16),
                                Text('لا توجد حركة للمنتج في هذه الفترة'),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: movements.length,
                          itemBuilder: (context, index) {
                            final movement = movements[index];
                            final type = movement['type']?.toString() ?? '';
                            final date = movement['date']?.toString() ?? '';
                            final quantity = (movement['quantity'] as num?)?.toDouble() ?? 0;
                            final unitPrice = (movement['unitPrice'] as num?)?.toDouble() ?? 0;
                            final total = (movement['total'] as num?)?.toDouble() ?? 0;
                            final effect = movement['effect']?.toString() ?? '';

                            final isAddition = effect.contains('+');
                            final color = isAddition ? Colors.green : Colors.red;

                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: color.withOpacity(0.1),
                                  child: Icon(
                                    isAddition ? Icons.add : Icons.remove,
                                    color: color,
                                  ),
                                ),
                                title: Text(
                                  type,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('التاريخ: $date'),
                                    Text('الكمية: ${quantity.toStringAsFixed(2)} × ${unitPrice.toStringAsFixed(2)}'),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${total.toStringAsFixed(2)} ج.م',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: color,
                                      ),
                                    ),
                                    Text(
                                      effect,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: color,
                                      ),
                                    ),
                                  ],
                                ),
                                isThreeLine: true,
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
