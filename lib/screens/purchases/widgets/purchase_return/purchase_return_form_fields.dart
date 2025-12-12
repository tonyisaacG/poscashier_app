import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../models/purchase.dart';
import '../../../../../providers/purchase_provider.dart';
import '../purchase_form/purchase_form_fields.dart';

class PurchaseReturnFormFields extends StatelessWidget {
  final int? selectedPurchaseId;
  final Purchase? selectedPurchase;
  final bool isLoadingPurchase;
  final TextEditingController notesController;
  final TextEditingController discountController;
  final TextEditingController paidAmountController;
  final DateTime selectedDate;
  final String paymentType;
  final Function(int?) onPurchaseSelected;
  final Function(DateTime) onDateSelected;
  final Function(String?) onPaymentTypeChanged;

  const PurchaseReturnFormFields({
    super.key,
    required this.selectedPurchaseId,
    required this.selectedPurchase,
    required this.isLoadingPurchase,
    required this.notesController,
    required this.discountController,
    required this.paidAmountController,
    required this.selectedDate,
    required this.paymentType,
    required this.onPurchaseSelected,
    required this.onDateSelected,
    required this.onPaymentTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final purchaseProvider = context.watch<PurchaseProvider>();
    final purchases = purchaseProvider.purchases;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Purchase Selection
        DropdownButtonFormField<int>(
          value: selectedPurchaseId,
          decoration: const InputDecoration(
            labelText: 'اختر فاتورة الشراء',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('اختر فاتورة الشراء'),
            ),
            ...purchases.map((purchase) {
              return DropdownMenuItem(
                value: purchase.id,
                child: Text(
                  'فاتورة #${purchase.id} - ${purchase.supplierName} - ${purchase.totalAmount.toStringAsFixed(2)}',
                ),
              );
            }).toList(),
          ],
          onChanged: isLoadingPurchase ? null : onPurchaseSelected,
        ),
        if (isLoadingPurchase)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: LinearProgressIndicator(),
          ),
        if (selectedPurchase != null) ...[
          const SizedBox(height: 20),
          PurchaseFormFields(
            supplierController:
                TextEditingController(text: selectedPurchase!.supplierName),
            notesController: notesController,
            discountController: discountController,
            paidAmountController: paidAmountController,
            selectedDate: selectedDate,
            paymentType: paymentType,
            onDateSelected: onDateSelected,
            onPaymentTypeChanged: onPaymentTypeChanged,
          ),
        ],
      ],
    );
  }
}
