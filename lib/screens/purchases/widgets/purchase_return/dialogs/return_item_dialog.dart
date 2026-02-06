import 'package:flutter/material.dart';
import '../../../../../models/purchase.dart';

class ReturnItemDialog extends StatefulWidget {
  final PurchaseDetail originalItem;
  final double maxQuantity;
  final Function(PurchaseDetail) onAdd;

  const ReturnItemDialog({
    Key? key,
    required this.originalItem,
    required this.maxQuantity,
    required this.onAdd,
  }) : super(key: key);

  @override
  State<ReturnItemDialog> createState() => _ReturnItemDialogState();
}

class _ReturnItemDialogState extends State<ReturnItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _quantityController.text = '1';
    _priceController.text = widget.originalItem.price.toStringAsFixed(2);
    _notesController.text = widget.originalItem.notes ?? '';
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('إرجاع منتج'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('المنتج: ${widget.originalItem.productName ?? ''}'),
              const SizedBox(height: 16),
              Text('الكمية الأصلية: ${widget.originalItem.quantity}'),
              Text('الكمية المتاحة للإرجاع: ${widget.maxQuantity}'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'الكمية',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال الكمية';
                  }
                  final quantity = double.tryParse(value);
                  if (quantity == null || quantity <= 0) {
                    return 'يجب أن تكون الكمية أكبر من صفر';
                  }
                  if (quantity > widget.maxQuantity) {
                    return 'تجاوزت الكمية المتاحة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'سعر الوحدة',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال السعر';
                  }
                  final price = double.tryParse(value);
                  if (price == null || price <= 0) {
                    return 'يجب أن يكون السعر أكبر من صفر';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final returnItem = PurchaseDetail(
                id: widget.originalItem.id,
                productId: widget.originalItem.productId,
                productName: widget.originalItem.productName,
                productBarcode: widget.originalItem.productBarcode,
                quantity: double.parse(_quantityController.text),
                price: double.parse(_priceController.text),
                notes: _notesController.text.isNotEmpty ? _notesController.text : null,
              );
              widget.onAdd(returnItem);
              Navigator.pop(context);
            }
          },
          child: const Text('إضافة'),
        ),
      ],
    );
  }
}
