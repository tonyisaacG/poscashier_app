import 'package:flutter/material.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:pos_cashier/screens/sales/widgets/common/status_badge.dart';
import 'package:pos_cashier/screens/sales/widgets/common/amount_display.dart';
import 'package:intl/intl.dart';

class SaleInfoCard extends StatelessWidget {
  final Sale sale;
  final DateFormat dateFormat = DateFormat('yyyy/MM/dd hh:mm a');

  SaleInfoCard({
    super.key,
    required this.sale,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPaid = (sale.remainingAmount ?? 0) <= 0;
    final paidAmount = (sale.totalAmount ?? 0) - (sale.remainingAmount ?? 0);
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with ID and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'فاتورة #${sale.id}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                StatusBadge(
                  label: sale.isReturn ? 'مرتجع' : 'بيع',
                  color: sale.isReturn ? Colors.deepOrange : Colors.green,
                ),
              ],
            ),
            const Divider(height: 24),
            
            // Date and Time
            _buildInfoRow(
              icon: Icons.calendar_today,
              label: 'التاريخ',
              value: sale.date != null ? dateFormat.format(sale.date!) : '--/--/----',
            ),
            const SizedBox(height: 8),
            
            // Customer
            _buildInfoRow(
              icon: Icons.person_outline,
              label: 'العميل',
              value: sale.customerName ?? 'عميل نقدي',
            ),
            if (sale.customerPhone != null && sale.customerPhone!.isNotEmpty)
              _buildInfoRow(
                icon: Icons.phone,
                label: 'الهاتف',
                value: sale.customerPhone!,
              ),
            const Divider(height: 24),
            
            // Amounts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AmountDisplay(
                  amount: sale.totalAmount ?? 0,
                  label: 'المجموع',
                ),
                
                if (!sale.isReturn) ...[
                  AmountDisplay(
                    amount: paidAmount,
                    label: 'المدفوع',
                    amountStyle: TextStyle(
                      color: isPaid ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  AmountDisplay(
                    amount: sale.remainingAmount ?? 0,
                    label: 'المتبقي',
                    amountStyle: TextStyle(
                      color: isPaid ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
            
            // Payment Status
            if (!sale.isReturn) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (sale.totalAmount ?? 0) > 0 
                    ? paidAmount / (sale.totalAmount ?? 1) 
                    : 0,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  isPaid ? Colors.green : Colors.orange,
                ),
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    isPaid 
                        ? 'تم السداد بالكامل' 
                        : paidAmount > 0 
                            ? 'مدفوع جزئياً' 
                            : 'غير مدفوع',
                    style: TextStyle(
                      color: isPaid ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
            
            // Notes
            if (sale.notes?.isNotEmpty == true) ...[
              const Divider(height: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملاحظات',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sale.notes!,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
