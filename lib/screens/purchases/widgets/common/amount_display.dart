import 'package:flutter/material.dart';

class AmountDisplay extends StatelessWidget {
  final double amount;
  final String? label;
  final TextStyle? amountStyle;
  final TextStyle? labelStyle;
  final bool showCurrency;
  final String currencySymbol;

  const AmountDisplay({
    super.key,
    required this.amount,
    this.label,
    this.amountStyle,
    this.labelStyle,
    this.showCurrency = true,
    this.currencySymbol = 'ج.م',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultAmountStyle = theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ) ??
        const TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
    final defaultLabelStyle = theme.textTheme.bodySmall?.copyWith(
          color: theme.hintColor,
        ) ??
        TextStyle(color: Colors.grey[600], fontSize: 12);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Text(
            label!,
            style: labelStyle ?? defaultLabelStyle,
          ),
        const SizedBox(height: 2),
        Text(
          '${amount.toStringAsFixed(2)}${showCurrency ? ' $currencySymbol' : ''}',
          style: amountStyle ?? defaultAmountStyle,
        ),
      ],
    );
  }
}
