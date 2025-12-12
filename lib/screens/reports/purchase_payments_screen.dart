import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/providers/report_provider.dart';

class PurchasePaymentsScreen extends StatefulWidget {
  const PurchasePaymentsScreen({super.key});

  @override
  State<PurchasePaymentsScreen> createState() => _PurchasePaymentsScreenState();
}

class _PurchasePaymentsScreenState extends State<PurchasePaymentsScreen> {
  final _numberFormat = intl.NumberFormat.currency(symbol: 'ر.س', decimalDigits: 2);
  final _dateFormat = intl.DateFormat('yyyy-MM-dd');
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );
  String _filterType = 'all'; // 'all', 'paid', 'unpaid', 'overdue'

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ReportProvider>().loadPurchasePaymentsReport(
          startDate: _dateRange.start,
          endDate: _dateRange.end,
        );
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      initialDateRange: _dateRange,
    );

    if (picked != null && picked != _dateRange) {
      setState(() {
        _dateRange = picked;
        _loadData();
      });
    }
  }

  List<Map<String, dynamic>> _filterPayments(List<Map<String, dynamic>> payments) {
    final now = DateTime.now();
    return payments.where((payment) {
      final isPaid = (payment['paidAmount'] as num) >= (payment['totalAmount'] as num);
      
      switch (_filterType) {
        case 'paid':
          return isPaid;
        case 'unpaid':
          return !isPaid;
        case 'all':
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مدفوعات المشتريات'),
        actions: [
          // Filter Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 14.0),
            child: DropdownButton<String>(
              value: _filterType,
              dropdownColor: Theme.of(context).cardColor,
              items: const [
                DropdownMenuItem(
                  value: 'all',
                  child: Text('الكل'),
                ),
                DropdownMenuItem(
                  value: 'paid',
                  child: Text('مدفوع'),
                ),
                DropdownMenuItem(
                  value: 'unpaid',
                  child: Text('غير مدفوع'),
                ),
              ],
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _filterType = newValue;
                  });
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: () => _selectDateRange(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Consumer<ReportProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.purchasePayments.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('حدث خطأ: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          final filteredPayments = _filterPayments(provider.purchasePayments);
          
          if (filteredPayments.isEmpty) {
            return const Center(child: Text('لا توجد مدفوعات متطابقة مع الفلتر'));
          }

          // Calculate totals
          final totalAmount = filteredPayments.fold<double>(
            0,
            (sum, item) => sum + (item['totalAmount'] as num).toDouble(),
          );
          
          final totalPaid = filteredPayments.fold<double>(
            0,
            (sum, item) => sum + (item['paidAmount'] as num).toDouble(),
          );
          
          final totalDue = totalAmount - totalPaid;

          return Column(
            children: [
              // Summary Cards
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      _buildSummaryCard(
                        'إجمالي الفواتير',
                        _numberFormat.format(totalAmount),
                        Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      _buildSummaryCard(
                        'المدفوع',
                        _numberFormat.format(totalPaid),
                        Colors.green,
                      ),
                      const SizedBox(width: 8),
                      _buildSummaryCard(
                        'المتبقي',
                        _numberFormat.format(totalDue),
                        totalDue > 0 ? Colors.orange : Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
              // Data Table
              Expanded(
                child: ListView.builder(
                  itemCount: filteredPayments.length,
                  itemBuilder: (context, index) {
                    final payment = filteredPayments[index];
                    final isPaid = (payment['paidAmount'] as num) >= (payment['totalAmount'] as num);
                    final remainingAmount = (payment['totalAmount'] as num).toDouble() - 
                                         (payment['paidAmount'] as num).toDouble();

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      color: isPaid 
                          ? Colors.green.withOpacity(0.05)
                          : null,
                      child: ListTile(
                        title: Text(
                          payment['supplierName'] ?? 'مورد',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('التاريخ: ${_dateFormat.format(DateTime.parse(payment['date']))}'),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: (payment['paidAmount'] as num).toDouble() / 
                                    (payment['totalAmount'] as num).toDouble(),
                              backgroundColor: Colors.grey[200],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isPaid ? Colors.green : Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _numberFormat.format(payment['totalAmount']),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'مدفوع: ${_numberFormat.format(payment['paidAmount'])}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            if (!isPaid)
                              Text(
                                'متبقي: ${_numberFormat.format(remainingAmount)}',
                                style: const TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                        onTap: () {
                          _showPaymentDetails(context, payment);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implement record payment
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('سيتم تنفيذ وظيفة تسديد الدفعة لاحقًا')),
          );
        },
        child: const Icon(Icons.payment),
      ),
    );
  }

  void _showPaymentDetails(BuildContext context, Map<String, dynamic> payment) {
    final dueDate = DateTime.tryParse(payment['dueDate'] ?? '');
    final isOverdue = dueDate != null && dueDate.isBefore(DateTime.now());
    final isPaid = payment['paidAmount'] >= payment['totalAmount'];
    final remainingAmount = (payment['totalAmount'] as num).toDouble() - 
                          (payment['paidAmount'] as num).toDouble();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تفاصيل الدفع'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('المورد', payment['supplierName'] ?? 'غير معروف'),
              _buildDetailRow('التاريخ', _dateFormat.format(DateTime.parse(payment['date']))),
              const Divider(),
              _buildDetailRow('إجمالي الفاتورة', _numberFormat.format(payment['totalAmount'])),
              _buildDetailRow('المدفوع', _numberFormat.format(payment['paidAmount'])),
              _buildDetailRow(
                'المتبقي',
                _numberFormat.format(remainingAmount),
                isPaid ? null : Colors.orange,
              ),
              const Divider(),
              if (payment['notes'] != null && payment['notes'].isNotEmpty)
                _buildDetailRow('ملاحظات', payment['notes']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
          if (!isPaid)
            ElevatedButton(
              onPressed: () {
                // TODO: Implement record payment
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('سيتم تنفيذ وظيفة تسديد الدفعة لاحقًا')),
                );
              },
              child: const Text('تسديد الدفعة'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Container(
      width: 150,
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.left,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
