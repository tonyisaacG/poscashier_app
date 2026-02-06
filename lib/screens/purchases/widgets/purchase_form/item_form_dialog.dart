import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../models/purchase.dart';
import '../../../../../models/product.dart';
import '../../../../../providers/product_provider.dart';

class ItemFormDialog extends StatefulWidget {
  final PurchaseDetail? initialItem;
  final Function(PurchaseDetail) onSave;
  final List<int>? excludedProductIds;
  final bool isReturn;

  const ItemFormDialog({
    Key? key,
    this.initialItem,
    required this.onSave,
    this.excludedProductIds,
    this.isReturn = false,
  }) : super(key: key);

  @override
  _ItemFormDialogState createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends State<ItemFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _searchController = TextEditingController();
  List<Product> _filteredProducts = [];
  Product? _selectedProduct;
  List<Product> _availableProducts = [];
  bool _isLoading = true;
  int? _maxQuantity;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    if (widget.initialItem != null) {
      _quantityController.text = widget.initialItem!.quantity.toString();
      _priceController.text = widget.initialItem!.price.toString();
    } else {
      _quantityController.text = '1';
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    final productProvider = context.read<ProductProvider>();
    await productProvider.loadProducts();

    if (!mounted) return;

    setState(() {
      _availableProducts = productProvider.products
          .where((product) =>
              widget.excludedProductIds == null ||
              !widget.excludedProductIds!.contains(product.id))
          .toList();
      _filteredProducts = List.from(_availableProducts);

      if (widget.initialItem != null) {
        _selectedProduct =
            productProvider.getProductById(widget.initialItem!.productId);
      } else if (_availableProducts.isNotEmpty) {
        _selectedProduct = _availableProducts.first;
        _updatePriceFromProduct();
      }

      _isLoading = false;
    });
  }

  void _filterProducts(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredProducts = List.from(_availableProducts);
      } else {
        _filteredProducts = _availableProducts
            .where((p) =>
                p.name.toLowerCase().contains(query.toLowerCase()) ||
                p.barcode.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
      
      // If selected product is not in filtered list, it's okay, 
      // but if we want to auto-select the first match:
      /*
      if (_filteredProducts.isNotEmpty && (_selectedProduct == null || !_filteredProducts.contains(_selectedProduct))) {
        _selectedProduct = _filteredProducts.first;
        _updatePriceFromProduct();
      }
      */
    });
  }

  void _updatePriceFromProduct() {
    if (_selectedProduct != null) {
      double cost = _selectedProduct!.costPrice;
      if (cost == cost.toInt()) {
        _priceController.text = cost.toInt().toString();
      } else {
        _priceController.text = cost.toString();
      }
    }
  }

  void _onProductSelected(Product? product) {
    if (product == null) return;

    setState(() {
      _selectedProduct = product;
      _updatePriceFromProduct();
    });
  }

  void _onSave() {
    if (_formKey.currentState?.validate() != true || _selectedProduct == null) {
      return;
    }

    final quantity = double.tryParse(_quantityController.text) ?? 0;
    final price = double.tryParse(_priceController.text) ?? 0;

    if (quantity <= 0 || price < 0) {
      return;
    }

    final item = PurchaseDetail(
      productId: _selectedProduct!.id!,
      productName: _selectedProduct!.name,
      quantity: quantity,
      price: price,
      productBarcode: _selectedProduct!.barcode,
    );

    widget.onSave(item);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isReturn ? 'إضافة منتج مرتجع' : 'إضافة منتج'),
      content: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          labelText: 'بحث عن منتج...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: _filterProducts,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<Product>(
                        value: _filteredProducts.contains(_selectedProduct) 
                            ? _selectedProduct 
                            : (_filteredProducts.isNotEmpty ? _filteredProducts.first : null),
                        decoration: const InputDecoration(
                          labelText: 'المنتج المختار',
                          border: OutlineInputBorder(),
                        ),
                        items: _filteredProducts.map((product) {
                          return DropdownMenuItem<Product>(
                            value: product,
                            child: Text(
                                '${product.name} (${product.barcode})'),
                          );
                        }).toList(),
                        onChanged: (product) {
                          _onProductSelected(product);
                        },
                        validator: (value) =>
                            value == null ? 'الرجاء اختيار منتج' : null,
                      ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'الكمية',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'الرجاء إدخال الكمية';
                        }
                        final qty = double.tryParse(value) ?? 0;
                        if (qty <= 0) {
                          return 'يجب أن تكون الكمية أكبر من صفر';
                        }
                        if (_maxQuantity != null && qty > _maxQuantity!) {
                          return 'الكمية المتاحة: $_maxQuantity';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(
                        labelText: 'سعر الشراء',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'الرجاء إدخال السعر';
                        }
                        final price = double.tryParse(value) ?? 0;
                        if (price < 0) {
                          return 'يجب أن يكون السعر أكبر من أو يساوي صفر';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _onSave,
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
