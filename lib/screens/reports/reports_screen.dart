import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/providers/report_provider.dart';

// General & Financial
import 'package:pos_cashier/screens/reports/end_of_day_summary_screen.dart';
import 'package:pos_cashier/screens/reports/daily_overview_screen.dart';
import 'package:pos_cashier/screens/reports/cash_flow_screen.dart';
import 'package:pos_cashier/screens/reports/expense_reports_screen.dart';

// Sales
import 'package:pos_cashier/screens/reports/daily_sales_summary_screen.dart';
import 'package:pos_cashier/screens/reports/monthly_sales_comparison_screen.dart';
import 'package:pos_cashier/screens/reports/sales_by_product_screen.dart';
import 'package:pos_cashier/screens/reports/sales_by_payment_type_screen.dart';
import 'package:pos_cashier/screens/reports/sales_returns_screen.dart';
import 'package:pos_cashier/screens/reports/profit_per_invoice_screen.dart';

// Purchases
import 'package:pos_cashier/screens/reports/daily_purchases_summary_screen.dart';
import 'package:pos_cashier/screens/reports/purchase_payments_screen.dart';
import 'package:pos_cashier/screens/reports/top_suppliers_screen.dart';

// Inventory & Products
import 'package:pos_cashier/screens/reports/stock_levels_screen.dart';
import 'package:pos_cashier/screens/reports/stock_valuation_screen.dart';
import 'package:pos_cashier/screens/reports/stock_movement_screen.dart';
import 'package:pos_cashier/screens/reports/low_stock_screen.dart';
import 'package:pos_cashier/screens/reports/top_products_screen.dart';
import 'package:pos_cashier/screens/reports/slow_moving_products_screen.dart';
import 'package:pos_cashier/screens/reports/gross_margin_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    // Load all reports when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().loadAllReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقارير والإحصائيات'),
          backgroundColor: Colors.indigo,
          elevation: 0,
        ),
        body: Container(
          color: Colors.grey[50],
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. General & Financial
              _buildSectionHeader('التقارير العامة والمالية', Icons.account_balance),
              _buildReportTile(
                context,
                title: 'تقرير نهاية اليوم',
                subtitle: 'ملخص شامل للمبيعات والمصروفات والأرباح',
                icon: Icons.today,
                color: Colors.indigo,
                screen: const EndOfDaySummaryScreen(),
              ),
              _buildReportTile(
                context,
                title: 'نظرة عامة يومية',
                subtitle: 'إحصائيات سريعة للأداء اليومي',
                icon: Icons.dashboard,
                color: Colors.blue,
                screen: const DailyOverviewScreen(),
              ),
              _buildReportTile(
                context,
                title: 'التدفق النقدي',
                subtitle: 'حركة النقد الداخل والخارج',
                icon: Icons.money,
                color: Colors.green,
                screen: const CashFlowScreen(),
              ),
              _buildReportTile(
                context,
                title: 'تقارير المصروفات',
                subtitle: 'تحليل المصروفات حسب النوع والتاريخ',
                icon: Icons.money_off,
                color: Colors.red,
                screen: const ExpenseReportsScreen(),
              ),
              const SizedBox(height: 16),

              // 2. Sales Reports
              _buildSectionHeader('تقارير المبيعات', Icons.shopping_cart),
              _buildReportTile(
                context,
                title: 'مقارنة المبيعات الشهرية',
                subtitle: 'تحليل نمو المبيعات شهرياً',
                icon: Icons.bar_chart,
                color: Colors.blue,
                screen: const MonthlySalesComparisonScreen(),
              ),
              _buildReportTile(
                context,
                title: 'ملخص المبيعات اليومية',
                subtitle: 'سجل المبيعات لكل يوم',
                icon: Icons.date_range,
                color: Colors.blueAccent,
                screen: const DailySalesSummaryScreen(),
              ),
              _buildReportTile(
                context,
                title: 'ربح كل فاتورة',
                subtitle: 'تفاصيل الربحية لكل عملية بيع',
                icon: Icons.receipt_long,
                color: Colors.green,
                screen: const ProfitPerInvoiceScreen(),
              ),
              _buildReportTile(
                context,
                title: 'المبيعات حسب المنتج',
                subtitle: 'أداء مبيعات كل منتج',
                icon: Icons.category,
                color: Colors.orange,
                screen: const SalesByProductScreen(),
              ),
               _buildReportTile(
                context,
                title: 'المبيعات حسب الدفع',
                subtitle: 'نقدي، آجل، دفعات جزئية',
                icon: Icons.payment,
                color: Colors.purple,
                screen: const SalesByPaymentTypeScreen(),
              ),
              _buildReportTile(
                context,
                title: 'مرتجعات المبيعات',
                subtitle: 'سجل المرتجعات وأسبابها',
                icon: Icons.assignment_return,
                color: Colors.redAccent,
                screen: const SalesReturnsScreen(),
              ),
              const SizedBox(height: 16),

              // 3. Inventory Reports
              _buildSectionHeader('المخزون والمنتجات', Icons.inventory_2),
              _buildReportTile(
                context,
                title: 'مستويات المخزون',
                subtitle: 'الكميات الحالية لكل المنتجات',
                icon: Icons.inventory,
                color: Colors.teal,
                screen: const StockLevelsScreen(),
              ),
              _buildReportTile(
                context,
                title: 'حركة المخزون',
                subtitle: 'تتبع حركة صنف بالتفصيل',
                icon: Icons.history,
                color: Colors.teal,
                screen: const StockMovementScreen(),
              ),
              _buildReportTile(
                context,
                title: 'هامش الربح',
                subtitle: 'نسبة ربحية كل منتج',
                icon: Icons.percent,
                color: Colors.purple,
                screen: const GrossMarginScreen(),
              ),
              _buildReportTile(
                context,
                title: 'تقييم المخزون',
                subtitle: 'القيمة المالية للبضاعة الموجودة',
                icon: Icons.assessment,
                color: Colors.indigo,
                screen: const StockValuationScreen(),
              ),
              _buildReportTile(
                context,
                title: 'المنتجات الأكثر مبيعاً',
                subtitle: 'أفضل الأصناف حركة',
                icon: Icons.star,
                color: Colors.orange,
                screen: const TopProductsScreen(),
              ),
               _buildReportTile(
                context,
                title: 'المنتجات الراكدة',
                subtitle: 'أصناف لم تباع منذ فترة',
                icon: Icons.hourglass_empty,
                color: Colors.brown,
                screen: const SlowMovingProductsScreen(),
              ),
              _buildReportTile(
                context,
                title: 'تنبيهات نفاذ المخزون',
                subtitle: 'منتجات وصلت للحد الأدنى',
                icon: Icons.warning_amber,
                color: Colors.red,
                screen: const LowStockScreen(),
              ),

              const SizedBox(height: 16),

              // 4. Purchases Reports
              _buildSectionHeader('تقارير المشتريات والموردين', Icons.local_shipping),
              _buildReportTile(
                context,
                title: 'ملخص المشتريات',
                subtitle: 'سجل عمليات الشراء',
                icon: Icons.shopping_bag,
                color: Colors.blueGrey,
                screen: const DailyPurchasesSummaryScreen(),
              ),
              _buildReportTile(
                context,
                title: 'مدفوعات المشتريات',
                subtitle: 'سجل الدفعات للموردين',
                icon: Icons.payments,
                color: Colors.blueGrey,
                screen: const PurchasePaymentsScreen(),
              ),
               _buildReportTile(
                context,
                title: 'أفضل الموردين',
                subtitle: 'ترتيب الموردين حسب التعامل',
                icon: Icons.people,
                color: Colors.blueGrey,
                screen: const TopSuppliersScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[700], size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget screen,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        },
      ),
    );
  }
}
