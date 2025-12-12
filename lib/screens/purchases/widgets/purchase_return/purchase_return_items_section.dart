import 'package:flutter/material.dart';
import '../../../../../models/purchase.dart';
import '../purchase_form/purchase_items_list.dart';

class PurchaseReturnItemsSection extends StatelessWidget {
  final List<PurchaseDetail> returnItems;
  final Purchase? selectedPurchase;
  final VoidCallback onAddReturnItem;
  final Function(int) onRemoveItem;
  final Function(int, PurchaseDetail) onEditItem;

  const PurchaseReturnItemsSection({
    super.key,
    required this.returnItems,
    required this.selectedPurchase,
    required this.onAddReturnItem,
    required this.onRemoveItem,
    required this.onEditItem,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PurchaseItemsList(
          items: returnItems,
          isReturn: true,
          onRemoveItem: onRemoveItem,
          onEditItem: onEditItem,
          onAddItem: () => onAddReturnItem(),
          canAddItems: selectedPurchase != null,
        ),
      ],
    );
  }
}
