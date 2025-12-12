import 'package:flutter/material.dart';

class PurchaseFormFields extends StatelessWidget {
  final TextEditingController supplierController;
  final TextEditingController notesController;
  final TextEditingController discountController;
  final TextEditingController paidAmountController;
  final DateTime selectedDate;
  final String paymentType;
  final Function(DateTime) onDateSelected;
  final Function(String?) onPaymentTypeChanged;
  final bool isReturn;
  final int? selectedPurchaseId;
  final Function(int?)? onPurchaseSelected;
  final List<DropdownMenuItem<int>>? purchaseItems;
  final bool isLoadingPurchase;

  const PurchaseFormFields({
    Key? key,
    required this.supplierController,
    required this.notesController,
    required this.discountController,
    required this.paidAmountController,
    required this.selectedDate,
    required this.paymentType,
    required this.onDateSelected,
    required this.onPaymentTypeChanged,
    this.isReturn = false,
    this.selectedPurchaseId,
    this.onPurchaseSelected,
    this.purchaseItems,
    this.isLoadingPurchase = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isReturn) _buildPurchaseSelector(),
        if (!isReturn)
          TextFormField(
            controller: supplierController,
            decoration: const InputDecoration(
              labelText: 'اسم المورد',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'الرجاء إدخال اسم المورد';
              }
              return null;
            },
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: TextEditingController(
                  text: '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                ),
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'التاريخ',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    onDateSelected(date);
                  }
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: paymentType,
                decoration: const InputDecoration(
                  labelText: 'طريقة الدفع',
                  prefixIcon: Icon(Icons.payment),
                ),
                items: const [
                  DropdownMenuItem(value: 'Cash', child: Text('نقدي')),
                  DropdownMenuItem(value: 'Credit', child: Text('آجل')),
                  DropdownMenuItem(value: 'Partial', child: Text('دفع جزئي')),
                ],
                onChanged: onPaymentTypeChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: notesController,
          decoration: const InputDecoration(
            labelText: 'ملاحظات',
            prefixIcon: Icon(Icons.note_outlined),
          ),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildPurchaseSelector() {
    if (purchaseItems == null || onPurchaseSelected == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'اختر فاتورة الشراء',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          value: selectedPurchaseId,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          hint: const Text('اختر فاتورة الشراء'),
          items: purchaseItems,
          onChanged: onPurchaseSelected,
          validator: (value) {
            if (value == null) {
              return 'الرجاء اختيار فاتورة شراء';
            }
            return null;
          },
        ),
        if (isLoadingPurchase)
          const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: LinearProgressIndicator(),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
