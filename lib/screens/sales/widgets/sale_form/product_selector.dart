import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/providers/product_provider.dart';

class ProductSelector extends StatefulWidget {
  final bool isReturn;
  final List<Map<String, dynamic>>? originalItems;

  const ProductSelector({
    super.key,
    this.isReturn = false,
    this.originalItems,
  });

  @override
  State<ProductSelector> createState() => _ProductSelectorState();
}

class _ProductSelectorState extends State<ProductSelector> {
  final TextEditingController _searchController = TextEditingController();
  final List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  bool _isLoading = false;
  bool _showOnlyReturnable = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    
    try {
      // Get products from provider
      final productProvider = context.read<ProductProvider>();
      
      // Check if products are loaded, if not load them
      if (productProvider.products.isEmpty) {
        await productProvider.loadProducts();
      }
      
      // Convert Product objects to the map format expected by this widget
      final realProducts = productProvider.products.map((p) => {
        'id': p.id, // Keep as int
        'barcode': p.barcode,
        'name': p.name,
        'price': p.salePrice,
        'quantity': p.quantity,
        'unit': 'قطعة', // Default unit as it's not in the model
        'originalQuantity': 0.0, // Default for non-returns
        'returnedQuantity': 0.0, // Default for non-returns
      }).toList();

      _products.clear();
      _products.addAll(realProducts);
      
      if (widget.isReturn && widget.originalItems != null) {
        // Filter to only show products from the original sale for returns
        final originalProductIds = widget.originalItems!.map((e) => e['productId']).toSet();
        _products.removeWhere((product) => !originalProductIds.contains(product['id']));
        
        // Add quantity returned for each product
        for (var product in _products) {
          final originalItem = widget.originalItems!.firstWhere(
            (item) => item['productId'] == product['id'],
            orElse: () => {},
          );
          product['originalQuantity'] = (originalItem['quantity'] as num?)?.toDouble() ?? 0.0;
          product['returnedQuantity'] = (originalItem['returnedQuantity'] as num?)?.toDouble() ?? 0.0;
        }
      }
      
      _filteredProducts = List.from(_products);
    } catch (e) {
      debugPrint('Error loading products: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل المنتجات: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _filterProducts(String query) {
    setState(() {
      _filteredProducts = _products
          .where((product) =>
              product['name'].toLowerCase().contains(query.toLowerCase()) ||
              (product['barcode']?.toString().contains(query) ?? false))
          .toList();
    });
  }

  void _selectProduct(Map<String, dynamic> product) {
    Navigator.pop(context, {
      'id': product['id'],
      'name': product['name'],
      'price': product['price'],
      'quantity': 1,
      'unit': product['unit'],
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.isReturn ? 'اختر المنتجات للاسترجاع' : 'اختر المنتجات',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          
          // Search Bar
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: TextField(
              controller: _searchController,
              onChanged: _filterProducts,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'ابحث عن منتج...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          
          // Filter Toggle (for returns)
          if (widget.isReturn && widget.originalItems != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Text('المنتجات المتبقية فقط'),
                  const SizedBox(width: 8),
                  Switch(
                    value: _showOnlyReturnable,
                    onChanged: (value) {
                      setState(() {
                        _showOnlyReturnable = value;
                        if (value) {
                          _filteredProducts = _products.where((product) {
                            final originalQty = product['originalQuantity'] ?? 0;
                            final returnedQty = product['returnedQuantity'] ?? 0;
                            return (originalQty - returnedQty) > 0;
                          }).toList();
                        } else {
                          _filteredProducts = List.from(_products);
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
          
          // Products List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredProducts.isEmpty
                    ? const Center(child: Text('لا توجد منتجات'))
                    : ListView.builder(
                        itemCount: _filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = _filteredProducts[index];
                          final originalQty = product['originalQuantity'] ?? 0;
                          final returnedQty = product['returnedQuantity'] ?? 0;
                          final remainingQty = originalQty - returnedQty;
                          
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: theme.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.shopping_basket, color: Colors.grey),
                              ),
                              title: Text(
                                product['name'],
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${product['price']} ج.م / ${product['unit'] ?? 'قطعة'}' ,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  if (widget.isReturn && widget.originalItems != null)
                                    Text(
                                      'المتبقي: $remainingQty ${product['unit'] ?? 'قطعة'}',
                                      style: const TextStyle(fontSize: 12, color: Colors.orange),
                                    ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                onPressed: () => _selectProduct(product),
                              ),
                              onTap: () => _selectProduct(product),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
