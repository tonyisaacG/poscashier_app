import 'package:flutter/material.dart';

class QuantitySelector extends StatelessWidget {
  final double quantity;
  final int minQuantity;
  final int maxQuantity;
  final Function(double) onChanged;
  final bool dense;
  final double buttonSize;
  final double iconSize;
  final double textSize;
  final bool showBorder;

  const QuantitySelector({
    super.key,
    required this.quantity,
    this.minQuantity = 1,
    this.maxQuantity = 999,
    required this.onChanged,
    this.dense = false,
    this.buttonSize = 32,
    this.iconSize = 16,
    this.textSize = 14,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: showBorder
          ? BoxDecoration(
              border: Border.all(color: theme.dividerColor),
              borderRadius: BorderRadius.circular(4),
            )
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrease Button
          _buildButton(
            icon: Icons.remove,
            onPressed:
                quantity > minQuantity ? () => onChanged(quantity - 1) : null,
            theme: theme,
          ),

          // Quantity Display
          Container(
            width: dense ? 32 : 40,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            child: Text(
              quantity.toString(),
              style: TextStyle(
                fontSize: textSize,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Increase Button
          _buildButton(
            icon: Icons.add,
            onPressed:
                quantity < maxQuantity ? () => onChanged(quantity + 1) : null,
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required ThemeData theme,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: buttonSize,
          height: buttonSize,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: iconSize,
            color: onPressed != null ? theme.primaryColor : theme.disabledColor,
          ),
        ),
      ),
    );
  }
}
