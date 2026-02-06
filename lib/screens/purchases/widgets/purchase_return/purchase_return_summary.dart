import 'package:flutter/material.dart';

class PurchaseReturnSummary extends StatelessWidget {
  final double subtotal;
  final double discount;
  final double total;
  final double paidAmount;
  final double remaining;
  final TextEditingController discountController;
  final TextEditingController paidAmountController;
  final Function(String) onDiscountChanged;
  final Function(String) onPaidAmountChanged;
  final bool isSubmitting;
  final bool showPayButton;
  final VoidCallback onSubmit;

  const PurchaseReturnSummary({
    Key? key,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.paidAmount,
    required this.remaining,
    required this.discountController,
    required this.paidAmountController,
    required this.onDiscountChanged,
    required this.onPaidAmountChanged,
    required this.isSubmitting,
    required this.showPayButton,
    required this.onSubmit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Summary Rows
            _buildSummaryRow('المجموع الفرعي', subtotal),
            const SizedBox(height: 8),
            _buildDiscountField(),
            const Divider(height: 24),
            _buildSummaryRow('الإجمالي', total, isTotal: true),
            const SizedBox(height: 8),
            _buildPaidAmountField(),
            if (paidAmount > 0) ...[
              const SizedBox(height: 8),
              _buildSummaryRow('المتبقي', remaining, isRemaining: true),
            ],
            const SizedBox(height: 16),
            if (showPayButton) _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false, bool isRemaining = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 16 : 14,
          ),
        ),
        Text(
          '${amount.toStringAsFixed(2)} ج.م',
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 16 : 14,
            color: isRemaining && amount > 0 ? Colors.red : null,
          ),
        ),
      ],
    );
  }

  Widget _buildDiscountField() {
    return TextFormField(
      controller: discountController,
      decoration: const InputDecoration(
        labelText: 'الخصم',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.discount),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onDiscountChanged,
    );
  }

  Widget _buildPaidAmountField() {
    return TextFormField(
      controller: paidAmountController,
      decoration: const InputDecoration(
        labelText: 'المبلغ المدفوع',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.payment),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onPaidAmountChanged,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : onSubmit,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Colors.blue,
          disabledBackgroundColor: Colors.blue.withOpacity(0.5),
        ),
        child: isSubmitting
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'حفظ الإرجاع',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
      ),
    );
  }
}
