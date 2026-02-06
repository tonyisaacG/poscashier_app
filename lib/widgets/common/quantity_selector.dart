import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class QuantitySelector extends StatefulWidget {
  final double quantity;
  final double minQuantity;
  final double maxQuantity;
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
  State<QuantitySelector> createState() => _QuantitySelectorState();
}

class _QuantitySelectorState extends State<QuantitySelector> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatQuantity(widget.quantity));
  }

  @override
  void didUpdateWidget(QuantitySelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quantity != widget.quantity) {
      // Update controller only if the difference is not just formatting
      if (double.tryParse(_controller.text) != widget.quantity) {
        _controller.text = _formatQuantity(widget.quantity);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatQuantity(double q) {
    if (q == q.toInt()) {
      return q.toInt().toString();
    }
    return q.toString();
  }

  void _onChanged(String value) {
    final newQty = double.tryParse(value);
    if (newQty != null) {
      if (newQty >= widget.minQuantity && newQty <= widget.maxQuantity) {
        widget.onChanged(newQty);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: widget.showBorder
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
            onPressed: widget.quantity > widget.minQuantity
                ? () {
                    final newVal = widget.quantity - 1;
                    widget.onChanged(newVal < widget.minQuantity ? widget.minQuantity : newVal);
                  }
                : null,
            theme: theme,
          ),

          // Quantity text field
          Container(
            width: widget.dense ? 50 : 70,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            child: TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: widget.textSize,
                fontWeight: FontWeight.bold,
              ),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
                border: InputBorder.none,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              onChanged: _onChanged,
              onSubmitted: (value) {
                if (value.isEmpty) {
                  _controller.text = _formatQuantity(widget.quantity);
                }
              },
            ),
          ),

          // Increase Button
          _buildButton(
            icon: Icons.add,
            onPressed: widget.quantity < widget.maxQuantity
                ? () {
                    final newVal = widget.quantity + 1;
                    widget.onChanged(newVal > widget.maxQuantity ? widget.maxQuantity : newVal);
                  }
                : null,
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
          width: widget.buttonSize,
          height: widget.buttonSize,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: widget.iconSize,
            color: onPressed != null ? theme.primaryColor : theme.disabledColor,
          ),
        ),
      ),
    );
  }
}
