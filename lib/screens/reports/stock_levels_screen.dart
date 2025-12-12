import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pos_cashier/providers/report_provider.dart';
import 'package:intl/intl.dart' as intl;

class StockLevelsScreen extends StatefulWidget {
  const StockLevelsScreen({super.key});

  @override
  State<StockLevelsScreen> createState() => _StockLevelsScreenState();
}

class _StockLevelsScreenState extends State<StockLevelsScreen> {
  final _numberFormat = intl.NumberFormat.currency(symbol: 'ر.س', decimalDigits: 2);
  bool _sortAscending = true;
  int _sortColumnIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load stock levels when the screen is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().loadStockLevels();
    });
  }

  void _sort<T>(Comparable<T> Function(Map<String, dynamic> product) getField, int columnIndex, bool ascending) {
    final provider = context.read<ReportProvider>();
    provider.stockLevels.sort((a, b) {
      final aValue = getField(a);
      final bValue = getField(b);
      return ascending
          ? Comparable.compare(aValue, bValue as Comparable<T>)
          : Comparable.compare(bValue, aValue as Comparable<T>);
    });
    
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مستويات المخزون الحالية'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ReportProvider>().loadStockLevels(),
          ),
        ],
      ),
      body: Consumer<ReportProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.stockLevels.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('حدث خطأ: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadStockLevels(),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          if (provider.stockLevels.isEmpty) {
            return const Center(child: Text('لا توجد منتجات في المخزون'));
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              sortColumnIndex: _sortColumnIndex,
              sortAscending: _sortAscending,
              columns: [
                DataColumn(
                  label: const Text('المنتج'),
                  onSort: (columnIndex, ascending) {
                    _sort<String>((product) => product['Name'] ?? '', columnIndex, ascending);
                  },
                ),
                DataColumn(
                  label: const Text('الكمية'),
                  numeric: true,
                  onSort: (columnIndex, ascending) {
                    _sort<num>((product) => product['Quantity'] ?? 0, columnIndex, ascending);
                  },
                ),
                DataColumn(
                  label: const Text('سعر التكلفة'),
                  numeric: true,
                  onSort: (columnIndex, ascending) {
                    _sort<num>((product) => product['CostPrice'] ?? 0, columnIndex, ascending);
                  },
                ),
                DataColumn(
                  label: const Text('سعر البيع'),
                  numeric: true,
                  onSort: (columnIndex, ascending) {
                    _sort<num>((product) => product['SalePrice'] ?? 0, columnIndex, ascending);
                  },
                ),
                DataColumn(
                  label: const Text('القيمة الإجمالية'),
                  numeric: true,
                  onSort: (columnIndex, ascending) {
                    _sort<num>((product) => (product['Quantity'] ?? 0) * (product['CostPrice'] ?? 0), columnIndex, ascending);
                  },
                ),
              ],
              rows: provider.stockLevels.map((product) {
                final totalValue = (product['Quantity'] ?? 0) * (product['CostPrice'] ?? 0);
                
                return DataRow(
                  cells: [
                    DataCell(Text(product['Name'] ?? '')),
                    DataCell(Text('${product['Quantity']}')),
                    DataCell(Text(_numberFormat.format(product['CostPrice'] ?? 0))),
                    DataCell(Text(_numberFormat.format(product['SalePrice'] ?? 0))),
                    DataCell(Text(_numberFormat.format(totalValue))),
                  ],
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
