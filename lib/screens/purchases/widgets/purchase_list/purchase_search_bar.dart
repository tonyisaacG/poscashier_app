import 'package:flutter/material.dart';

class PurchaseSearchBar extends StatelessWidget {
  final TextEditingController searchController;
  final bool showCreditOnly;
  final ValueChanged<bool> onCreditOnlyChanged;
  final VoidCallback onFilterPressed;
  final String hintText;

  const PurchaseSearchBar({
    super.key,
    required this.searchController,
    required this.showCreditOnly,
    required this.onCreditOnlyChanged,
    required this.onFilterPressed,
    this.hintText = 'Search purchases...',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: hintText,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Credit only toggle
          Tooltip(
            message: 'Show credit only',
            child: FilterChip(
              label: const Text('Credit Only'),
              selected: showCreditOnly,
              onSelected: onCreditOnlyChanged,
              avatar: Icon(
                Icons.credit_card,
                size: 18,
                color: showCreditOnly ? Colors.white : null,
              ),
            ),
          ),
          // Filter button
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: onFilterPressed,
            tooltip: 'Filter',
          ),
        ],
      ),
    );
  }
}
