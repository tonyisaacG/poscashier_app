import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/providers/report_provider.dart';
import 'package:intl/intl.dart' as intl;

class CashFlowScreen extends StatefulWidget {
  const CashFlowScreen({super.key});

  @override
  State<CashFlowScreen> createState() => _CashFlowScreenState();
}

class _CashFlowScreenState extends State<CashFlowScreen> {
  DateTime _selectedDate = DateTime.now();
  final _dateFormat = intl.DateFormat('yyyy-MM-dd');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تقرير التدفق النقدي اليومي'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      body: Consumer<ReportProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Text('حدث خطأ: ${provider.error}'),
            );
          }

          final cashFlow = provider.cashFlow;
          
          if (cashFlow == null) {
             return const Center(child: Text('لا توجد بيانات متاحة'));
          }
          
          final transactions = (cashFlow['transactions'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
          final totalIncome = (cashFlow['totalIncome'] as num?)?.toDouble() ?? 0.0;
          final totalOutflow = (cashFlow['totalOutflow'] as num?)?.toDouble() ?? 0.0;
          final netCashFlow = (cashFlow['netCashFlow'] as num?)?.toDouble() ?? 0.0;
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text('ملخص التدفق النقدي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        _buildSummaryRow('إجمالي الإيرادات', totalIncome, isPositive: true),
                        _buildSummaryRow('إجمالي المصروفات', totalOutflow, isPositive: false),
                        const Divider(),
                        _buildSummaryRow('صافي التدفق النقدي', netCashFlow, isBold: true, isPositive: netCashFlow >= 0),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('العمليات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (transactions.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: Text('لا توجد عمليات لهذا اليوم')),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final transaction = transactions[index];
                      final amount = (transaction['amount'] as num).toStringAsFixed(2);
                      final date = transaction['date']?.toString() ?? DateTime.now().toIso8601String();
                      final type = transaction['type']?.toString();
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8.0),
                        child: ListTile(
                          title: Text(transaction['description']?.toString() ?? ''),
                          subtitle: Text(_dateFormat.format(DateTime.tryParse(date) ?? DateTime.now())),
                          trailing: Text(
                            '$amount ر.س',
                            style: TextStyle(
                              color: type == 'Income' ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryRow(String label, dynamic value, {bool isPositive = true, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
            ),
          ),
          Text(
            '${(value as num).toStringAsFixed(2)} ر.س',
            style: TextStyle(
              color: isBold 
                  ? (isPositive ? Colors.green : Colors.red)
                  : (isPositive ? Colors.green : Colors.red),
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2101),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        context.read<ReportProvider>().loadCashFlow(_selectedDate);
      });
    }
  }
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().loadCashFlow(_selectedDate);
    });
  }
}
