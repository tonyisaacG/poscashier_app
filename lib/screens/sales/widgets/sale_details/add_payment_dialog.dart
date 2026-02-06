import 'package:flutter/material.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/providers/sale_provider.dart';

class AddPaymentDialog extends StatefulWidget {
  final Sale sale;

  const AddPaymentDialog({
    super.key,
    required this.sale,
  });

  @override
  State<AddPaymentDialog> createState() => _AddPaymentDialogState();
}

class _AddPaymentDialogState extends State<AddPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedPaymentMethod = 'cash';
  DateTime _paymentDate = DateTime.now();
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _paymentMethods = [
    {'value': 'cash', 'label': 'نقدي', 'icon': Icons.money_off_csred},
    {
      'value': 'credit_card',
      'label': 'بطاقة ائتمان',
      'icon': Icons.credit_card
    },
    {
      'value': 'bank_transfer',
      'label': 'تحويل بنكي',
      'icon': Icons.account_balance
    },
    {'value': 'check', 'label': 'شيك', 'icon': Icons.receipt},
  ];

  @override
  void initState() {
    super.initState();
    // Set initial amount to remaining balance
    _amountController.text =
        (widget.sale.remainingAmount ?? 0).toStringAsFixed(2);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _paymentDate) {
      setState(() {
        _paymentDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final amount = double.tryParse(_amountController.text) ?? 0;

      if (amount <= 0) {
        throw Exception('يجب إدخال مبلغ صحيح');
      }

      if (amount > (widget.sale.remainingAmount ?? 0)) {
        throw Exception('المبلغ المدخل أكبر من المتبقي');
      }

      final payment = SalePayment(
        id: null,
        saleId: widget.sale.id!,
        amount: amount,
        paymentMethod: _selectedPaymentMethod,
        date: _paymentDate,
        notes: _notesController.text.trim(),
        createdAt: DateTime.now(),
      );

      final success =
          await context.read<SaleProvider>().addSalePayment(payment);

      if (mounted) {
        if (success) {
          Navigator.of(context).pop(true); // Return true to indicate success
        } else {
          throw Exception('فشل إضافة الدفع. يرجى المحاولة مرة أخرى');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remainingAmount = widget.sale.remainingAmount ?? 0;

    return AlertDialog(
      title: const Text('إضافة دفعة'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Remaining Amount
              Card(
                margin: EdgeInsets.zero,
                color: theme.colorScheme.surfaceVariant,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('المتبقي:', style: TextStyle(fontSize: 16)),
                      Text(
                        '${remainingAmount.toStringAsFixed(2)} ج.م',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Amount
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال المبلغ';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'يجب أن يكون المبلغ أكبر من الصفر';
                  }
                  if (amount > remainingAmount) {
                    return 'المبلغ أكبر من المتبقي';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Payment Method
              DropdownButtonFormField<String>(
                value: _selectedPaymentMethod,
                decoration: const InputDecoration(
                  labelText: 'طريقة الدفع',
                  prefixIcon: Icon(Icons.payment),
                  border: OutlineInputBorder(),
                ),
                items: _paymentMethods.map((method) {
                  return DropdownMenuItem<String>(
                    value: method['value'],
                    child: Row(
                      children: [
                        Icon(method['icon'], size: 20),
                        const SizedBox(width: 8),
                        Text(method['label']),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedPaymentMethod = value;
                    });
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء اختيار طريقة الدفع';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Payment Date
              TextFormField(
                readOnly: true,
                controller: TextEditingController(
                  text:
                      '${_paymentDate.year}/${_paymentDate.month}/${_paymentDate.day}',
                ),
                decoration: InputDecoration(
                  labelText: 'تاريخ الدفع',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.edit_calendar),
                    onPressed: () => _selectDate(context),
                  ),
                ),
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  prefixIcon: Icon(Icons.note_add),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('حفظ'),
        ),
      ],
    );
  }
}
