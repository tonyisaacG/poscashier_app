import 'package:flutter/material.dart';
import '../../../../models/purchase.dart';

class PaymentsList extends StatelessWidget {
  final List<PurchasePayment> payments;
  final double remainingAmount;
  final bool isReturn;
  final Function(PurchasePayment, int) onDeletePayment;

  const PaymentsList({
    super.key,
    required this.payments,
    required this.remainingAmount,
    required this.isReturn,
    required this.onDeletePayment,
  });

  @override
  Widget build(BuildContext context) {
    final totalPaid = payments.fold(0.0, (sum, p) => sum + p.amount);

    if (isReturn) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'لا توجد دفعات لفاتورة المرتجع',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (payments.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(Icons.payment_outlined,
                      size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد دفعات حتى الآن',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: payments.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              return _buildPaymentItem(payments[index], index);
            },
          ),
        const SizedBox(height: 16),
        _buildPaymentsSummaryCard(totalPaid),
      ],
    );
  }

  Widget _buildPaymentItem(PurchasePayment payment, int index) {
    final date = payment.date;
    final dateStr = '${date.day}/${date.month}/${date.year}';
    final timeStr = '${date.hour}:${date.minute.toString().padLeft(2, '0')}';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Colors.green.shade100,
        child: Text(
          '${index + 1}',
          style: const TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        '${payment.amount.toStringAsFixed(2)} ج.م',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$dateStr - $timeStr'),
          Text('الطريقة: ${_getPaymentMethodText(payment.paymentMethod)}'),
          if (payment.notes?.isNotEmpty ?? false)
            Text(
              'ملاحظة: ${payment.notes}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline, color: Colors.red),
        onPressed: () => onDeletePayment(payment, index),
      ),
    );
  }

  Widget _buildPaymentsSummaryCard(double totalPaid) {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'إجمالي الدفعات:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${totalPaid.toStringAsFixed(2)} ج.م',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('عدد الدفعات:'),
                Text(
                  '${payments.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('المتبقي:'),
                Text(
                  '${remainingAmount.toStringAsFixed(2)} ج.م',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getPaymentMethodText(String method) {
    switch (method) {
      case 'Cash':
        return 'نقدي';
      case 'Card':
        return 'بطاقة';
      case 'Transfer':
        return 'تحويل';
      default:
        return method;
    }
  }
}
