// lib/screens/purchases/purchase_details_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/purchase.dart';
import '../../providers/purchase_provider.dart';
import 'widgets/purchase_details/purchase_info_card.dart';
import 'widgets/purchase_details/purchase_items_card.dart';
import 'widgets/purchase_details/purchase_summary_card.dart';
import 'widgets/purchase_details/payments_list.dart';
import 'widgets/purchase_details/add_payment_dialog.dart';

class PurchaseDetailsScreen extends StatefulWidget {
  final int purchaseId;

  const PurchaseDetailsScreen({super.key, required this.purchaseId});

  @override
  State<PurchaseDetailsScreen> createState() => _PurchaseDetailsScreenState();
}

class _PurchaseDetailsScreenState extends State<PurchaseDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Purchase? _purchaseDetails;
  List<PurchasePayment> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDetails() async {
    setState(() => _isLoading = true);

    final provider = context.read<PurchaseProvider>();
    final details = await provider.getPurchaseById(widget.purchaseId);
    final payments = await provider.getPurchasePayments(widget.purchaseId);

    setState(() {
      _purchaseDetails = details;
      _payments = payments;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    final isReturn = _purchaseDetails?.isReturn ?? false;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_purchaseDetails == null
              ? 'جاري التحميل...'
              : (isReturn ? 'تفاصيل المرتجع' : 'تفاصيل فاتورة الشراء')),
          backgroundColor: isReturn ? Colors.deepOrange : Colors.blue,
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
              onPressed: _isLoading || _payments.isEmpty ? null : _exportPaymentsToExcel,
              tooltip: 'تصدير الدفعات',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _isLoading ? null : () => _confirmDelete(),
              tooltip: 'حذف',
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(left: 8.0, right: 16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildDetailsTab(_purchaseDetails!),
                  _buildPaymentsTab(_purchaseDetails!),
                ],
              ),
        floatingActionButton: !isReturn && !(_purchaseDetails!.isPaid)
            ? FloatingActionButton.extended(
                onPressed: _isLoading
                    ? null
                    : () => _showAddPaymentDialog(_purchaseDetails!),
                backgroundColor: Colors.green,
                icon: const Icon(Icons.payment),
                label: const Text('إضافة دفعة'),
              )
            : null,
      ),
    );
  }

  Widget _buildDetailsTab(Purchase purchase) {
    return RefreshIndicator(
      onRefresh: _loadDetails,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PurchaseInfoCard(purchase: purchase),
          const SizedBox(height: 16),
          PurchaseItemsCard(purchase: purchase),
          const SizedBox(height: 16),
          PurchaseSummaryCard(
            purchase: purchase,
            isReturn: purchase.isReturn,
            onAddPayment: () => _showAddPaymentDialog(purchase),
          ),
          const SizedBox(height: 16),
          _buildInvoiceImageCard(purchase),
        ],
      ),
    );
  }

  Widget _buildInvoiceImageCard(Purchase purchase) {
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
                    if (purchase.imagePath != null)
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
            if (purchase.imagePath != null && File(purchase.imagePath!).existsSync())
              GestureDetector(
                onTap: () => _showFullImage(purchase.imagePath!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(purchase.imagePath!),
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
        // Copy image to app's documents directory
        final directory = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final newPath = '${directory.path}/invoice_${widget.purchaseId}_$timestamp.jpg';
        
        final file = File(pickedFile.path);
        await file.copy(newPath);

        // Update in database
        final provider = context.read<PurchaseProvider>();
        final success = await provider.updatePurchaseImage(widget.purchaseId, newPath);

        if (success && mounted) {
          await _loadDetails();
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
      // Delete file if exists
      if (_purchaseDetails?.imagePath != null) {
        try {
          final file = File(_purchaseDetails!.imagePath!);
          if (await file.exists()) {
            await file.delete();
          }
        } catch (_) {}
      }

      // Update in database
      final provider = context.read<PurchaseProvider>();
      final success = await provider.updatePurchaseImage(widget.purchaseId, null);

      if (success && mounted) {
        await _loadDetails();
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


  Widget _buildPaymentsTab(Purchase purchase) {
    return RefreshIndicator(
      onRefresh: _loadDetails,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PaymentsList(
            payments: _payments,
            remainingAmount: purchase.remainingAmount,
            isReturn: purchase.isReturn,
            onDeletePayment: (payment, index) =>
                _confirmDeletePayment(payment, index),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPaymentsToExcel() async {
    if (_purchaseDetails == null || _payments.isEmpty) return;

    try {
      final excel = Excel.createExcel();
      final sheet = excel['دفعات الفاتورة'];

      // Add invoice info header
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value = 
          TextCellValue('رقم الفاتورة: ${_purchaseDetails!.id}');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1)).value = 
          TextCellValue('المورد: ${_purchaseDetails!.supplierName ?? "غير محدد"}');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 2)).value = 
          TextCellValue('إجمالي الفاتورة: ${_purchaseDetails!.totalAmount.toStringAsFixed(2)}');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 3)).value = 
          TextCellValue('المتبقي: ${_purchaseDetails!.remainingAmount.toStringAsFixed(2)}');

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
      final filePath = '${directory.path}/payments_invoice_${_purchaseDetails!.id}_$timestamp.xlsx';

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

  Future<void> _showAddPaymentDialog(Purchase purchase) async {
    if (_isLoading) return;

    await showDialog(
      context: context,
      builder: (context) => AddPaymentDialog(
        purchaseId: purchase.id!,
        remainingAmount: purchase.remainingAmount,
        onPaymentAdded: _loadDetails,
      ),
    );
  }

  Future<void> _confirmDelete() async {
    if (_isLoading) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
          'هل أنت متأكد من حذف ${_purchaseDetails!.isReturn ? "فاتورة المرتجع" : "فاتورة الشراء"} رقم #${widget.purchaseId}؟\n\nسيتم استرجاع الكميات إلى المخزون.',
        ),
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
      setState(() => _isLoading = true);

      try {
        final provider = context.read<PurchaseProvider>();
        final success = await provider.deletePurchase(_purchaseDetails!.id!);

        if (success && mounted) {
          if (mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم الحذف بنجاح'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.error ?? 'حدث خطأ أثناء الحذف'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('حدث خطأ غير متوقع'),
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
  }

  Future<void> _confirmDeletePayment(PurchasePayment payment, int index) async {
    if (_isLoading) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد حذف الدفعة'),
        content: const Text('هل أنت متأكد من حذف هذه الدفعة؟'),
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
      setState(() => _isLoading = true);

      try {
        final provider = context.read<PurchaseProvider>();
        final success = await provider.deletePayment(payment.id!);

        if (success && mounted) {
          setState(() {
            _payments.removeAt(index);
          });

          // Reload purchase details to update remaining amount
          await _loadDetails();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم حذف الدفعة بنجاح'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.error ?? 'حدث خطأ أثناء حذف الدفعة'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('حدث خطأ غير متوقع'),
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
  }
}
