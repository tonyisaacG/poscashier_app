import 'package:flutter/material.dart';
import '../../../../models/purchase.dart';

class PurchaseItemsCard extends StatelessWidget {
  final Purchase purchase;

  const PurchaseItemsCard({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.inventory_2, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'المنتجات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            if (purchase.items.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('لا توجد منتجات'),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: purchase.items.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final item = purchase.items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: purchase.isReturn
                          ? Colors.deepOrange.shade100
                          : Colors.blue.shade100,
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: purchase.isReturn
                              ? Colors.deepOrange
                              : Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      item.productName ?? 'منتج #${item.productId}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.productBarcode != null)
                          Text('الباركود: ${item.productBarcode}'),
                        Text(
                          '${item.quantity} × ${item.price.toStringAsFixed(2)} ج.م',
                        ),
                      ],
                    ),
                    trailing: Text(
                      '${item.total.toStringAsFixed(2)} ج.م',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: purchase.isReturn ? Colors.deepOrange : Colors.blue,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
