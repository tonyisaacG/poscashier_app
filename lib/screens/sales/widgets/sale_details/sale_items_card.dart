import 'package:flutter/material.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:pos_cashier/screens/sales/widgets/common/amount_display.dart';

class SaleItemsCard extends StatelessWidget {
  final Sale sale;
  final bool showDivider;

  const SaleItemsCard({
    super.key,
    required this.sale,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.shopping_cart_outlined, size: 20),
                const SizedBox(width: 8),
                Text(
                  'المنتجات (${sale.items?.length ?? 0})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Divider
          if (showDivider) const Divider(height: 1, thickness: 1),

          // Items List
          if (sale.items?.isEmpty ?? true)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: Text('لا توجد منتجات')),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sale.items!.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (context, index) {
                final item = sale.items![index];
                return _buildItemRow(context, item);
              },
            ),

          // Totals
          if ((sale.items?.isNotEmpty ?? false) && showDivider) ...[
            const Divider(height: 1, thickness: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Display discount if any
                  if ((sale.discount ?? 0) > 0) ...[
                    _buildTotalRow(
                      'الخصم',
                      -(sale.discount ?? 0),
                      theme,
                      isDiscount: true,
                    ),
                    const SizedBox(height: 8),
                  ],
                  
                  // Display total amount
                  _buildTotalRow(
                    'الإجمالي',
                    sale.totalAmount ?? 0,
                    theme,
                    isTotal: true,
                  ),
                  
                  // Display payment status
                  if (sale.remainingAmount != null) ...[
                    const SizedBox(height: 4),
                    _buildTotalRow(
                      'المدفوع',
                      (sale.totalAmount ?? 0) - (sale.remainingAmount ?? 0),
                      theme,
                    ),
                    const SizedBox(height: 4),
                    _buildTotalRow(
                      'المتبقي',
                      sale.remainingAmount ?? 0,
                      theme,
                      isRemaining: true,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildItemRow(BuildContext context, SaleDetail item) {
    final theme = Theme.of(context);
    final unitPrice = item.price;
    final quantity = item.quantity;
    final totalPrice = item.total;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName ?? 'منتج غير معروف',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                if (item.productBarcode?.isNotEmpty == true) ...[
                  const SizedBox(height: 2),
                  Text(
                    'باركود: ${item.productBarcode}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  '${quantity.toStringAsFixed(2)} × ${unitPrice.toStringAsFixed(2)} ج.م',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
              ],
            ),
          ),
          
          // Total Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${totalPrice.toStringAsFixed(2)} ج.م',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    double amount,
    ThemeData theme, {
    bool isTotal = false,
    bool isDiscount = false,
    bool isRemaining = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          '${amount >= 0 ? '' : '-'}${amount.abs().toStringAsFixed(2)} ج.م',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isDiscount
                ? Colors.red
                : isRemaining
                    ? Colors.orange
                    : isTotal
                        ? theme.primaryColor
                        : null,
          ),
        ),
      ],
    );
  }
}
