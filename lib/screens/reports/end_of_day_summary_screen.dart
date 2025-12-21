import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pos_cashier/providers/report_provider.dart';

class EndOfDaySummaryScreen extends StatefulWidget {
  const EndOfDaySummaryScreen({super.key});

  @override
  State<EndOfDaySummaryScreen> createState() => _EndOfDaySummaryScreenState();
}

class _EndOfDaySummaryScreenState extends State<EndOfDaySummaryScreen> {
  DateTime _selectedDate = DateTime.now();
  final _dateFormat = intl.DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to avoid calling setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    await context.read<ReportProvider>().loadEndOfDaySummary(date: _selectedDate);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تقرير نهاية اليوم'),
          backgroundColor: Colors.indigo,
          actions: [
            IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: _selectDate,
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadData,
            ),
          ],
        ),
        body: Consumer<ReportProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.error != null) {
              return Center(child: Text('خطأ: ${provider.error}'));
            }

            final summary = provider.endOfDaySummary;
            if (summary == null) {
              return const Center(child: Text('لا توجد بيانات'));
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Date Header
                  Card(
                    color: Colors.indigo,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.white),
                          const SizedBox(width: 12),
                          Column(
                            children: [
                              Text(
                                _dateFormat.format(_selectedDate),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Sales Section
                  _buildSectionCard(
                    title: 'المبيعات',
                    icon: Icons.shopping_cart,
                    color: Colors.green,
                    children: [
                      _buildRow('عدد الفواتير', '${summary['salesCount']}'),
                      _buildRow('إجمالي المبيعات', '${(summary['totalSales'] as num).toStringAsFixed(2)} ج.م'),
                      _buildRow('عدد المرتجعات', '${summary['returnsCount']}', color: Colors.orange),
                      _buildRow('قيمة المرتجعات', '${(summary['totalReturns'] as num).toStringAsFixed(2)} ج.م', color: Colors.orange),
                      const Divider(),
                      _buildRow(
                        'صافي المبيعات',
                        '${(summary['netSales'] as num).toStringAsFixed(2)} ج.م',
                        bold: true,
                        color: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Purchases Section
                  _buildSectionCard(
                    title: 'المشتريات',
                    icon: Icons.local_shipping,
                    color: Colors.blue,
                    children: [
                      _buildRow('عدد الفواتير', '${summary['purchasesCount']}'),
                      _buildRow('إجمالي المشتريات', '${(summary['totalPurchases'] as num).toStringAsFixed(2)} ج.م'),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Expenses Section
                  _buildSectionCard(
                    title: 'المصروفات',
                    icon: Icons.money_off,
                    color: Colors.red,
                    children: [
                      _buildRow('عدد المصروفات', '${summary['expensesCount']}'),
                      _buildRow('إجمالي المصروفات', '${(summary['totalExpenses'] as num).toStringAsFixed(2)} ج.م'),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Profit Section
                  _buildSectionCard(
                    title: 'الأرباح',
                    icon: Icons.trending_up,
                    color: (summary['netProfit'] as num) >= 0 ? Colors.green : Colors.red,
                    children: [
                      _buildRow('تكلفة البضاعة المباعة', '${(summary['cogs'] as num).toStringAsFixed(2)} ج.م'),
                      _buildRow('إجمالي الربح', '${(summary['grossProfit'] as num).toStringAsFixed(2)} ج.م'),
                      _buildRow('المصروفات', '- ${(summary['totalExpenses'] as num).toStringAsFixed(2)} ج.م', color: Colors.red),
                      const Divider(),
                      _buildRow(
                        'صافي الربح',
                        '${(summary['netProfit'] as num).toStringAsFixed(2)} ج.م',
                        bold: true,
                        color: (summary['netProfit'] as num) >= 0 ? Colors.green : Colors.red,
                        fontSize: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Cash Flow Section
                  _buildSectionCard(
                    title: 'التدفق النقدي',
                    icon: Icons.account_balance_wallet,
                    color: Colors.purple,
                    children: [
                      _buildRow('النقد المستلم', '+ ${(summary['cashReceived'] as num).toStringAsFixed(2)} ج.م', color: Colors.green),
                      _buildRow('النقد المدفوع', '- ${(summary['cashPaid'] as num).toStringAsFixed(2)} ج.م', color: Colors.red),
                      const Divider(),
                      _buildRow(
                        'صافي النقدية',
                        '${(summary['netCash'] as num).toStringAsFixed(2)} ج.م',
                        bold: true,
                        color: (summary['netCash'] as num) >= 0 ? Colors.green : Colors.red,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Credit Sales Section
                  if ((summary['creditSalesCount'] as num) > 0)
                    _buildSectionCard(
                      title: 'المبيعات الآجلة',
                      icon: Icons.credit_card,
                      color: Colors.orange,
                      children: [
                        _buildRow('عدد الفواتير الآجلة', '${summary['creditSalesCount']}'),
                        _buildRow(
                          'إجمالي المستحقات',
                          '${(summary['creditSalesAmount'] as num).toStringAsFixed(2)} ج.م',
                          color: Colors.orange,
                          bold: true,
                        ),
                      ],
                    ),
                  const SizedBox(height: 24),

                  // Quick Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickSummaryCard(
                          'صافي المبيعات',
                          '${(summary['netSales'] as num).toStringAsFixed(0)}',
                          Icons.shopping_cart,
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickSummaryCard(
                          'صافي الربح',
                          '${(summary['netProfit'] as num).toStringAsFixed(0)}',
                          Icons.trending_up,
                          (summary['netProfit'] as num) >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickSummaryCard(
                          'صافي النقدية',
                          '${(summary['netCash'] as num).toStringAsFixed(0)}',
                          Icons.account_balance_wallet,
                          (summary['netCash'] as num) >= 0 ? Colors.purple : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Card(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {Color? color, bool bold = false, double fontSize = 14}) {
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
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSummaryCard(String label, String value, IconData icon, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
