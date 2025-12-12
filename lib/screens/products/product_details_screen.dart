import 'package:flutter/material.dart';
import '../../models/product.dart';
import 'package:intl/intl.dart' as intl;

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final dateFormat = intl.DateFormat('yyyy-MM-dd HH:mm');

    return Directionality(
      textDirection: TextDirection.rtl, // Changed to lowercase 'rtl'
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل المنتج'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.pop(context, 'edit');
              },
              tooltip: 'تعديل',
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Header Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor:
                            product.isLowStock ? Colors.red : Colors.blue,
                        child: Text(
                          product.name[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 32,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: product.isLowStock
                              ? Colors.red.shade100
                              : Colors.green.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          product.isLowStock ? 'مخزون منخفض' : 'متوفر',
                          style: TextStyle(
                            color: product.isLowStock
                                ? Colors.red.shade900
                                : Colors.green.shade900,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Basic Information
              _buildSectionTitle('المعلومات الأساسية'),
              _buildInfoCard([
                _buildInfoRow(Icons.qr_code, 'الباركود', product.barcode),
                _buildInfoRow(
                    Icons.inventory, 'الكمية الحالية', '${product.quantity}'),
                _buildInfoRow(Icons.warning_amber, 'الحد الأدنى',
                    '${product.minQuantity}'),
              ]),
              const SizedBox(height: 16),

              // Pricing Information
              _buildSectionTitle('معلومات التسعير'),
              _buildInfoCard([
                _buildInfoRow(Icons.shopping_cart, 'سعر التكلفة',
                    '${product.costPrice.toStringAsFixed(2)} ج.م'),
                _buildInfoRow(Icons.sell, 'سعر البيع',
                    '${product.salePrice.toStringAsFixed(2)} ج.م'),
                _buildInfoRow(Icons.trending_up, 'هامش الربح',
                    '${product.profitMargin.toStringAsFixed(2)} ج.م'),
                _buildInfoRow(Icons.percent, 'نسبة الربح',
                    '${product.profitPercentage.toStringAsFixed(1)}%'),
              ]),
              const SizedBox(height: 16),

              // Stock Status
              _buildSectionTitle('حالة المخزون'),
              _buildInfoCard([
                _buildInfoRow(
                  product.isLowStock ? Icons.error : Icons.check_circle,
                  'حالة المخزون',
                  product.isLowStock ? 'يحتاج إعادة طلب' : 'الكمية كافية',
                  color: product.isLowStock ? Colors.red : Colors.green,
                ),
                _buildInfoRow(
                  Icons.calculate,
                  'الفرق عن الحد الأدنى',
                  '${(product.quantity - product.minQuantity).toStringAsFixed(0)}',
                  color: product.quantity > product.minQuantity
                      ? Colors.green
                      : Colors.red,
                ),
              ]),
              const SizedBox(height: 16),

              // Dates Information
              _buildSectionTitle('معلومات التواريخ'),
              _buildInfoCard([
                if (product.createdAt != null)
                  _buildInfoRow(
                    Icons.add_circle,
                    'تاريخ الإضافة',
                    dateFormat.format(product.createdAt!),
                  ),
                if (product.updatedAt != null)
                  _buildInfoRow(
                    Icons.update,
                    'آخر تحديث',
                    dateFormat.format(product.updatedAt!),
                  ),
              ]),
              const SizedBox(height: 16),

              // Financial Summary
              _buildSectionTitle('الملخص المالي'),
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'قيمة المخزون (بسعر التكلفة):',
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(
                            '${(product.quantity * product.costPrice).toStringAsFixed(2)} ج.م',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'قيمة المخزون (بسعر البيع):',
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(
                            '${(product.quantity * product.salePrice).toStringAsFixed(2)} ج.م',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'الربح المتوقع:',
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(
                            '${(product.quantity * product.profitMargin).toStringAsFixed(2)} ج.م',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 24, color: color ?? Colors.blue.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.grey,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
