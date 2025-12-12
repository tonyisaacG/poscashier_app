// lib/screens/sales/sale_details_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:pos_cashier/providers/sale_provider.dart';
import 'package:pos_cashier/screens/sales/widgets/sale_details/sale_info_card.dart';
import 'package:pos_cashier/screens/sales/widgets/sale_details/sale_items_card.dart';
import 'package:pos_cashier/screens/sales/widgets/sale_details/sale_payments_card.dart';
import 'package:pos_cashier/screens/sales/widgets/sale_details/add_payment_dialog.dart';

class SaleDetailsScreen extends StatefulWidget {
  final int saleId;

  const SaleDetailsScreen({
    super.key,
    required this.saleId,
  });

  @override
  State<SaleDetailsScreen> createState() => _SaleDetailsScreenState();
}

class _SaleDetailsScreenState extends State<SaleDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Sale? _sale;
  List<SalePayment> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadSale();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSale() async {
    setState(() => _isLoading = true);
    try {
      final saleProvider = context.read<SaleProvider>();
      final sale = await saleProvider.getSaleById(widget.saleId);
      final payments = await saleProvider.getSalePayments(widget.saleId);
      if (mounted) {
        setState(() {
          _sale = sale;
          _payments = payments;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading sale: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showAddPaymentDialog() async {
    if (_sale == null) return;
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AddPaymentDialog(sale: _sale!),
    );

    if (result == true && mounted) {
      await _loadSale();
    }
  }

  Future<void> _exportPaymentsToExcel() async {
    if (_sale == null || _payments.isEmpty) return;

    try {
      final excel = Excel.createExcel();
      final sheet = excel['دفعات الفاتورة'];

      // Add invoice info header
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value = 
          TextCellValue('رقم الفاتورة: ${_sale!.id}');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1)).value = 
          TextCellValue('العميل: ${_sale!.customerName ?? "غير محدد"}');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 2)).value = 
          TextCellValue('إجمالي الفاتورة: ${_sale!.totalAmount?.toStringAsFixed(2)}');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 3)).value = 
          TextCellValue('المتبقي: ${_sale!.remainingAmount?.toStringAsFixed(2)}');

      // Add headers
      final headers = ['رقم الدفعة', 'التاريخ', 'المبلغ', 'طريقة الدفع', 'الملاحظات'];
      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 5));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.green,
          fontColorHex: ExcelColor.white,
        );
      }

      // Add payment data
      final dateFormat = intl.DateFormat('yyyy-MM-dd HH:mm');
      for (var i = 0; i < _payments.length; i++) {
        final payment = _payments[i];
        final rowIndex = i + 6;

        final rowData = [
          payment.id?.toString() ?? '',
          dateFormat.format(payment.date),
          payment.amount.toStringAsFixed(2),
          payment.paymentMethod,
          payment.notes ?? '',
        ];

        for (var j = 0; j < rowData.length; j++) {
          sheet.cell(CellIndex.indexByColumnRow(columnIndex: j, rowIndex: rowIndex)).value = 
              TextCellValue(rowData[j]);
        }
      }

      // Add summary row
      final totalPaid = _payments.fold(0.0, (sum, p) => sum + p.amount);
      final summaryRow = _payments.length + 7;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: summaryRow)).value = 
          TextCellValue('إجمالي المدفوع:');
      final totalCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: summaryRow));
      totalCell.value = TextCellValue(totalPaid.toStringAsFixed(2));
      totalCell.cellStyle = CellStyle(bold: true);

      // Auto-fit columns
      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, 18);
      }

      // Save file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = intl.DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/sale_payments_${_sale!.id}_$timestamp.xlsx';

      final fileBytes = excel.save();
      if (fileBytes != null) {
        final file = File(filePath);
        await file.writeAsBytes(fileBytes);

        if (mounted) {
          final shouldShare = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('تم التصدير بنجاح'),
              content: Text('تم حفظ ملف الدفعات في:\n$filePath'),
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
            content: Text('خطأ في تصدير الدفعات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final directory = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final newPath = '${directory.path}/sale_invoice_${widget.saleId}_$timestamp.jpg';
        
        final file = File(pickedFile.path);
        await file.copy(newPath);

        final provider = context.read<SaleProvider>();
        final success = await provider.updateSaleImage(widget.saleId, newPath);

        if (success && mounted) {
          await _loadSale();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حفظ الصورة بنجاح'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في اختيار الصورة: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _removeImage() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الصورة'),
        content: const Text('هل أنت متأكد من حذف صورة الفاتورة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (_sale?.imagePath != null) {
        try {
          final file = File(_sale!.imagePath!);
          if (await file.exists()) {
            await file.delete();
          }
        } catch (_) {}
      }

      final provider = context.read<SaleProvider>();
      final success = await provider.updateSaleImage(widget.saleId, null);

      if (success && mounted) {
        await _loadSale();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الصورة'), backgroundColor: Colors.green),
        );
      }
    }
  }

  void _showFullImage(String imagePath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('صورة الفاتورة'),
            backgroundColor: Colors.black,
          ),
          backgroundColor: Colors.black,
          body: InteractiveViewer(
            child: Center(
              child: Image.file(File(imagePath)),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteSale() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذه الفاتورة؟ سيتم استرجاع الكميات للمخزون.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<SaleProvider>().deleteSale(widget.saleId);
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حذف الفاتورة بنجاح'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('خطأ في الحذف: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReturn = _sale?.isReturn ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isLoading ? 'جاري التحميل...' : (isReturn ? 'تفاصيل المرتجع' : 'تفاصيل فاتورة البيع')),
        backgroundColor: isReturn ? Colors.orange : Colors.green,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.info_outline), text: 'التفاصيل'),
            Tab(icon: Icon(Icons.payment), text: 'الدفعات'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _payments.isEmpty ? null : _exportPaymentsToExcel,
            tooltip: 'تصدير الدفعات',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _isLoading ? null : _deleteSale,
            tooltip: 'حذف',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sale == null
              ? const Center(child: Text('الفاتورة غير موجودة'))
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildDetailsTab(),
                    _buildPaymentsTab(),
                  ],
                ),
      floatingActionButton: _sale != null && !_sale!.isReturn && (_sale!.remainingAmount ?? 0) > 0
          ? FloatingActionButton.extended(
              onPressed: _showAddPaymentDialog,
              icon: const Icon(Icons.payment),
              label: const Text('إضافة دفعة'),
            )
          : null,
    );
  }

  Widget _buildDetailsTab() {
    return RefreshIndicator(
      onRefresh: _loadSale,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SaleInfoCard(sale: _sale!),
            const SizedBox(height: 16),
            SaleItemsCard(sale: _sale!),
            const SizedBox(height: 16),
            _buildInvoiceImageCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentsTab() {
    return RefreshIndicator(
      onRefresh: _loadSale,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SalePaymentsCard(
          sale: _sale!,
          isLoading: false,
          onAddPayment: _showAddPaymentDialog,
        ),
      ),
    );
  }

  Widget _buildInvoiceImageCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'صورة الفاتورة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.camera_alt, color: Colors.blue),
                      onPressed: () => _pickImage(ImageSource.camera),
                      tooltip: 'التقاط صورة',
                    ),
                    IconButton(
                      icon: const Icon(Icons.photo_library, color: Colors.green),
                      onPressed: () => _pickImage(ImageSource.gallery),
                      tooltip: 'اختيار من المعرض',
                    ),
                    if (_sale?.imagePath != null)
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: _removeImage,
                        tooltip: 'حذف الصورة',
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_sale?.imagePath != null && File(_sale!.imagePath!).existsSync())
              GestureDetector(
                onTap: () => _showFullImage(_sale!.imagePath!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(_sale!.imagePath!),
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('لا توجد صورة', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
