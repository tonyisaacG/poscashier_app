import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../models/purchase.dart';
import '../../../../../providers/product_provider.dart';
import '../../../../../utils/format_utils.dart';

class PurchaseItemsList extends StatelessWidget {
  final List<PurchaseDetail> items;
  final bool isReturn;
  final Function(int) onRemoveItem;
  final Function(int, PurchaseDetail) onEditItem;
  final VoidCallback onAddItem;
  final bool canAddItems;

  const PurchaseItemsList({
    Key? key,
    required this.items,
    required this.isReturn,
    required this.onRemoveItem,
    required this.onEditItem,
    required this.onAddItem,
    this.canAddItems = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isReturn ? 'المنتجات المرتجعة' : 'المنتجات',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (canAddItems)
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, size: 28),
                    onPressed: onAddItem,
                    tooltip: isReturn ? 'إضافة منتج مرتجع' : 'إضافة منتج',
                  ),
              ],
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'لا توجد منتجات مضافة',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Consumer<ProductProvider>(
                  builder: (context, productProvider, _) {
                    final product = productProvider.getProductById(item.productId);
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isReturn ? Colors.orange.shade100 : Colors.blue.shade100,
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: isReturn ? Colors.orange : Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(product?.name ?? 'منتج غير معروف'),
                      subtitle: Text(
                        '${item.quantity} × ${FormatUtils.toDouble(item.price).toStringAsFixed(2)} = ${FormatUtils.formatCurrency(item.total)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => onEditItem(index, item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => onRemoveItem(index),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}
