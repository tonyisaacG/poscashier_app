// lib/screens/sales/add_sale_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:pos_cashier/providers/sale_provider.dart';
import 'package:pos_cashier/screens/sales/widgets/sale_form/product_selector.dart';
import 'package:pos_cashier/screens/sales/widgets/sale_form/sale_items_list.dart';
import 'package:pos_cashier/providers/product_provider.dart';
import 'package:pos_cashier/widgets/common/barcode_scanner_screen.dart';

class AddSaleScreen extends StatefulWidget {
  final bool isReturn;
  final Sale? originalSale; // For returns

  const AddSaleScreen({
    super.key,
    this.isReturn = false,
    this.originalSale,
  });

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _paidAmountController = TextEditingController();

  bool _isLoading = false;
  bool _isSubmitting = false;
  final List<SaleDetail> _saleItems = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
    if (widget.isReturn && widget.originalSale != null) {
      _customerNameController.text = widget.originalSale!.customerName ?? '';
      _customerPhoneController.text = widget.originalSale!.customerPhone ?? '';
      _notesController.text = 'مرتجع ${widget.originalSale!.id}';
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _discountController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }

  double get _subtotal => _saleItems.fold(0, (sum, item) => sum + item.total);
  double get _discount => double.tryParse(_discountController.text) ?? 0;
  double get _total => _subtotal - _discount;
  double get _paidAmount {
    final val = double.tryParse(_paidAmountController.text);
    return val ?? _total; // Default to full payment
  }
  double get _remaining => _total - _paidAmount;

  void _addItem(SaleDetail item) {
    final existingIndex = _saleItems.indexWhere((i) => i.productId == item.productId);

    setState(() {
      if (existingIndex >= 0) {
        _saleItems[existingIndex] = _saleItems[existingIndex].copyWith(
          quantity: _saleItems[existingIndex].quantity + item.quantity,
        );
      } else {
        _saleItems.add(item);
      }
      // Set paid amount to total by default
      _paidAmountController.text = _total.toStringAsFixed(2);
    });
  }

  void _removeItem(int index) {
    setState(() {
      _saleItems.removeAt(index);
      _paidAmountController.text = _total.toStringAsFixed(2);
    });
  }

  void _updateItemQuantity(int index, double newQuantity) {
    if (newQuantity > 0) {
      setState(() {
        _saleItems[index] = _saleItems[index].copyWith(quantity: newQuantity);
        _paidAmountController.text = _total.toStringAsFixed(2);
      });
    } else {
      _removeItem(index);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_saleItems.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إضافة منتجات للفاتورة')),
      );
      return;
    }

    if (_paidAmount > _total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('المبلغ المدفوع لا يمكن أن يتجاوز الإجمالي'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final sale = Sale(
        id: null,
        type: widget.isReturn ? SaleType.ReturnSale : SaleType.Sale,
        referenceId: widget.isReturn ? widget.originalSale?.id : null,
        date: DateTime.now(),
        customerName: _customerNameController.text.trim().isEmpty 
            ? null 
            : _customerNameController.text.trim(),
        customerPhone: _customerPhoneController.text.trim().isEmpty 
            ? null 
            : _customerPhoneController.text.trim(),
        totalAmount: _total,
        remainingAmount: _remaining,
        discount: _discount,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        items: _saleItems,
      );

      final success = await context.read<SaleProvider>().addSale(sale);

      if (mounted) {
        if (success > 0) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حفظ الفاتورة بنجاح'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception('فشل حفظ الفاتورة. يرجى المحاولة مرة أخرى');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _scanProduct() async {
    final barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
    );

    if (barcode != null && mounted) {
      final productProvider = context.read<ProductProvider>();
      final product = await productProvider.getProductByBarcodeFromDB(barcode.trim());

      if (product != null) {
        _addItem(SaleDetail(
          id: null,
          saleId: null,
          productId: product.id!,
          productName: product.name,
          quantity: 1,
          price: product.salePrice,
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('المنتج غير موجود'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<bool> _onWillPop() async {
    if (_saleItems.isNotEmpty) {
      final shouldPop = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('تأكيد الخروج'),
          content: const Text('هل أنت متأكد من الخروج؟ سيتم فقدان البيانات المدخلة.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('نعم، خروج'),
            ),
          ],
        ),
      );
      return shouldPop ?? false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isReturn ? 'إضافة مرتجع مبيعات' : 'فاتورة مبيعات جديدة'),
          actions: [
            IconButton(
              icon: const Icon(Icons.qr_code_scanner),
              onPressed: _scanProduct,
              tooltip: 'مسح الباركود',
            ),
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _isSubmitting ? null : _submit,
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      // Customer Info
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'بيانات العميل (اختياري)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _customerNameController,
                                      decoration: const InputDecoration(
                                        labelText: 'اسم العميل',
                                        border: OutlineInputBorder(),
                                        prefixIcon: Icon(Icons.person),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _customerPhoneController,
                                      keyboardType: TextInputType.phone,
                                      decoration: const InputDecoration(
                                        labelText: 'رقم الهاتف',
                                        border: OutlineInputBorder(),
                                        prefixIcon: Icon(Icons.phone),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _notesController,
                                decoration: const InputDecoration(
                                  labelText: 'ملاحظات',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.notes),
                                ),
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Product Selection
                      Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  const Icon(Icons.shopping_cart, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'المنتجات',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () async {
                                      final product = await showModalBottomSheet<Map<String, dynamic>>(
                                        context: context,
                                        isScrollControlled: true,
                                        builder: (context) => const ProductSelector(),
                                      );

                                      if (product != null) {
                                        _addItem(SaleDetail(
                                          id: null,
                                          saleId: null,
                                          productId: product['id'],
                                          productName: product['name'],
                                          quantity: 1,
                                          price: product['price'],
                                        ));
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            if (_saleItems.isNotEmpty)
                              SaleItemsList(
                                items: _saleItems,
                                onQuantityChanged: _updateItemQuantity,
                                onItemRemoved: _removeItem,
                              )
                            else
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: Text(
                                    'لا توجد منتجات مضافة',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Discount & Paid Amount
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _discountController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: const InputDecoration(
                                    labelText: 'الخصم',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.discount),
                                  ),
                                  onChanged: (_) => setState(() {
                                    _paidAmountController.text = _total.toStringAsFixed(2);
                                  }),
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
                                    prefixIcon: Icon(Icons.payments),
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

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
                              _buildSummaryRow('الإجمالي', _total, isBold: true, color: Colors.green),
                              _buildSummaryRow('المدفوع', _paidAmount),
                              _buildSummaryRow('المتبقي', _remaining, isBold: true, color: _remaining > 0 ? Colors.red : Colors.green),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton.icon(
            onPressed: _isSubmitting || _saleItems.isEmpty ? null : _submit,
            icon: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save),
            label: Text(_isSubmitting ? 'جاري الحفظ...' : 'حفظ الفاتورة'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            '${value.toStringAsFixed(2)} ج.م',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
