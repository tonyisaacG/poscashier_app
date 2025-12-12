import 'package:flutter/material.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:pos_cashier/widgets/common/quantity_selector.dart';

class SaleItemsList extends StatelessWidget {
  final List<SaleDetail> items;
  final Function(int index, double newQuantity) onQuantityChanged;
  final Function(int index) onItemRemoved;

  const SaleItemsList({
    super.key,
    required this.items,
    required this.onQuantityChanged,
    required this.onItemRemoved,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: Text('لا توجد عناصر مضافة')),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final total = (item.quantity * (item.price ?? 0));

        return Card(
          margin: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(
              children: [
                // Product Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName ?? 'منتج غير معروف',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.price?.toStringAsFixed(2) ?? '0.00'} ج.م',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Quantity Selector
                QuantitySelector(
                  quantity: item.quantity,
                  minQuantity: 1,
                  maxQuantity: 999,
                  onChanged: (newQuantity) =>
                      onQuantityChanged(index, newQuantity),
                ),

                // Total Price
                SizedBox(
                  width: 80,
                  child: Text(
                    '${total.toStringAsFixed(2)} ج.م',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                // Remove Button
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => onItemRemoved(index),
                  tooltip: 'حذف',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
