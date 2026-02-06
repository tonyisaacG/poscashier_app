// lib/screens/purchases/add_purchase_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/purchase.dart';
import '../../providers/purchase_provider.dart';
import '../../providers/product_provider.dart';
import 'widgets/purchase_form/purchase_form_header.dart';
import 'widgets/purchase_form/purchase_form_fields.dart';
import 'widgets/purchase_form/purchase_items_list.dart';
import 'widgets/purchase_form/purchase_summary.dart';
import 'widgets/purchase_form/item_form_dialog.dart';
import '../../widgets/common/barcode_scanner_screen.dart';

class AddPurchaseScreen extends StatefulWidget {
  const AddPurchaseScreen({super.key});

  @override
  State<AddPurchaseScreen> createState() => _AddPurchaseScreenState();
}

class _AddPurchaseScreenState extends State<AddPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supplierController = TextEditingController();
  final _notesController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _paidAmountController = TextEditingController(text: '0');

  DateTime _selectedDate = DateTime.now();
  String _paymentType = 'Cash';
  final List<PurchaseDetail> _items = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _supplierController.dispose();
    _notesController.dispose();
    _discountController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }

  double get _subtotal {
    final subtotal = _items.fold(0.0, (sum, item) => sum + (item.quantity * item.price));
    return (subtotal.isNaN || subtotal.isInfinite) ? 0.0 : subtotal;
  }
  double get _discount => double.tryParse(_discountController.text) ?? 0;
  double get _total => _subtotal - _discount;
  double get _paidAmount => double.tryParse(_paidAmountController.text) ?? 0;
  double get _remaining => _total - _paidAmount;

  Future<void> _showAddItemDialog() async {
    await showDialog<PurchaseDetail>(
      context: context,
      builder: (context) => ItemFormDialog(
        isReturn: false,
        onSave: (newItem) {
          final existingIndex = _items.indexWhere((item) => item.productId == newItem.productId);
          if (existingIndex >= 0) {
            setState(() {
              _items[existingIndex] = newItem;
            });
          } else {
            setState(() {
              _items.add(newItem);
            });
          }
        },
      ),
    );
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _editItem(int index, PurchaseDetail item) {
    showDialog<PurchaseDetail>(
      context: context,
      builder: (context) => ItemFormDialog(
        initialItem: item,
        isReturn: false,
        onSave: (updatedItem) {
          setState(() {
            _items[index] = updatedItem;
          });
        },
      ),
    );
  }

  Future<void> _scanProduct() async {
    try {
      final barcode = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
      );

      if (!mounted) return;

      if (barcode != null) {
        final productProvider = context.read<ProductProvider>();
        final product = await productProvider.getProductByBarcodeFromDB(barcode.trim());

        if (!mounted) return;

        if (product != null) {
          final newItem = PurchaseDetail(
            id: null,
            purchaseId: null,
            productId: product.id!,
            productName: product.name,
            productBarcode: product.barcode,
            quantity: 1,
            price: product.costPrice,
          );

          final existingIndex = _items.indexWhere((item) => item.productId == newItem.productId);
          if (existingIndex >= 0) {
            setState(() {
              _items[existingIndex] = _items[existingIndex].copyWith(
                quantity: _items[existingIndex].quantity + 1,
              );
            });
          } else {
            setState(() {
              _items.add(newItem);
            });
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('المنتج غير موجود'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في المسح: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إضافة منتج واحد على الأقل'),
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

    final provider = context.read<PurchaseProvider>();
    final success = await provider.createPurchase(
      date: _selectedDate,
      supplierName: _supplierController.text,
      items: _items,
      totalAmount: _total,
      paymentType: _paymentType,
      discount: _discount,
      paidAmount: _paidAmount,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إضافة الفاتورة بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'حدث خطأ'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة فاتورة شراء جديدة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _scanProduct,
            tooltip: 'مسح الباركود',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const PurchaseFormHeader(
                      title: 'فاتورة شراء جديدة',
                      icon: Icons.shopping_cart,
                      iconColor: Colors.blue,
                    ),
                    const SizedBox(height: 20),
                    PurchaseFormFields(
                      supplierController: _supplierController,
                      notesController: _notesController,
                      discountController: _discountController,
                      paidAmountController: _paidAmountController,
                      selectedDate: _selectedDate,
                      paymentType: _paymentType,
                      onDateSelected: (date) => setState(() => _selectedDate = date),
                      onPaymentTypeChanged: (value) {
                        if (value != null) {
                          setState(() => _paymentType = value);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    PurchaseItemsList(
                      items: _items,
                      isReturn: false,
                      onRemoveItem: _removeItem,
                      onEditItem: _editItem,
                      onAddItem: _showAddItemDialog,
                      canAddItems: true,
                    ),
                    const SizedBox(height: 20),
                    PurchaseSummary(
                      subtotal: _subtotal,
                      discount: _discount,
                      total: _total,
                      paidAmount: _paidAmount,
                      remaining: _remaining,
                      isReturn: false,
                      discountController: _discountController,
                      paidAmountController: _paidAmountController,
                      onDiscountChanged: (value) => setState(() {}),
                      onPaidAmountChanged: (value) => setState(() {}),
                      onSubmit: _submitForm,
                      isSubmitting: _isLoading,
                      showPayButton: true,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
