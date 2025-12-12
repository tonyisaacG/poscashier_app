import 'package:flutter/material.dart';

class PurchaseFormHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;

  const PurchaseFormHeader({
    Key? key,
    required this.title,
    required this.icon,
    this.iconColor = Colors.blue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 28),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
