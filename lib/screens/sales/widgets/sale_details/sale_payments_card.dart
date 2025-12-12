import 'package:flutter/material.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:pos_cashier/screens/sales/widgets/common/amount_display.dart';
import 'package:intl/intl.dart';

class SalePaymentsCard extends StatelessWidget {
  final Sale sale;
  final bool isLoading;
  final VoidCallback onAddPayment;

  const SalePaymentsCard({
    super.key,
    required this.sale,
    required this.isLoading,
    required this.onAddPayment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPaid = (sale.remainingAmount ?? 0) <= 0;
    final paidAmount = (sale.totalAmount ?? 0) - (sale.remainingAmount ?? 0);
    final dateFormat = DateFormat('yyyy/MM/dd hh:mm a');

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
                const Icon(Icons.payment_outlined, size: 20),
                const SizedBox(width: 8),
                Text(
                  'المدفوعات',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (!isPaid && !sale.isReturn)
                  TextButton.icon(
                    onPressed: onAddPayment,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('إضافة دفعة'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Divider
          const Divider(height: 1, thickness: 1),

          // Loading State
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          // Empty State
          else if (sale.payments?.isEmpty ?? true)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: Text('لا توجد مدفوعات')),
            )
          // Payments List
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sale.payments!.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (context, index) {
                final payment = sale.payments![index];
                return _buildPaymentRow(context, payment, dateFormat);
              },
            ),

          // Payment Summary
          if (!sale.isReturn) ...[
            const Divider(height: 1, thickness: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildSummaryRow(
                    'المجموع',
                    sale.totalAmount ?? 0,
                    theme: theme,
                  ),
                  const SizedBox(height: 8),
                  _buildSummaryRow(
                    'المدفوع',
                    paidAmount,
                    theme: theme,
                    isPaid: isPaid,
                  ),
                  const SizedBox(height: 8),
                  _buildSummaryRow(
                    'المتبقي',
                    sale.remainingAmount ?? 0,
                    theme: theme,
                    isRemaining: true,
                    isPaid: isPaid,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentRow(
    BuildContext context,
    SalePayment payment,
    DateFormat dateFormat,
  ) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          _getPaymentMethodIcon(payment.paymentMethod),
          color: Theme.of(context).primaryColor,
        ),
      ),
      title: Text(
        '${payment.amount?.toStringAsFixed(2) ?? '0.00'} ج.م',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        dateFormat.format(payment.date ?? DateTime.now()),
        style: theme.textTheme.bodySmall,
      ),
      trailing: _buildPaymentMethodChip(payment.paymentMethod ?? ''),
      onTap: () {
        // TODO: Show payment details or edit dialog
      },
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    required ThemeData theme,
    bool isPaid = false,
    bool isRemaining = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isRemaining ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          '${amount.toStringAsFixed(2)} ج.م',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isRemaining ? FontWeight.bold : FontWeight.normal,
            color: isRemaining
                ? isPaid
                    ? Colors.green
                    : Colors.red
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodChip(String method) {
    final (String label, Color color) = _getPaymentMethodInfo(method);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  IconData _getPaymentMethodIcon(String? method) {
    switch (method?.toLowerCase()) {
      case 'cash':
        return Icons.money;
      case 'credit_card':
        return Icons.credit_card;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'check':
        return Icons.receipt;
      default:
        return Icons.payment;
    }
  }

  (String, Color) _getPaymentMethodInfo(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return ('نقدي', Colors.green);
      case 'credit_card':
        return ('بطاقة ائتمان', Colors.blue);
      case 'bank_transfer':
        return ('تحويل بنكي', Colors.purple);
      case 'check':
        return ('شيك', Colors.orange);
      default:
        return (method, Colors.grey);
    }
  }
}
