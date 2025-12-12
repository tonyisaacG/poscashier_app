import 'package:flutter/material.dart';
import '../../../../models/purchase.dart';

class PurchaseInfoCard extends StatelessWidget {
  final Purchase purchase;

  const PurchaseInfoCard({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    final dateStr = '${purchase.date.day}/${purchase.date.month}/${purchase.date.year}';
    final timeStr = '${purchase.date.hour}:${purchase.date.minute.toString().padLeft(2, '0')}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  purchase.isReturn
                      ? Icons.assignment_return
                      : Icons.shopping_cart,
                  color: purchase.isReturn ? Colors.deepOrange : Colors.blue,
                ),
                const SizedBox(width: 8),
                const Text(
                  'معلومات الفاتورة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow('رقم الفاتورة', '#${purchase.id}'),
            _buildInfoRow('التاريخ', '$dateStr - $timeStr'),
            _buildInfoRow('المورد', purchase.supplierName ?? 'غير محدد'),
            _buildInfoRow(
              'نوع الدفع',
              _getPaymentTypeText(purchase.paymentType.toString().split('.').last),
            ),
            if (purchase.referenceId != null)
              _buildInfoRow('الفاتورة المرجعية', '#${purchase.referenceId}'),
            if (purchase.notes?.isNotEmpty ?? false) _buildNotesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الملاحظات:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(purchase.notes!),
            ],
          ),
        ),
      ],
    );
  }

  String _getPaymentTypeText(String type) {
    switch (type) {
      case 'Cash':
        return 'نقداً';
      case 'Credit':
        return 'آجل';
      case 'BankTransfer':
        return 'تحويل بنكي';
      default:
        return type;
    }
  }
}
