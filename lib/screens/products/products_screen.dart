import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart' as intl;
import 'package:share_plus/share_plus.dart';
import '../../providers/product_provider.dart';
import '../../models/product.dart';
import '../../services/file_storage_helper.dart';
import 'add_product_screen.dart';
import 'product_details_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _searchQuery = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    if (_isLoading) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final provider = context.read<ProductProvider>();
      await provider.loadProducts();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ في تحميل المنتجات: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المنتجات'),
          actions: [
            IconButton(
              icon: const Icon(Icons.file_download),
              onPressed: _exportToExcel,
              tooltip: 'تصدير Excel',
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddProductScreen()),
                );
                if (result == true && mounted) {
                  if (context.mounted) {
                    context.read<ProductProvider>().loadProducts();
                  }
                }
              },
              tooltip: 'إضافة منتج',
            ),
          ],
        ),
        body: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'بحث عن منتج...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),

            // Products List
            Expanded(
              child: Consumer<ProductProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final products = _searchQuery.isEmpty
                      ? provider.products
                      : provider.products
                          .where((p) =>
                              p.name
                                  .toLowerCase()
                                  .contains(_searchQuery.toLowerCase()) ||
                              p.barcode
                                  .toLowerCase()
                                  .contains(_searchQuery.toLowerCase()))
                          .toList();

                  if (products.isEmpty) {
                    return const Center(
                      child: Text('لا توجد منتجات'),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _buildProductCard(product);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: product.isLowStock ? Colors.red : Colors.blue,
          child: Text(
            product.name[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('السعر: ${product.salePrice.toStringAsFixed(2)} ج.م'),
            Text(
              'المخزون: ${product.quantity}',
              style: TextStyle(
                color: product.isLowStock ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.info_outline, color: Colors.blue),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailsScreen(product: product),
                  ),
                );
                if (result == 'edit' && mounted) {
                  if (context.mounted) {
                    final editResult = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddProductScreen(product: product),
                      ),
                    );
                    if (editResult == true && context.mounted) {
                      context.read<ProductProvider>().loadProducts();
                    }
                  }
                }
              },
              tooltip: 'تفاصيل',
            ),
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.orange),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddProductScreen(product: product),
                  ),
                );
                if (result == true && mounted) {
                  if (context.mounted) {
                    context.read<ProductProvider>().loadProducts();
                  }
                }
              },
              tooltip: 'تعديل',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteProduct(product),
              tooltip: 'حذف',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف ${product.name}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm == true && product.id != null && mounted) {
      final provider = context.read<ProductProvider>();
      final success = await provider.deleteProduct(product.id!);
      if (success && mounted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حذف المنتج بنجاح')),
          );
        }
      }
    }
  }

  Future<void> _exportToExcel() async {
    try {
      final provider = context.read<ProductProvider>();
      final products = provider.products;

      if (products.isEmpty) {
        if (mounted && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('لا توجد منتجات للتصدير')),
          );
        }
        return;
      }

      // Create Excel file
      final excel = Excel.createExcel();
      final sheet = excel['المنتجات'];

      // Add headers with styling
      final headers = [
        'الرقم',
        'اسم المنتج',
        'الباركود',
        'الكمية',
        'الحد الأدنى',
        'سعر التكلفة',
        'سعر البيع',
        'هامش الربح',
        'نسبة الربح %',
        'قيمة المخزون',
        'حالة المخزون',
        'تاريخ الإضافة',
      ];

      // Add headers to first row
      for (var i = 0; i < headers.length; i++) {
        final cell =
            sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.blue,
          fontColorHex: ExcelColor.white,
        );
      }

      // Add data rows
      final dateFormat = intl.DateFormat('yyyy-MM-dd HH:mm');
      for (var i = 0; i < products.length; i++) {
        final product = products[i];
        final rowIndex = i + 1;

        final rowData = [
          (i + 1).toString(),
          product.name,
          product.barcode,
          product.quantity.toString(),
          product.minQuantity.toString(),
          product.costPrice.toStringAsFixed(2),
          product.salePrice.toStringAsFixed(2),
          product.profitMargin.toStringAsFixed(2),
          product.profitPercentage.toStringAsFixed(1),
          (product.quantity * product.costPrice).toStringAsFixed(2),
          product.isLowStock ? 'منخفض' : 'متوفر',
          product.createdAt != null
              ? dateFormat.format(product.createdAt!)
              : '',
        ];

        for (var j = 0; j < rowData.length; j++) {
          final cell = sheet.cell(
              CellIndex.indexByColumnRow(columnIndex: j, rowIndex: rowIndex));
          cell.value = TextCellValue(rowData[j]);

          // Color code low stock items
          if (product.isLowStock) {
            cell.cellStyle = CellStyle(
              backgroundColorHex: ExcelColor.fromHexString('#FFEBEE'),
            );
          }
        }
      }

      // Auto-fit columns
      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, 15);
      }

      // Save file using FileStorageHelper
      final file = await FileStorageHelper.createExportFile('products', 'xlsx');
      final filePath = file.path;

      final fileBytes = excel.save();
      if (fileBytes != null) {
        await file.writeAsBytes(fileBytes);

        if (mounted && context.mounted) {
          final readablePath = await FileStorageHelper.getReadablePath();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم التصدير بنجاح في:\n$readablePath/Exports'),
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'مشاركة',
                onPressed: () {
                  Share.shareXFiles([XFile(filePath)]);
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في التصدير: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
