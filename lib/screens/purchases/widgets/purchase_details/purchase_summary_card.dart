import 'package:flutter/material.dart';
import '../../../../models/purchase.dart';

class PurchaseSummaryCard extends StatelessWidget {
  final Purchase purchase;
  final bool isReturn;
  final VoidCallback onAddPayment;

  const PurchaseSummaryCard({
    super.key,
    required this.purchase,
    required this.isReturn,
    required this.onAddPayment,
  });

  @override
  Widget build(BuildContext context) {
    final paidAmount = purchase.totalAmount - purchase.remainingAmount;
    final progressValue = purchase.totalAmount > 0
        ? (paidAmount / purchase.totalAmount).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calculate, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  'الملخص المالي',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildSummaryRow(
              'المجموع',
              '${purchase.totalAmount.toStringAsFixed(2)} ج.م',
              isTotal: true,
            ),
            if ((purchase.discount) > 0) ...[
              _buildSummaryRow(
                'الخصم',
                '-${purchase.discount.toStringAsFixed(2)} ج.م',
              ),
              _buildSummaryRow(
                'المجموع بعد الخصم',
                '${(purchase.totalAmount + purchase.discount).toStringAsFixed(2)} ج.م',
              ),
            ],
            _buildSummaryRow(
              'المدفوع',
              paidAmount.toStringAsFixed(2) + ' ج.م',
              valueColor: Colors.green,
            ),
            if (purchase.remainingAmount > 0) ...[
              _buildSummaryRow(
                'المتبقي',
                '${purchase.remainingAmount.toStringAsFixed(2)} ج.م',
                valueColor: Colors.red,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progressValue,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  progressValue >= 1 ? Colors.green : Colors.orange,
                ),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              if (!isReturn && !purchase.isPaid)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onAddPayment,
                    icon: const Icon(Icons.payment),
                    label: const Text('إضافة دفعة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
            ] else if (purchase.isPaid) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade100),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'تم السداد بالكامل',
                      style: TextStyle(color: Colors.green),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor, bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : null,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: valueColor ?? (isTotal ? Colors.blue : null),
              fontSize: isTotal ? 16 : null,
            ),
          ),
        ],
      ),
    );
  }
}
