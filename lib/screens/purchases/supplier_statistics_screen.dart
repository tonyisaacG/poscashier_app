import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/purchase_provider.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/loading_indicator.dart';

class SupplierStatisticsScreen extends StatefulWidget {
  const SupplierStatisticsScreen({super.key});

  @override
  State<SupplierStatisticsScreen> createState() => _SupplierStatisticsScreenState();
}

class _SupplierStatisticsScreenState extends State<SupplierStatisticsScreen> {
  @override
  void initState() {
    super.initState();
    // Load supplier statistics when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSupplierStats();
    });
  }

  Future<void> _loadSupplierStats() async {
    final purchaseProvider = Provider.of<PurchaseProvider>(context, listen: false);
    await purchaseProvider.loadSupplierStatistics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إحصائيات الموردين'),
        centerTitle: true,
      ),
      body: Consumer<PurchaseProvider>(
        builder: (context, purchaseProvider, _) {
          if (purchaseProvider.isSupplierStatsLoading) {
            return const Center(child: LoadingIndicator());
          }

          if (purchaseProvider.supplierStats.isEmpty) {
            return EmptyStateWidget(
              title: 'لا توجد بيانات',
              subtitle: 'لم يتم العثور على إحصائيات للموردين',
              icon: Icons.people_outline,
            );
          }

          if (purchaseProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'حدث خطأ: ${purchaseProvider.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadSupplierStats,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          return _buildStatisticsList(purchaseProvider);
        },
      ),
    );
  }

  Widget _buildStatisticsList(PurchaseProvider purchaseProvider) {
    return RefreshIndicator(
      onRefresh: _loadSupplierStats,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: purchaseProvider.supplierStats.length,
        itemBuilder: (context, index) {
          final stats = purchaseProvider.supplierStats[index];
          return _buildSupplierCard(stats);
        },
      ),
    );
  }

  Widget _buildSupplierCard(Map<String, dynamic> stats) {
    final totalAmount = double.tryParse(stats['TotalAmount'].toString()) ?? 0;
    final totalPaid = double.tryParse(stats['TotalPaid'].toString()) ?? 0;
    final totalRemaining = double.tryParse(stats['TotalRemaining'].toString()) ?? 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Supplier name and purchase count
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  stats['SupplierName'] ?? 'غير معروف',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(
                    '${stats['PurchaseCount']} عملية شراء',
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Theme.of(context).primaryColor,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Total amount
            _buildStatRow('إجمالي المشتريات', _formatCurrency(totalAmount)),
            const SizedBox(height: 8),
            
            // Total paid
            _buildStatRow(
              'المدفوع',
              _formatCurrency(totalPaid),
              color: Colors.green,
            ),
            const SizedBox(height: 8),
            
            // Remaining amount
            _buildStatRow(
              'المتبقي',
              _formatCurrency(totalRemaining),
              color: totalRemaining > 0 ? Colors.orange : Colors.green,
            ),
            
            // Progress indicator
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: totalAmount > 0 ? totalPaid / totalAmount : 0,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                totalRemaining == 0 ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(2)} ج.م';
  }
}

// Add this to your navigation
// Navigator.push(
//   context,
//   MaterialPageRoute(builder: (context) => const SupplierStatisticsScreen()),
// );
