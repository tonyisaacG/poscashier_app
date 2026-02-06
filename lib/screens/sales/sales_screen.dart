// lib/screens/sales/sales_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:share_plus/share_plus.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:pos_cashier/providers/sale_provider.dart';
import 'package:pos_cashier/services/file_storage_helper.dart';
import 'package:pos_cashier/screens/sales/widgets/sale_list/sale_list_export.dart';
import 'package:pos_cashier/screens/sales/add_sale_screen.dart';
import 'package:pos_cashier/screens/sales/sale_details_screen.dart';
import 'package:pos_cashier/screens/sales/add_sale_return_screen.dart';
import 'widgets/common/empty_state_widget.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadSales();
  }

  Future<void> _loadSales() async {
    try {
      await Provider.of<SaleProvider>(context, listen: false).loadSales();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading sales: $e')),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportToExcel() async {
    try {
      final saleProvider = context.read<SaleProvider>();
      final isReturnsTab = _tabController.index == 1;
      final items = isReturnsTab ? saleProvider.returnSales : saleProvider.sales;

      if (items.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(isReturnsTab ? 'لا توجد مرتجعات للتصدير' : 'لا توجد فواتير للتصدير')),
          );
        }
        return;
      }

      final excel = Excel.createExcel();
      final sheetName = isReturnsTab ? 'مرتجعات المبيعات' : 'فواتير المبيعات';
      final sheet = excel[sheetName];

      final headers = [
        'رقم الفاتورة',
        'التاريخ',
        'اسم العميل',
        'رقم الهاتف',
        'الإجمالي',
        'الخصم',
        'المدفوع',
        'المتبقي',
        'نوع الدفع',
        'الملاحظات',
      ];

      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: isReturnsTab ? ExcelColor.orange : ExcelColor.green,
          fontColorHex: ExcelColor.white,
        );
      }

      final dateFormat = intl.DateFormat('yyyy-MM-dd HH:mm');
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        final rowIndex = i + 1;

        String paymentTypeAr = '';
        switch (item.paymentType) {
          case PaymentType.Cash:
            paymentTypeAr = 'مدفوع';
            break;
          case PaymentType.Credit:
            paymentTypeAr = 'آجل';
            break;
          case PaymentType.Partial:
            paymentTypeAr = 'جزئي';
            break;
        }

        final rowData = [
          item.id?.toString() ?? '',
          item.date != null ? dateFormat.format(item.date!) : '',
          item.customerName ?? '',
          item.customerPhone ?? '',
          (item.totalAmount ?? 0).toStringAsFixed(2),
          (item.discount ?? 0).toStringAsFixed(2),
          item.paidAmount.toStringAsFixed(2),
          (item.remainingAmount ?? 0).toStringAsFixed(2),
          paymentTypeAr,
          item.notes ?? '',
        ];

        for (var j = 0; j < rowData.length; j++) {
          final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: j, rowIndex: rowIndex));
          cell.value = TextCellValue(rowData[j]);

          if ((item.remainingAmount ?? 0) > 0) {
            cell.cellStyle = CellStyle(
              backgroundColorHex: ExcelColor.fromHexString('#FFF3E0'),
            );
          }
        }
      }

      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, 18);
      }

      // Save file using FileStorageHelper
      final baseFileName = isReturnsTab ? 'sale_returns' : 'sales';
      final file = await FileStorageHelper.createExportFile(baseFileName, 'xlsx');
      final filePath = file.path;

      final fileBytes = excel.save();
      if (fileBytes != null) {
        await file.writeAsBytes(fileBytes);

        if (mounted) {
          final readablePath = await FileStorageHelper.getReadablePath();
          final shouldShare = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('تم التصدير بنجاح'),
              content: Text('تم حفظ الملف في:\n$readablePath/Exports'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('إغلاق'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('مشاركة'),
                ),
              ],
            ),
          );

          if (shouldShare == true) {
            await Share.shareXFiles([XFile(filePath)]);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في التصدير: $e'),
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
        title: const Text('المبيعات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exportToExcel,
            tooltip: 'تصدير Excel',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'المبيعات'),
            Tab(text: 'مرتجعات المبيعات'),
          ],
          onTap: (index) {
            setState(() {});
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: SaleSearchBar(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSalesList(isReturn: false),
                _buildSalesList(isReturn: true),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          if (_tabController.index == 0) {
            // Add normal sale
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddSaleScreen()),
            );
            if (result == true && mounted) {
              await _loadSales();
            }
          } else {
            // Add return sale
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddSaleReturnScreen()),
            );
            if (result == true && mounted) {
              await _loadSales();
            }
          }
        },
        child: const Icon(Icons.add),
        tooltip: _tabController.index == 0 ? 'إضافة فاتورة مبيعات' : 'إضافة مرتجع مبيعات',
      ),
    );
  }

  Widget _buildSalesList({required bool isReturn}) {
    return Consumer<SaleProvider>(
      builder: (context, saleProvider, _) {
        final sales = isReturn ? saleProvider.returnSales : saleProvider.sales;
        final filteredSales = sales.where((sale) {
          final searchLower = _searchQuery.toLowerCase();
          return sale.customerName?.toLowerCase().contains(searchLower) ==
                  true ||
              sale.id.toString().contains(searchLower) ||
              (sale.customerPhone?.contains(searchLower) ?? false) ||
              (sale.totalAmount?.toString().contains(searchLower) ?? false);
        }).toList();

        if (saleProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (sales.isEmpty) {
          return EmptyStateWidget(
            title: isReturn ? 'لا توجد مرتجعات مبيعات' : 'لا توجد مبيعات',
            subtitle: '',
            icon: Icons.receipt_long,
          );
        }

        if (filteredSales.isEmpty) {
          return const EmptyStateWidget(
            title: 'لا توجد نتائج',
            subtitle: '',
            icon: Icons.search_off,
          );
        }

        return RefreshIndicator(
          onRefresh: _loadSales,
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: filteredSales.length,
            itemBuilder: (context, index) {
              final sale = filteredSales[index];
              return SaleCard(
                sale: sale,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SaleDetailsScreen(saleId: sale.id!),
                    ),
                  );
                  if (mounted) {
                    await _loadSales();
                  }
                },
              );
            },
          ),
        );
      },
    );
  }
}
