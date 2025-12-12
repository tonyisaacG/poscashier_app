import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/providers/report_provider.dart';

class MonthlySalesComparisonScreen extends StatefulWidget {
  const MonthlySalesComparisonScreen({super.key});

  @override
  State<MonthlySalesComparisonScreen> createState() => _MonthlySalesComparisonScreenState();
}

class _MonthlySalesComparisonScreenState extends State<MonthlySalesComparisonScreen> {
  int _selectedMonths = 6;
  final List<int> _monthOptions = [3, 6, 12];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ReportProvider>().loadMonthlySalesComparison(months: _selectedMonths);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مقارنة المبيعات الشهرية'),
          backgroundColor: Colors.blue,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadData,
            ),
          ],
        ),
        body: Column(
          children: [
            // Filter Card
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text(
                      'عرض آخر:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 16),
                    SegmentedButton<int>(
                      segments: _monthOptions.map((m) {
                        return ButtonSegment(
                          value: m,
                          label: Text('$m أشهر'),
                        );
                      }).toList(),
                      selected: {_selectedMonths},
                      onSelectionChanged: (selection) {
                        setState(() => _selectedMonths = selection.first);
                        _loadData();
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Data
            Expanded(
              child: Consumer<ReportProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.error != null) {
                    return Center(child: Text('خطأ: ${provider.error}'));
                  }

                  final months = provider.monthlySalesComparison;
                  if (months.isEmpty) {
                    return const Center(child: Text('لا توجد بيانات'));
                  }

                  // Calculate totals
                  final totalSales = months.fold<double>(
                    0, (sum, m) => sum + ((m['totalSales'] as num?)?.toDouble() ?? 0),
                  );
                  final totalProfit = months.fold<double>(
                    0, (sum, m) => sum + ((m['profit'] as num?)?.toDouble() ?? 0),
                  );
                  final avgMonthlySales = totalSales / months.length;

                  return Column(
                    children: [
                      // Summary Cards
                      Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: Colors.blue.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildSummaryItem(
                                'إجمالي المبيعات',
                                '${totalSales.toStringAsFixed(0)} ج.م',
                                Icons.attach_money,
                              ),
                              _buildSummaryItem(
                                'إجمالي الربح',
                                '${totalProfit.toStringAsFixed(0)} ج.م',
                                Icons.trending_up,
                                color: Colors.green,
                              ),
                              _buildSummaryItem(
                                'متوسط الشهر',
                                '${avgMonthlySales.toStringAsFixed(0)} ج.م',
                                Icons.bar_chart,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Monthly List
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: months.length,
                          itemBuilder: (context, index) {
                            final month = months[index];
                            final monthName = month['month']?.toString() ?? '';
                            final salesCount = month['salesCount'] ?? 0;
                            final sales = (month['totalSales'] as num?)?.toDouble() ?? 0;
                            final profit = (month['profit'] as num?)?.toDouble() ?? 0;
                            final growth = (month['growth'] as num?)?.toDouble() ?? 0;

                            final isGrowth = growth >= 0;
                            final growthColor = isGrowth ? Colors.green : Colors.red;

                            // Calculate bar width
                            final maxSales = months.fold<double>(
                              0, (max, m) {
                                final s = (m['totalSales'] as num?)?.toDouble() ?? 0;
                                return s > max ? s : max;
                              },
                            );
                            final barWidth = maxSales > 0 ? (sales / maxSales) : 0.0;

                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Header
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          monthName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                        if (index < months.length - 1)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: growthColor.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  isGrowth ? Icons.arrow_upward : Icons.arrow_downward,
                                                  size: 14,
                                                  color: growthColor,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${growth.abs().toStringAsFixed(1)}%',
                                                  style: TextStyle(
                                                    color: growthColor,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    // Progress Bar
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: barWidth,
                                        backgroundColor: Colors.grey.shade200,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.blue.shade400,
                                        ),
                                        minHeight: 8,
                                      ),
                                    ),
                                    const SizedBox(height: 12),

                                    // Details
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        _buildDetailItem('الفواتير', '$salesCount'),
                                        _buildDetailItem('المبيعات', '${sales.toStringAsFixed(0)} ج.م'),
                                        _buildDetailItem(
                                          'الربح',
                                          '${profit.toStringAsFixed(0)} ج.م',
                                          color: profit >= 0 ? Colors.green : Colors.red,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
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
        Icon(icon, color: color ?? Colors.blue, size: 24),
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

  Widget _buildDetailItem(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}
