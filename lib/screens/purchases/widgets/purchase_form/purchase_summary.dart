import 'package:flutter/material.dart';
import '../../../../../utils/format_utils.dart';

class PurchaseSummary extends StatelessWidget {
  final double subtotal;
  final double discount;
  final double total;
  final double paidAmount;
  final double remaining;
  final bool isReturn;
  final TextEditingController discountController;
  final TextEditingController paidAmountController;
  final Function(String) onDiscountChanged;
  final Function(String) onPaidAmountChanged;
  final VoidCallback? onSubmit;
  final bool isSubmitting;
  final bool showPayButton;

  const PurchaseSummary({
    Key? key,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.paidAmount,
    required this.remaining,
    required this.isReturn,
    required this.discountController,
    required this.paidAmountController,
    required this.onDiscountChanged,
    required this.onPaidAmountChanged,
    this.onSubmit,
    this.isSubmitting = false,
    this.showPayButton = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'الملخص المالي',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildSummaryRow('المجموع', FormatUtils.formatCurrency(subtotal)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: discountController,
                    decoration: const InputDecoration(
                      labelText: 'الخصم',
                      prefixIcon: Icon(Icons.discount_outlined),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: onDiscountChanged,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    FormatUtils.formatCurrency(discount),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildSummaryRow(
              'الإجمالي',
              FormatUtils.formatCurrency(total),
              isTotal: true,
            ),
            const SizedBox(height: 8),
            if (showPayButton) ...[
              TextFormField(
                controller: paidAmountController,
                decoration: InputDecoration(
                  labelText: isReturn ? 'المبلغ المسترد' : 'المبلغ المدفوع',
                  prefixIcon: const Icon(Icons.payment),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: onPaidAmountChanged,
              ),
              const SizedBox(height: 8),
              _buildSummaryRow(
                isReturn ? 'المتبقي للعميل' : 'المتبقي',
                FormatUtils.formatCurrency(remaining),
                valueColor: remaining > 0 ? Colors.red : Colors.green,
              ),
              const SizedBox(height: 16),
              if (onSubmit != null)
                ElevatedButton(
                  onPressed: isSubmitting ? null : onSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: isReturn ? Colors.orange : Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(isReturn ? 'تسجيل المرتجع' : 'حفظ الفاتورة'),
                ),
            ] else
              _buildSummaryRow(
                isReturn ? 'المبلغ المسترد' : 'المبلغ المدفوع',
                FormatUtils.formatCurrency(paidAmount),
                valueColor: Colors.green,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isTotal = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.blue : null,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: valueColor ?? (isTotal ? Colors.blue : null),
            ),
          ),
        ],
      ),
    );
  }

  // Removed local _formatCurrency in favor of FormatUtils.formatCurrency
}
