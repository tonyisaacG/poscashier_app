import 'package:flutter/material.dart';
import 'package:pos_cashier/models/sale.dart';

class SaleList extends StatelessWidget {
  final List<Sale> sales;
  final bool isLoading;
  final bool isReturnTab;
  final String searchQuery;
  final VoidCallback? onRefresh;
  final Function(Sale)? onTap;

  const SaleList({
    super.key,
    required this.sales,
    this.isLoading = false,
    this.isReturnTab = false,
    this.searchQuery = '',
    this.onRefresh,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (sales.isEmpty) {
      return _buildEmptyState();
    }

    final filteredSales = _filterSales(sales, searchQuery);

    if (filteredSales.isEmpty) {
      return _buildNoResultsState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        onRefresh?.call();
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: filteredSales.length,
        itemBuilder: (context, index) {
          final sale = filteredSales[index];
          return _buildSaleCard(context, sale);
        },
      ),
    );
  }

  Widget _buildSaleCard(BuildContext context, Sale sale) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text('فاتورة #${sale.id}'),
        subtitle: Text(sale.customerName ?? 'عميل نقدي'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${sale.totalAmount?.toStringAsFixed(2) ?? '0.00'} ج.م',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 2),
            _buildStatusChip(sale),
          ],
        ),
        onTap: () => onTap?.call(sale),
      ),
    );
  }

  Widget _buildStatusChip(Sale sale) {
    final isPaid = sale.remainingAmount != null && sale.remainingAmount! <= 0;
    final paidAmount = (sale.totalAmount ?? 0) - (sale.remainingAmount ?? 0);
    
    String statusText;
    Color statusColor;
    
    if (isPaid) {
      statusText = 'مدفوع بالكامل';
      statusColor = Colors.green;
    } else if (paidAmount > 0) {
      statusText = 'مدفوع جزئياً';
      statusColor = Colors.orange;
    } else {
      statusText = 'غير مدفوع';
      statusColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: statusColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  List<Sale> _filterSales(List<Sale> sales, String query) {
    if (query.isEmpty) return sales;
    
    final lowerQuery = query.toLowerCase();
    return sales.where((sale) {
      return sale.id.toString().contains(lowerQuery) ||
          (sale.customerName?.toLowerCase().contains(lowerQuery) ?? false) ||
          (sale.totalAmount?.toString().contains(lowerQuery) ?? false);
    }).toList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            isReturnTab ? 'لا توجد مرتجعات مبيعات' : 'لا توجد مبيعات',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isReturnTab
                ? 'اضغط على زر + لإضافة مرتجع مبيعات جديد'
                : 'اضغط على زر + لإضافة فاتورة مبيعات جديدة',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'لا توجد نتائج',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'لا توجد فواتير تطابق بحثك',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
