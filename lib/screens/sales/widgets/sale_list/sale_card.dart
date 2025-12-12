import 'package:flutter/material.dart';
import 'package:pos_cashier/models/sale.dart';
import 'package:pos_cashier/screens/sales/widgets/common/amount_display.dart';
import 'package:pos_cashier/screens/sales/widgets/common/status_badge.dart';

class SaleCard extends StatelessWidget {
  final Sale sale;
  final VoidCallback? onTap;
  final VoidCallback? onAddPayment;

  static const double smallIconSize = 16.0;
  static const BorderRadius defaultBorderRadius = BorderRadius.all(Radius.circular(12));
  static const EdgeInsets cardMargin = EdgeInsets.symmetric(horizontal: 12, vertical: 6);

  const SaleCard({
    super.key,
    required this.sale,
    this.onTap,
    this.onAddPayment,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = '${sale.date?.day ?? '--'}/${sale.date?.month ?? '--'}/${sale.date?.year ?? '--'}';
    final timeStr = '${sale.date?.hour ?? '--'}:${sale.date?.minute.toString().padLeft(2, '0') ?? '--'}';
    final isPaid = (sale.remainingAmount ?? 0) <= 0;
    final paidAmount = (sale.totalAmount ?? 0) - (sale.remainingAmount ?? 0);
    final progressValue = (sale.totalAmount ?? 0) > 0
        ? (paidAmount / (sale.totalAmount ?? 1)).clamp(0.0, 1.0)
        : 0.0;

    final primaryColor = sale.type == SaleType.ReturnSale ? Colors.deepOrange : Colors.green;
    final statusColor = isPaid ? Colors.green : (paidAmount > 0 ? Colors.orange : Colors.red);

    return Card(
      margin: cardMargin,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: defaultBorderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: defaultBorderRadius,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: defaultBorderRadius,
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                primaryColor.withOpacity(0.02),
                primaryColor.withOpacity(0.05),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(sale, primaryColor, dateStr, timeStr),
                if (sale.customerName != null) _buildCustomerInfo(sale, primaryColor),
                const SizedBox(height: 8),
                _buildAmountAndStatus(sale, primaryColor, isPaid, paidAmount, statusColor),
                if (sale.type != SaleType.ReturnSale && paidAmount > 0 && !isPaid)
                  _buildPaymentProgress(progressValue, statusColor, paidAmount),
                if (sale.notes?.isNotEmpty == true) _buildNotesSection(sale.notes!),
                if (onAddPayment != null && sale.type != SaleType.ReturnSale && !isPaid) _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Sale sale, Color primaryColor, String dateStr, String timeStr) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        StatusBadge(
          label: sale.type == SaleType.ReturnSale ? 'مرتجع' : 'فاتورة',
          color: primaryColor,
        ),
        Text(
          '#${sale.id ?? '--'}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        Text(
          '$dateStr - $timeStr',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerInfo(Sale sale, Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(
            Icons.person_outline,
            size: smallIconSize,
            color: primaryColor,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              sale.customerName!,
              style: const TextStyle(fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountAndStatus(
    Sale sale,
    Color primaryColor,
    bool isPaid,
    double paidAmount,
    Color statusColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AmountDisplay(
          amount: sale.totalAmount ?? 0,
          label: 'الإجمالي',
          amountStyle: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (!sale.isReturn)
          AmountDisplay(
            amount: paidAmount,
            label: 'المدفوع',
            amountStyle: TextStyle(
              color: isPaid ? Colors.green : Colors.orange,
              fontWeight: FontWeight.bold,
            ),
          ),
        StatusBadge(
          label: isPaid ? 'مدفوع' : (paidAmount > 0 ? 'جزئي' : 'غير مدفوع'),
          color: statusColor,
        ),
      ],
    );
  }

  Widget _buildPaymentProgress(
      double progressValue, Color statusColor, double paidAmount) {
    return Column(
      children: [
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progressValue,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(statusColor),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: 4),
        Text(
          '${(progressValue * 100).toStringAsFixed(1)}% (${paidAmount.toStringAsFixed(2)} ج.م)',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildNotesSection(String notes) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ملاحظات:',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          Text(
            notes,
            style: const TextStyle(fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onAddPayment,
              icon: const Icon(Icons.payment, size: 18),
              label: const Text('إضافة دفعة'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.visibility, size: 18),
                label: const Text('التفاصيل'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
