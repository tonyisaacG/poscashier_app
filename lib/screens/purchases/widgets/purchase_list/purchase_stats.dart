import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/purchase_provider.dart';

class PurchaseStats extends StatelessWidget {
  final bool isReturnsTab;

  const PurchaseStats({
    super.key,
    required this.isReturnsTab,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<PurchaseProvider>(
      builder: (context, purchaseProvider, _) {
        final stats = isReturnsTab
            ? purchaseProvider.returnStats
            : purchaseProvider.purchaseStats;

        if (stats == null) {
          return const SizedBox.shrink();
        }

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  'إجمالي الفواتير',
                  '${stats.totalCount}',
                  Icons.shopping_cart,
                  Colors.blue,
                ),
                _buildStatItem(
                  context,
                  'الإجمالي',
                  '${stats.totalAmount.toStringAsFixed(2)} ج.م',
                  Icons.attach_money,
                  Colors.green,
                ),
                _buildStatItem(
                  context,
                  'المتبقي',
                  '${stats.remainingAmount.toStringAsFixed(2)} ج.م',
                  Icons.credit_card,
                  Colors.orange,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
