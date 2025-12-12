import 'package:flutter/material.dart';
import '../../../../models/purchase.dart';

class PurchaseCard extends StatelessWidget {
  final Purchase purchase;
  final bool isReturn;
  final VoidCallback? onTap;
  final VoidCallback? onAddPayment;
  final VoidCallback? onViewDetails;

  static const double smallIconSize = 16.0;
  static const BorderRadius defaultBorderRadius =
      BorderRadius.all(Radius.circular(12));
  static const EdgeInsets cardMargin =
      EdgeInsets.symmetric(horizontal: 12, vertical: 6);

  const PurchaseCard({
    super.key,
    required this.purchase,
    this.isReturn = false,
    this.onTap,
    this.onAddPayment,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final date = purchase.date;
    final dateStr = '${date.day}/${date.month}/${date.year}';
    final timeStr = '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    final isPaid = purchase.remainingAmount <= 0;
    final paidAmount = purchase.totalAmount - purchase.remainingAmount;
    final progressValue = purchase.totalAmount > 0
        ? (paidAmount / purchase.totalAmount).clamp(0.0, 1.0)
        : 0.0;

    final primaryColor = isReturn ? Colors.deepOrange : Colors.blue;
    final statusColor =
        isPaid ? Colors.green : (paidAmount > 0 ? Colors.orange : Colors.red);

    return Card(
      margin: cardMargin,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: defaultBorderRadius),
      child: InkWell(
        onTap: onTap ?? onViewDetails,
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
                _buildHeader(
                    purchase, primaryColor, dateStr, timeStr, isReturn),
                if (purchase.supplierName != null)
                  _buildSupplierInfo(purchase, primaryColor),
                const SizedBox(height: 8),
                _buildAmountAndStatus(purchase, primaryColor, isReturn, isPaid,
                    paidAmount, statusColor),
                if (!isReturn && paidAmount > 0 && !isPaid)
                  _buildPaymentProgress(
                      purchase, progressValue, statusColor, paidAmount),
                if (purchase.notes?.isNotEmpty == true)
                  _buildNotesSection(purchase),
                if (onAddPayment != null && !isReturn && !isPaid)
                  _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Purchase purchase, Color primaryColor, String dateStr,
      String timeStr, bool isReturn) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '#${purchase.id ?? ''} • ${isReturn ? 'مرتجع' : 'فاتورة شراء'}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: primaryColor,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          '$dateStr • $timeStr',
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildSupplierInfo(Purchase purchase, Color primaryColor) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.person_outline,
                size: smallIconSize, color: primaryColor),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                purchase.supplierName!,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAmountAndStatus(Purchase purchase, Color primaryColor,
      bool isReturn, bool isPaid, double paidAmount, Color statusColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${purchase.totalAmount.toStringAsFixed(2)} ج.م',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: primaryColor,
          ),
        ),
        if (!isReturn)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPaid
                      ? Icons.check_circle
                      : (paidAmount > 0 ? Icons.pending : Icons.cancel),
                  size: 14,
                  color: statusColor,
                ),
                const SizedBox(width: 4),
                Text(
                  isPaid
                      ? 'مدفوع بالكامل'
                      : (paidAmount > 0 ? 'مدفوع جزئياً' : 'غير مدفوع'),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPaymentProgress(Purchase purchase, double progressValue,
      Color statusColor, double paidAmount) {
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'مدفوع: ${paidAmount.toStringAsFixed(2)} ج.م',
              style: TextStyle(color: Colors.green[700], fontSize: 12),
            ),
            Text(
              'متبقي: ${purchase.remainingAmount.toStringAsFixed(2)} ج.م',
              style: TextStyle(color: Colors.red[700], fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotesSection(Purchase purchase) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Text(
            purchase.notes!,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (onAddPayment != null)
              TextButton.icon(
                onPressed: onAddPayment,
                icon: const Icon(Icons.payment, size: 16),
                label: const Text('إضافة دفعة'),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            if (onViewDetails != null)
              TextButton.icon(
                onPressed: onViewDetails,
                icon: const Icon(Icons.visibility, size: 16),
                label: const Text('التفاصيل'),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
