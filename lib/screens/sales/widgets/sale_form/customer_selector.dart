import 'package:flutter/material.dart';

class CustomerSelector extends StatefulWidget {
  final String? initialCustomerId;
  final String? initialCustomerName;
  final Function(String customerId, String customerName) onCustomerSelected;

  const CustomerSelector({
    super.key,
    this.initialCustomerId,
    this.initialCustomerName,
    required this.onCustomerSelected,
  });

  @override
  State<CustomerSelector> createState() => _CustomerSelectorState();
}

class _CustomerSelectorState extends State<CustomerSelector> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCustomerId;
  String? _selectedCustomerName;
  bool _isLoading = false;
  List<Map<String, dynamic>> _customers = [];
  List<Map<String, dynamic>> _filteredCustomers = [];

  @override
  void initState() {
    super.initState();
    _selectedCustomerId = widget.initialCustomerId;
    _selectedCustomerName = widget.initialCustomerName;
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() => _isLoading = true);
    
    // TODO: Replace with actual customer data from your database/API
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Mock data - replace with actual customer data
    _customers = [
      {'id': '1', 'name': 'عميل نقدي', 'phone': 'N/A'},
      {'id': '2', 'name': 'أحمد محمد', 'phone': '0123456789'},
      {'id': '3', 'name': 'سارة خالد', 'phone': '0111222333'},
      {'id': '4', 'name': 'عبدالله سعيد', 'phone': '0100444555'},
      {'id': '5', 'name': 'نورا علي', 'phone': '0155666777'},
    ];
    
    _filteredCustomers = List.from(_customers);
    
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _filterCustomers(String query) {
    setState(() {
      _filteredCustomers = _customers
          .where((customer) =>
              customer['name'].toLowerCase().contains(query.toLowerCase()) ||
              (customer['phone']?.toString().contains(query) ?? false))
          .toList();
    });
  }

  void _selectCustomer(Map<String, dynamic> customer) {
    setState(() {
      _selectedCustomerId = customer['id'];
      _selectedCustomerName = customer['name'];
    });
    widget.onCustomerSelected(customer['id'], customer['name']);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Selected Customer Display
        InkWell(
          onTap: _showCustomerSelection,
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'العميل',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.person_outline),
              suffixIcon: _selectedCustomerId != null
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () {
                        setState(() {
                          _selectedCustomerId = null;
                          _selectedCustomerName = null;
                        });
                        widget.onCustomerSelected('', '');
                      },
                    )
                  : null,
            ),
            child: Text(
              _selectedCustomerName ?? 'اختر عميل',
              style: TextStyle(
                color: _selectedCustomerName != null
                    ? null
                    : Theme.of(context).hintColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showCustomerSelection() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'اختر عميل',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                
                // Search Bar
                Padding(
                  padding: const EdgeInsets.only(bottom: 16, top: 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterCustomers,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن عميل...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),
                
                // Add New Customer Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _addNewCustomer,
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('إضافة عميل جديد'),
                    ),
                  ),
                ),
                
                // Customers List
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _filteredCustomers.isEmpty
                          ? const Center(
                              child: Text('لا توجد نتائج'),
                            )
                          : ListView.builder(
                              itemCount: _filteredCustomers.length,
                              itemBuilder: (context, index) {
                                final customer = _filteredCustomers[index];
                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                    child: const Icon(Icons.person, color: Colors.grey),
                                  ),
                                  title: Text(customer['name']),
                                  subtitle: customer['phone'] != null && customer['phone'] != 'N/A'
                                      ? Text(customer['phone'])
                                      : null,
                                  trailing: _selectedCustomerId == customer['id']
                                      ? const Icon(Icons.check_circle, color: Colors.green)
                                      : null,
                                  onTap: () => _selectCustomer(customer),
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _addNewCustomer() {
    // TODO: Implement add new customer functionality
    // This could navigate to a new screen or show a dialog
    Navigator.pop(context); // Close the bottom sheet
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('سيتم إضافة وظيفة إضافة عميل جديد قريباً')),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
