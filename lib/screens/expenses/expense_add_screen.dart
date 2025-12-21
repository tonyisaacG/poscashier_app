import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/expense.dart';
import '../../providers/expense_provider.dart';
import '../../constants/expense_categories.dart';

class ExpenseAddScreen extends StatefulWidget {
  final Expense? expense;
  ExpenseAddScreen({this.expense});

  @override
  _ExpenseAddScreenState createState() => _ExpenseAddScreenState();
}

class _ExpenseAddScreenState extends State<ExpenseAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _customTypeController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  String? _selectedType;
  bool _useCustomType = false;

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      // Check if the expense type is in predefined categories
      if (ExpenseCategories.categories.contains(widget.expense!.type)) {
        _selectedType = widget.expense!.type;
        _useCustomType = false;
      } else {
        _customTypeController.text = widget.expense!.type;
        _useCustomType = true;
      }
      _amountController.text = widget.expense!.amount.toString();
      _notesController.text = widget.expense!.notes ?? '';
      _selectedDate = widget.expense!.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    _customTypeController.dispose();
    super.dispose();
  }

  String get _expenseType {
    if (_useCustomType) {
      return _customTypeController.text.trim();
    }
    return _selectedType ?? '';
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Validate type selection
    if (_expenseType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار أو إدخال نوع المصروف')),
      );
      return;
    }
    
    setState(() => _isLoading = true);

    final provider = Provider.of<ExpenseProvider>(context, listen: false);

    final expense = Expense(
      id: widget.expense?.id,
      type: _expenseType,
      amount: double.parse(_amountController.text.trim()),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      date: _selectedDate,
    );

    bool success;
    if (widget.expense == null) {
      success = await provider.createExpense(expense) != null;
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.expense == null ? 'إضافة مصروف' : 'تعديل مصروف'),
          backgroundColor: Colors.red[700],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Selection Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تصنيف المصروف',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Toggle between dropdown and custom input
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<bool>(
                                title: const Text('تصنيف محدد'),
                                value: false,
                                groupValue: _useCustomType,
                                onChanged: (value) {
                                  setState(() => _useCustomType = value!);
                                },
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<bool>(
                                title: const Text('تصنيف مخصص'),
                                value: true,
                                groupValue: _useCustomType,
                                onChanged: (value) {
                                  setState(() => _useCustomType = value!);
                                },
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (!_useCustomType)
                          DropdownButtonFormField<String>(
                            value: _selectedType,
                            decoration: InputDecoration(
                              labelText: 'اختر التصنيف',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              prefixIcon: _selectedType != null
                                  ? Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Text(
                                        ExpenseCategories.getEmoji(_selectedType!),
                                        style: const TextStyle(fontSize: 20),
                                      ),
                                    )
                                  : const Icon(Icons.category),
                            ),
                            items: ExpenseCategories.categories
                                .map((type) => DropdownMenuItem(
                                      value: type,
                                      child: Row(
                                        children: [
                                          Text(
                                            ExpenseCategories.getEmoji(type),
                                            style: const TextStyle(fontSize: 18),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(type),
                                        ],
                                      ),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() => _selectedType = value);
                            },
                            validator: (value) {
                              if (!_useCustomType && value == null) {
                                return 'الرجاء اختيار التصنيف';
                              }
                              return null;
                            },
                          )
                        else
                          TextFormField(
                            controller: _customTypeController,
                            decoration: InputDecoration(
                              labelText: 'أدخل تصنيف مخصص',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              prefixIcon: const Icon(Icons.edit),
                            ),
                            validator: (value) {
                              if (_useCustomType && (value == null || value.isEmpty)) {
                                return 'الرجاء إدخال التصنيف';
                              }
                              return null;
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Amount Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextFormField(
                      controller: _amountController,
                      decoration: InputDecoration(
                        labelText: 'المبلغ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.attach_money),
                        suffixText: 'ج.م',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'الرجاء إدخال المبلغ';
                        }
                        if (double.tryParse(v) == null) {
                          return 'الرجاء إدخال رقم صحيح';
                        }
                        return null;
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Date Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.grey),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'التاريخ',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.edit_calendar),
                          label: const Text('تغيير'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[200],
                            foregroundColor: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Notes Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        labelText: 'ملاحظات (اختياري)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.note),
                      ),
                      maxLines: 3,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveExpense,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(widget.expense == null ? Icons.add : Icons.save),
                    label: Text(
                      widget.expense == null ? 'إضافة المصروف' : 'تحديث المصروف',
                      style: const TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
