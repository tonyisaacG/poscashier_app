import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/providers/report_provider.dart';

class StockValuationScreen extends StatelessWidget {
  const StockValuationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تقييم المخزون'),
        backgroundColor: Colors.blue,
      ),
      body: Consumer<ReportProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Text('حدث خطأ: ${provider.error}'),
            );
          }

          final valuation = provider.stockValuation;
          final items = provider.stockLevels;
          
          if (valuation == null && items.isEmpty) {
            return const Center(child: Text('لا توجد بيانات متاحة'));
          }

          final totalValue = valuation?['totalStockValue'] ?? 0.0;
          final totalItems = valuation?['totalItems'] ?? 0;
          final potentialProfit = valuation?['potentialProfit'] ?? 0.0;

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('إجمالي قيمة المخزون', style: TextStyle(fontSize: 18)),
                      Text(
                        '${(totalValue as num).toStringAsFixed(2)} ر.س',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      const SizedBox(height: 8),
                      Text('إجمالي الكمية: $totalItems'),
                      const SizedBox(height: 4),
                      Text('الربح المتوقع: ${(potentialProfit as num).toStringAsFixed(2)} ر.س', style: const TextStyle(color: Colors.blue)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final quantity = (item['Quantity'] as num).toDouble();
                    final costPrice = (item['CostPrice'] as num).toDouble();
                    final value = (item['TotalValue'] as num).toDouble();
                    
                    return ListTile(
                      title: Text(item['Name']?.toString() ?? ''),
                      subtitle: Text('$quantity × ${costPrice.toStringAsFixed(2)} ر.س'),
                      trailing: Text('${value.toStringAsFixed(2)} ر.س'),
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
}
