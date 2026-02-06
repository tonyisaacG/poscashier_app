import 'package:flutter/material.dart';

class SaleSummary extends StatelessWidget {
  final double subtotal;
  final double tax;
  final double total;
  final Function(double) onTaxChanged;
  final bool showTaxField;

  const SaleSummary({
    super.key,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.onTaxChanged,
    this.showTaxField = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Subtotal
            _buildSummaryRow(
              context,
              label: 'المجموع الفرعي',
              value: subtotal,
              textStyle: textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            
            // Tax
            if (showTaxField) ...[
              _buildEditableRow(
                context,
                label: 'الضريبة',
                value: tax,
                onChanged: onTaxChanged,
              ),
              const SizedBox(height: 8),
            ],
            
            // Divider
            const Divider(height: 1, thickness: 1),
            const SizedBox(height: 8),
            
            // Total
            _buildSummaryRow(
              context,
              label: 'الإجمالي',
              value: total,
              textStyle: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
              ),
              valueStyle: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSummaryRow(
    BuildContext context, {
    required String label,
    required double value,
    TextStyle? textStyle,
    TextStyle? valueStyle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: textStyle ?? Theme.of(context).textTheme.bodyLarge,
        ),
        Text(
          '${value.toStringAsFixed(2)} ج.م',
          style: valueStyle ?? Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
  
  Widget _buildEditableRow(
    BuildContext context, {
    required String label,
    required double value,
    required Function(double) onChanged,
    double maxValue = double.infinity,
  }) {
    final textController = TextEditingController(text: value.toStringAsFixed(2));
    
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        Expanded(
          flex: 3,
          child: TextFormField(
            controller: textController,
            textAlign: TextAlign.end,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Colors.grey.shade400),
              ),
              suffix: const Text('ج.م'),
            ),
            onChanged: (value) {
              final newValue = double.tryParse(value) ?? 0;
              if (newValue >= 0 && newValue <= maxValue) {
                onChanged(newValue);
              } else if (newValue > maxValue) {
                // Reset to max value if exceeded
                textController.text = maxValue.toStringAsFixed(2);
                onChanged(maxValue);
              }
            },
            onEditingComplete: () {
              // Ensure the value is properly formatted when done editing
              final currentValue = double.tryParse(textController.text) ?? 0;
              textController.text = currentValue.toStringAsFixed(2);
              onChanged(currentValue);
            },
          ),
        ),
      ],
    );
  }
}
