import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/expense.dart';
import '../../providers/expense_provider.dart';

class ExpenseAddScreen extends StatefulWidget {
  final Expense? expense;
  ExpenseAddScreen({this.expense});

  @override
  _ExpenseAddScreenState createState() => _ExpenseAddScreenState();
}

class _ExpenseAddScreenState extends State<ExpenseAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _typeController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      _typeController.text = widget.expense!.type;
      _amountController.text = widget.expense!.amount.toString();
      _notesController.text = widget.expense!.notes ?? '';
      _selectedDate = widget.expense!.date;
    }
  }

  @override
  void dispose() {
    _typeController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final provider = Provider.of<ExpenseProvider>(context, listen: false);

    final expense = Expense(
      id: widget.expense?.id,
      type: _typeController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      date: _selectedDate,
    );

    bool success;
    if (widget.expense == null) {
      success = await (provider.createExpense(expense) != null);
    } else {
      success = await provider.updateExpense(expense);
    }

    setState(() => _isLoading = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'حدث خطأ')),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.expense == null ? 'إضافة مصروف' : 'تعديل مصروف')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _typeController,
                decoration: InputDecoration(labelText: 'النوع'),
                validator: (v) => v!.isEmpty ? 'الرجاء إدخال النوع' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(labelText: 'المبلغ'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'الرجاء إدخال المبلغ' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(labelText: 'ملاحظات (اختياري)'),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Text(
                      'التاريخ: ${_selectedDate.toLocal().toString().split(' ')[0]}'),
                  SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _pickDate,
                    child: Text('اختيار التاريخ'),
                  ),
                ],
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveExpense,
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(widget.expense == null ? 'إضافة' : 'تحديث'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
