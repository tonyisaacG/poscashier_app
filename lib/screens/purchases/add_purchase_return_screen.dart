// lib/screens/purchases/add_purchase_return_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/purchase.dart';
import '../../providers/purchase_provider.dart';
import 'widgets/purchase_return/purchase_return_header.dart';
import 'widgets/purchase_return/purchase_return_form_fields.dart';
import 'widgets/purchase_return/purchase_return_items_list.dart';
import 'widgets/purchase_return/purchase_return_summary.dart';
import 'widgets/purchase_return/dialogs/return_item_dialog.dart';

class AddPurchaseReturnScreen extends StatefulWidget {
  const AddPurchaseReturnScreen({super.key});

  @override
  State<AddPurchaseReturnScreen> createState() =>
      _AddPurchaseReturnScreenState();
}

class _AddPurchaseReturnScreenState extends State<AddPurchaseReturnScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _paidAmountController = TextEditingController(text: '0');

  // Store purchase ID instead of object to avoid reference issues
  int? _selectedPurchaseId;
  Purchase? _selectedPurchase;
  DateTime _selectedDate = DateTime.now();
  String _paymentType = 'Cash';
  final List<PurchaseDetail> _returnItems = [];
  bool _isLoading = false;
  bool _isLoadingPurchase = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PurchaseProvider>().loadPurchases();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _discountController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }

  double get _subtotal {
    final subtotal = _returnItems.fold(0.0, (sum, item) => sum + (item.quantity * item.price));
    return (subtotal.isNaN || subtotal.isInfinite) ? 0.0 : subtotal;
  }
  double get _discount => double.tryParse(_discountController.text) ?? 0;
  set _discount(double value) => _discountController.text = value.toStringAsFixed(2);
  double get _total => _subtotal - _discount;
  double get _paidAmount => double.tryParse(_paidAmountController.text) ?? 0;
  set _paidAmount(double value) => _paidAmountController.text = value.toStringAsFixed(2);
  double get _remaining => _total - _paidAmount;

  void _removeItem(int index) {
    setState(() {
      _returnItems.removeAt(index);
    });
  }

  void _editItem(int index, PurchaseDetail item) {
    showDialog<PurchaseDetail>(
      context: context,
      builder: (context) => ReturnItemDialog(
        originalItem: item,
        maxQuantity: _selectedPurchase?.items
                .firstWhere(
                  (i) => i.productId == item.productId,
                  orElse: () => item,
                )
                .quantity ??
            item.quantity,
        onAdd: (editedItem) {
          if (mounted) {
            setState(() {
              _returnItems[index] = editedItem;
            });
          }
        },
      ),
    );
  }

  // Store returnable quantities for each product
  Map<int, double> _returnableQuantities = {};

  Future<void> _loadPurchaseDetails(int purchaseId) async {
    setState(() => _isLoadingPurchase = true);
    
    try {
      final purchaseProvider = context.read<PurchaseProvider>();
      
      // Check if purchase can have more returns
      final canReturn = await purchaseProvider.canCreateReturnForPurchase(purchaseId);
      if (!canReturn) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('هذه الفاتورة تم إرجاع جميع منتجاتها بالكامل'),
              backgroundColor: Colors.orange,
            ),
          );
          setState(() => _isLoadingPurchase = false);
        }
        return;
      }
      
      // Load purchase details
      final purchase = await purchaseProvider.getPurchaseById(purchaseId);
      
      // Load returnable quantities
      final returnableQtys = await purchaseProvider.getReturnableQuantities(purchaseId);
      
      if (mounted) {
        setState(() {
          _selectedPurchase = purchase;
          _selectedPurchaseId = purchaseId;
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
        setState(() => _isLoadingPurchase = false);
      }
    }
  }


  void _addReturnItem() {
    if (_selectedPurchase == null || _selectedPurchase!.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد منتجات متاحة للإرجاع')),
      );
      return;
    }

    // Filter items to only show those with returnable quantity
    final returnableItems = _selectedPurchase!.items.where((item) {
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
              final isAlreadyAdded =
                  _returnItems.any((i) => i.productId == item.productId);
              final returnableQty = _returnableQuantities[item.productId] ?? item.quantity;

              return ListTile(
                title: Text(item.productName ?? 'منتج غير معروف'),
                subtitle: Text(
                    'الكمية المتاحة للإرجاع: ${returnableQty.toStringAsFixed(2)} - السعر: ${item.price.toStringAsFixed(2)}'),
                trailing: isAlreadyAdded
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.arrow_forward_ios, size: 16),
                enabled: !isAlreadyAdded,
                onTap: isAlreadyAdded
                    ? null
                    : () {
                        Navigator.pop(context);
                        showDialog<PurchaseDetail>(
                          context: context,
                          builder: (context) => ReturnItemDialog(
                            originalItem: item,
                            maxQuantity: returnableQty,
                            onAdd: (returnItem) {
                              if (mounted) {
                                setState(() {
                                  _returnItems.add(returnItem);
                                });
                              }
                            },
                          ),
                        );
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

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedPurchase == null || _selectedPurchaseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار فاتورة شراء'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_returnItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء إضافة منتجات للعودة'),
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
      final provider = context.read<PurchaseProvider>();
      final success = await provider.createReturnPurchase(
        originalPurchaseId: _selectedPurchaseId!,
        date: _selectedDate,
        supplierName: _selectedPurchase!.supplierName ?? '',
        items: _returnItems,
        totalAmount: _total,
        paymentType: _paymentType,
        discount: _discount,
        paidAmount: _paidAmount,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      setState(() => _isLoading = false);

      if (success && mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة فاتورة المرتجع بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'حدث خطأ أثناء حفظ المرتجع'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إرجاع مشتريات'),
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
                    const PurchaseReturnHeader(
                      title: 'إرجاع مشتريات',
                      icon: Icons.assignment_return,
                      iconColor: Colors.orange,
                    ),
                    const SizedBox(height: 20),
                    PurchaseReturnFormFields(
                      selectedPurchaseId: _selectedPurchaseId,
                      selectedPurchase: _selectedPurchase,
                      isLoadingPurchase: _isLoadingPurchase,
                      notesController: _notesController,
                      discountController: _discountController,
                      paidAmountController: _paidAmountController,
                      selectedDate: _selectedDate,
                      paymentType: _paymentType,
                      onPurchaseSelected: (purchaseId) {
                        if (purchaseId != null) {
                          _loadPurchaseDetails(purchaseId);
                        }
                      },
                      onDateSelected: (date) {
                        setState(() => _selectedDate = date);
                      },
                      onPaymentTypeChanged: (value) {
                        setState(() => _paymentType = value!);
                      },
                    ),
                    const SizedBox(height: 20),
                    PurchaseReturnItemsList(
                      items: _returnItems,
                      onRemoveItem: _removeItem,
                      onEditItem: _editItem,
                      onAddItem: _addReturnItem,
                      canAddItems: _selectedPurchase != null && _selectedPurchase!.items.isNotEmpty,
                    ),
                    const SizedBox(height: 20),
                    PurchaseReturnSummary(
                      subtotal: _subtotal,
                      discount: _discount,
                      total: _total,
                      paidAmount: _paidAmount,
                      remaining: _remaining,
                      discountController: _discountController,
                      paidAmountController: _paidAmountController,
                      onDiscountChanged: (value) {
                        setState(() => _discount = double.tryParse(value) ?? 0);
                      },
                      onPaidAmountChanged: (value) {
                        setState(() => _paidAmount = double.tryParse(value) ?? 0);
                      },
                      isSubmitting: _isLoading,
                      showPayButton: true,
                      onSubmit: _submitForm,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
