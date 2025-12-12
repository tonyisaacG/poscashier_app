import 'package:flutter/material.dart';
import '../../../../models/purchase.dart';

class PurchaseReturnItemsList extends StatelessWidget {
  final List<PurchaseDetail> items;
  final Function(int) onRemoveItem;
  final Function(int, PurchaseDetail) onEditItem;
  final VoidCallback onAddItem;
  final bool canAddItems;

  const PurchaseReturnItemsList({
    Key? key,
    required this.items,
    required this.onRemoveItem,
    required this.onEditItem,
    required this.onAddItem,
    this.canAddItems = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'المنتجات المرتجعة',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                if (canAddItems)
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: onAddItem,
                    tooltip: 'إضافة منتج',
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: Text('لا توجد منتجات مضافة')),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return Dismissible(
                  key: Key('item_${item.productId}_$index'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (direction) async {
                    return await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('تأكيد الحذف'),
                        content: const Text('هل أنت متأكد من حذف هذا المنتج؟'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('إلغاء'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            child: const Text('حذف'),
                          ),
                        ],
                      ),
                    );
                  },
                  onDismissed: (_) => onRemoveItem(index),
                  child: ListTile(
                    title: Text(item.productName ?? 'منتج غير معروف'),
                    subtitle: Text('${item.quantity} × ${item.price} ج.م'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(item.quantity * item.price).toStringAsFixed(2)} ج.م',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () => onEditItem(index, item),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
