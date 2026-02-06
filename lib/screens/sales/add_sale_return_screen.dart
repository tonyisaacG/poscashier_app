// lib/screens/sales/add_sale_return_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:pos_cashier/providers/sale_provider.dart';

class AddSaleReturnScreen extends StatefulWidget {
  const AddSaleReturnScreen({super.key});

  @override
  State<AddSaleReturnScreen> createState() => _AddSaleReturnScreenState();
}

class _AddSaleReturnScreenState extends State<AddSaleReturnScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _paidAmountController = TextEditingController(text: '0');

  int? _selectedSaleId;
  Sale? _selectedSale;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  bool _isLoadingSale = false;
  
  final List<SaleDetail> _returnItems = [];
  Map<int, double> _returnableQuantities = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SaleProvider>().loadSales();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _discountController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }

  double get _subtotal => _returnItems.fold(0, (sum, item) => sum + (item.quantity * item.price));
  double get _discount => double.tryParse(_discountController.text) ?? 0;
  double get _total => _subtotal - _discount;
  double get _paidAmount => double.tryParse(_paidAmountController.text) ?? 0;
  double get _remaining => _total - _paidAmount;

  Future<void> _loadSaleDetails(int saleId) async {
    setState(() => _isLoadingSale = true);

    try {
      final saleProvider = context.read<SaleProvider>();

      // Check if sale can have more returns
      final canReturn = await saleProvider.canCreateReturnForSale(saleId);
      if (!canReturn) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('هذه الفاتورة تم إرجاع جميع منتجاتها بالكامل'),
              backgroundColor: Colors.orange,
            ),
          );
          setState(() => _isLoadingSale = false);
        }
        return;
      }

      // Load sale details
      final sale = await saleProvider.getSaleById(saleId);
      
      // Load returnable quantities
      final returnableQtys = await saleProvider.getReturnableQuantities(saleId);

      if (mounted) {
        setState(() {
          _selectedSale = sale;
          _selectedSaleId = saleId;
          _returnableQuantities = returnableQtys;
          _returnItems.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء تحميل بيانات الفاتورة: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingSale = false);
      }
    }
  }

  void _addReturnItem() {
    if (_selectedSale == null || _selectedSale!.items == null || _selectedSale!.items!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد منتجات متاحة للإرجاع')),
      );
      return;
    }

    // Filter items to only show those with returnable quantity
    final returnableItems = _selectedSale!.items!.where((item) {
      final returnableQty = _returnableQuantities[item.productId] ?? 0;
      return returnableQty > 0;
    }).toList();

    if (returnableItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إرجاع جميع المنتجات من هذه الفاتورة'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اختر منتج للإرجاع'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: returnableItems.length,
            itemBuilder: (context, index) {
              final item = returnableItems[index];
              final isAlreadyAdded = _returnItems.any((i) => i.productId == item.productId);
              final returnableQty = _returnableQuantities[item.productId] ?? item.quantity;

              return ListTile(
                title: Text(item.productName ?? 'منتج غير معروف'),
                subtitle: Text(
                  'الكمية المتاحة للإرجاع: ${returnableQty.toStringAsFixed(2)} - السعر: ${item.price.toStringAsFixed(2)}',
                ),
                trailing: isAlreadyAdded
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.arrow_forward_ios, size: 16),
                enabled: !isAlreadyAdded,
                onTap: isAlreadyAdded
                    ? null
                    : () {
                        Navigator.pop(context);
                        _showQuantityDialog(item, returnableQty);
                      },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }

  void _showQuantityDialog(SaleDetail item, double maxQty) {
    final qtyController = TextEditingController(text: '1');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('إرجاع ${item.productName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('الحد الأقصى للإرجاع: ${maxQty.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            TextField(
              controller: qtyController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'الكمية',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = double.tryParse(qtyController.text) ?? 0;
              if (qty <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('الكمية يجب أن تكون أكبر من صفر')),
                );
                return;
              }
              if (qty > maxQty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('الكمية لا يمكن أن تتجاوز $maxQty')),
                );
                return;
              }
              
              Navigator.pop(context);
              setState(() {
                _returnItems.add(item.copyWith(quantity: qty));
              });
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _removeItem(int index) {
    setState(() {
      _returnItems.removeAt(index);
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedSale == null || _selectedSaleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار فاتورة بيع'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_returnItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء إضافة منتجات للإرجاع'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_paidAmount > _total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('المبلغ المدفوع أكبر من الإجمالي'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<SaleProvider>();
      
      final returnSale = Sale(
        date: _selectedDate,
        type: SaleType.ReturnSale,
        referenceId: _selectedSaleId,
        customerName: _selectedSale!.customerName,
        customerPhone: _selectedSale!.customerPhone,
        totalAmount: _total,
        remainingAmount: _remaining,
        discount: _discount,
        notes: _notesController.text.isEmpty 
            ? 'مرتجع من فاتورة #$_selectedSaleId'
            : 'مرتجع من فاتورة #$_selectedSaleId - ${_notesController.text}',
        items: _returnItems,
      );

      final saleId = await provider.addSale(returnSale);

      if (saleId > 0 && mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة فاتورة المرتجع بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إرجاع مبيعات'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Card(
                      color: Colors.orange[50],
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(Icons.assignment_return, color: Colors.orange, size: 32),
                            SizedBox(width: 12),
                            Text(
                              'إرجاع مبيعات',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Sale selector
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('اختر فاتورة البيع الأصلية', style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Consumer<SaleProvider>(
                              builder: (context, provider, _) {
                                final sales = provider.sales.where((s) => !s.isReturn).toList();
                                return DropdownButtonFormField<int>(
                                  value: _selectedSaleId,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    hintText: 'اختر فاتورة',
                                  ),
                                  items: sales.map((sale) {
                                    return DropdownMenuItem<int>(
                                      value: sale.id,
                                      child: Text(
                                        '#${sale.id} - ${sale.customerName ?? "بدون اسم"} - ${sale.totalAmount?.toStringAsFixed(2)} ج.م',
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      _loadSaleDetails(value);
                                    }
                                  },
                                );
                              },
                            ),
                            if (_isLoadingSale)
                              const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Center(child: CircularProgressIndicator()),
                              ),
                            if (_selectedSale != null) ...[
                              const SizedBox(height: 8),
                              Text('العميل: ${_selectedSale!.customerName ?? "غير محدد"}'),
                              Text('إجمالي الفاتورة: ${_selectedSale!.totalAmount?.toStringAsFixed(2)} ج.م'),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Return items
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('المنتجات المرتجعة', style: TextStyle(fontWeight: FontWeight.bold)),
                                ElevatedButton.icon(
                                  onPressed: _selectedSale != null ? _addReturnItem : null,
                                  icon: const Icon(Icons.add),
                                  label: const Text('إضافة منتج'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_returnItems.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: Text('لم يتم إضافة منتجات للإرجاع', style: TextStyle(color: Colors.grey)),
                                ),
                              )
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _returnItems.length,
                                itemBuilder: (context, index) {
                                  final item = _returnItems[index];
                                  return ListTile(
                                    title: Text(item.productName ?? 'منتج'),
                                    subtitle: Text('الكمية: ${item.quantity} × ${item.price.toStringAsFixed(2)} = ${item.total.toStringAsFixed(2)}'),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _removeItem(index),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Notes & Discount
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _notesController,
                              decoration: const InputDecoration(
                                labelText: 'ملاحظات',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _discountController,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: const InputDecoration(
                                      labelText: 'الخصم',
                                      border: OutlineInputBorder(),
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _paidAmountController,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: const InputDecoration(
                                      labelText: 'المبلغ المدفوع',
                                      border: OutlineInputBorder(),
                                    ),
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Summary
                    Card(
                      color: Colors.green[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildSummaryRow('المجموع الفرعي', _subtotal),
                            _buildSummaryRow('الخصم', -_discount),
                            const Divider(),
                            _buildSummaryRow('الإجمالي', _total, isBold: true),
                            _buildSummaryRow('المدفوع', _paidAmount),
                            _buildSummaryRow('المتبقي', _remaining, isBold: true),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Submit button
                    ElevatedButton(
                      onPressed: _returnItems.isEmpty ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.orange,
                      ),
                      child: const Text('حفظ المرتجع', style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryRow(String label, double value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            '${value.toStringAsFixed(2)} ج.م',
            style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}
