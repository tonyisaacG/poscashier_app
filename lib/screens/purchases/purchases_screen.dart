// lib/screens/purchases/purchases_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:share_plus/share_plus.dart';
import '../../models/purchase.dart';
import '../../providers/purchase_provider.dart';
import '../../services/file_storage_helper.dart';
import 'add_purchase_screen.dart';
import 'add_purchase_return_screen.dart';
import 'purchase_details_screen.dart';
import 'widgets/purchase_list/purchase_list_export.dart';
import 'widgets/common/empty_state_widget.dart';
import 'widgets/common/error_state_widget.dart';

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  bool _showCreditOnly = false;
  late TabController _tabController;
  String _searchQuery = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(_onSearchChanged);
    _loadPurchases();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPurchases() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);
    try {
      await context.read<PurchaseProvider>().loadPurchases();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل تحميل المشتريات: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onSearchChanged() {
    if (mounted) {
      setState(() => _searchQuery = _searchController.text.trim());
    }
  }

  void _onCreditOnlyChanged(bool? value) {
    if (value != null) {
      setState(() => _showCreditOnly = value);
    }
  }

  Future<void> _onAddPurchase() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddPurchaseScreen()),
    );

    if (result == true && mounted) {
      await _loadPurchases();
    }
  }

  Future<void> _onAddReturn() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddPurchaseReturnScreen()),
    );

    if (result == true && mounted) {
      await _loadPurchases();
    }
  }

  void _onPurchaseTap(Purchase purchase) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PurchaseDetailsScreen(purchaseId: purchase.id!),
      ),
    ).then((_) {
      // Reload after viewing details (in case changes were made)
      context.read<PurchaseProvider>().loadPurchases();
    });
  }

  Future<void> _onRefresh() async {
    await _loadPurchases();
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: _tabController.index == 0 ? _onAddPurchase : _onAddReturn,
      child: const Icon(Icons.add),
      tooltip: _tabController.index == 0
          ? 'إضافة فاتورة مشتريات'
          : 'إضافة مرتجع مشتريات',
    );
  }

  Future<void> _exportToExcel() async {
    try {
      final provider = context.read<PurchaseProvider>();
      final isReturnsTab = _tabController.index == 1;
      final items = isReturnsTab ? provider.returns : provider.purchases;

      if (items.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(isReturnsTab ? 'لا توجد مرتجعات للتصدير' : 'لا توجد فواتير للتصدير')),
          );
        }
        return;
      }

      // Create Excel file
      final excel = Excel.createExcel();
      final sheetName = isReturnsTab ? 'مرتجعات المشتريات' : 'فواتير المشتريات';
      final sheet = excel[sheetName];

      // Add headers
      final headers = [
        'رقم الفاتورة',
        'التاريخ',
        'اسم المورد',
        'الإجمالي',
        'المدفوع',
        'المتبقي',
        'الخصم',
        'نوع الدفع',
        'الملاحظات',
      ];

      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: isReturnsTab ? ExcelColor.orange : ExcelColor.blue,
          fontColorHex: ExcelColor.white,
        );
      }

      // Add data rows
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
          dateFormat.format(item.date),
          item.supplierName ?? '',
          item.totalAmount.toStringAsFixed(2),
          item.paidAmount.toStringAsFixed(2),
          item.remainingAmount.toStringAsFixed(2),
          item.discount.toStringAsFixed(2),
          paymentTypeAr,
          item.notes ?? '',
        ];

        for (var j = 0; j < rowData.length; j++) {
          final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: j, rowIndex: rowIndex));
          cell.value = TextCellValue(rowData[j]);

          // Color code based on payment status
          if (item.remainingAmount > 0) {
            cell.cellStyle = CellStyle(
              backgroundColorHex: ExcelColor.fromHexString('#FFF3E0'),
            );
          }
        }
      }

      // Auto-fit columns
      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, 18);
      }

      // Save file using FileStorageHelper
      final baseFileName = isReturnsTab ? 'purchase_returns' : 'purchases';
      final file = await FileStorageHelper.createExportFile(baseFileName, 'xlsx');
      final filePath = file.path;

      final fileBytes = excel.save();
      if (fileBytes != null) {
        await file.writeAsBytes(fileBytes);

        if (mounted) {
          final readablePath = await FileStorageHelper.getReadablePath();
          // Show success and offer to share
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

  // Constants for better maintainability

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المشتريات'),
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
              Tab(text: 'فواتير المشتريات'),
              Tab(text: 'مرتجعات المشتريات'),
            ],
            onTap: (index) {
              setState(() {}); // Rebuild to update FAB
            },
          ),
        ),
        body: Consumer<PurchaseProvider>(
          builder: (context, provider, _) {
            if (provider.error != null) {
              return ErrorStateWidget(
                error: provider.error!,
                onRetry: _loadPurchases,
              );
            }

            if (provider.purchases.isEmpty && !_isLoading) {
              return EmptyStateWidget(
                icon: Icons.shopping_cart_outlined,
                title: 'لا توجد مشتريات',
                subtitle: 'انقر على زر + لإضافة فاتورة مشتريات جديدة',
              );
            }

            return Column(
              children: [
                // Search and filter
                PurchaseSearchBar(
                  searchController: _searchController,
                  showCreditOnly: _showCreditOnly,
                  onCreditOnlyChanged: _onCreditOnlyChanged,
                  onFilterPressed: () {
                    // TODO: Implement filter dialog
                  },
                  hintText: 'البحث باسم المورد أو رقم الفاتورة...',
                ),

                // Stats
                PurchaseStats(isReturnsTab: _tabController.index == 1),

                // Tab bar view
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // Purchases tab
                        PurchaseList(
                          searchQuery: _searchQuery,
                          showCreditOnly: _showCreditOnly,
                          isReturnsTab: false,
                          scrollController: _scrollController,
                          onTap: _onPurchaseTap,
                          onLoadMore: () {},
                        ),

                        // Returns tab
                        PurchaseList(
                          searchQuery: _searchQuery,
                          showCreditOnly: _showCreditOnly,
                          isReturnsTab: true,
                          scrollController: _scrollController,
                          onTap: _onPurchaseTap,
                          onLoadMore: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        floatingActionButton: _buildFloatingActionButton(),
      ),
    );
  }
}
