import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/providers/report_provider.dart';

class ProfitPerInvoiceScreen extends StatefulWidget {
  const ProfitPerInvoiceScreen({super.key});

  @override
  State<ProfitPerInvoiceScreen> createState() => _ProfitPerInvoiceScreenState();
}

class _ProfitPerInvoiceScreenState extends State<ProfitPerInvoiceScreen> {
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );
  final _dateFormat = intl.DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ReportProvider>().loadProfitPerInvoice(
      startDate: _dateRange.start,
      endDate: _dateRange.end,
    );
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ربح كل فاتورة'),
          backgroundColor: Colors.green,
          actions: [
            IconButton(
              icon: const Icon(Icons.date_range),
              onPressed: _selectDateRange,
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadData,
            ),
          ],
        ),
        body: Column(
          children: [
            // Date Range Card
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      'من ${_dateFormat.format(_dateRange.start)} إلى ${_dateFormat.format(_dateRange.end)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _selectDateRange,
                      child: const Text('تغيير'),
                    ),
                  ],
                ),
              ),
            ),

            // Invoices List
            Expanded(
              child: Consumer<ReportProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.error != null) {
                    return Center(child: Text('خطأ: ${provider.error}'));
                  }

                  final invoices = provider.profitPerInvoice;
                  if (invoices.isEmpty) {
                    return const Center(
                      child: Text('لا توجد فواتير في هذه الفترة'),
                    );
                  }

                  // Calculate totals
                  final totalSales = invoices.fold<double>(
                    0, (sum, i) => sum + ((i['totalSales'] as num?)?.toDouble() ?? 0),
                  );
                  final totalProfit = invoices.fold<double>(
                    0, (sum, i) => sum + ((i['profit'] as num?)?.toDouble() ?? 0),
                  );

                  return Column(
                    children: [
                      // Summary Card
                      Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: Colors.green.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildSummaryItem(
                                'عدد الفواتير',
                                '${invoices.length}',
                                Icons.receipt,
                              ),
                              _buildSummaryItem(
                                'إجمالي المبيعات',
                                '${totalSales.toStringAsFixed(2)} ج.م',
                                Icons.attach_money,
                              ),
                              _buildSummaryItem(
                                'إجمالي الربح',
                                '${totalProfit.toStringAsFixed(2)} ج.م',
                                Icons.trending_up,
                                color: totalProfit >= 0 ? Colors.green : Colors.red,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // List
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: invoices.length,
                          itemBuilder: (context, index) {
                            final invoice = invoices[index];
                            final invoiceId = invoice['invoiceId']?.toString() ?? '';
                            final date = invoice['date']?.toString() ?? '';
                            final customerName = invoice['customerName']?.toString() ?? 'عميل نقدي';
                            final sales = (invoice['totalSales'] as num?)?.toDouble() ?? 0;
                            final cost = (invoice['totalCost'] as num?)?.toDouble() ?? 0;
                            final profit = (invoice['profit'] as num?)?.toDouble() ?? 0;
                            final profitMargin = sales > 0 ? (profit / sales * 100) : 0.0;

                            final isProfit = profit >= 0;
                            final profitColor = isProfit ? Colors.green : Colors.red;

                            return Card(
                              child: ExpansionTile(
                                leading: CircleAvatar(
                                  backgroundColor: profitColor.withOpacity(0.1),
                                  child: Text(
                                    '#$invoiceId',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: profitColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  customerName,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(date),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${profit.toStringAsFixed(2)} ج.م',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: profitColor,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      '${profitMargin.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: profitColor,
                                      ),
                                    ),
                                  ],
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      children: [
                                        _buildDetailRow('إجمالي المبيعات', '${sales.toStringAsFixed(2)} ج.م'),
                                        _buildDetailRow('تكلفة البضاعة', '${cost.toStringAsFixed(2)} ج.م'),
                                        const Divider(),
                                        _buildDetailRow(
                                          'صافي الربح',
                                          '${profit.toStringAsFixed(2)} ج.م',
                                          color: profitColor,
                                          bold: true,
                                        ),
                                        _buildDetailRow(
                                          'هامش الربح',
                                          '${profitMargin.toStringAsFixed(1)}%',
                                          color: profitColor,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, {Color? color}) {
    return Column(
      children: [
        Icon(icon, color: color ?? Colors.green, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
