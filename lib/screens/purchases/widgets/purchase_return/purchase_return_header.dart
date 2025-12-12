import 'package:flutter/material.dart';

class PurchaseReturnHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color? iconColor;

  const PurchaseReturnHeader({
    Key? key,
    required this.title,
    required this.icon,
    this.iconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor ?? Theme.of(context).primaryColor, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
