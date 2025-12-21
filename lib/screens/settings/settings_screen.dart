import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Store Info
  final _storeNameController = TextEditingController();
  final _storePhoneController = TextEditingController();
  final _storeAddressController = TextEditingController();
  
  // Currency
  String _currencySymbol = 'ج.م';
  int _decimalPlaces = 2;
  
  // Printing
  bool _autoPrintReceipt = false;
  bool _showLogoOnReceipt = true;
  
  // App
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _storeNameController.text = prefs.getString('store_name') ?? '';
      _storePhoneController.text = prefs.getString('store_phone') ?? '';
      _storeAddressController.text = prefs.getString('store_address') ?? '';
      _currencySymbol = prefs.getString('currency_symbol') ?? 'ج.م';
      _decimalPlaces = prefs.getInt('decimal_places') ?? 2;
      _autoPrintReceipt = prefs.getBool('auto_print_receipt') ?? false;
      _showLogoOnReceipt = prefs.getBool('show_logo_on_receipt') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('store_name', _storeNameController.text);
    await prefs.setString('store_phone', _storePhoneController.text);
    await prefs.setString('store_address', _storeAddressController.text);
    await prefs.setString('currency_symbol', _currencySymbol);
    await prefs.setInt('decimal_places', _decimalPlaces);
    await prefs.setBool('auto_print_receipt', _autoPrintReceipt);
    await prefs.setBool('show_logo_on_receipt', _showLogoOnReceipt);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ الإعدادات بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _storePhoneController.dispose();
    _storeAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإعدادات'),
          backgroundColor: Colors.grey[800],
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveSettings,
              tooltip: 'حفظ الإعدادات',
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Store Information Section
                  _buildSectionCard(
                    title: 'معلومات المتجر',
                    icon: Icons.store,
                    color: Colors.blue,
                    children: [
                      _buildTextField(
                        controller: _storeNameController,
                        label: 'اسم المتجر',
                        icon: Icons.storefront,
                        hint: 'مثال: سوبر ماركت النور',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _storePhoneController,
                        label: 'رقم الهاتف',
                        icon: Icons.phone,
                        hint: 'مثال: 01234567890',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _storeAddressController,
                        label: 'العنوان',
                        icon: Icons.location_on,
                        hint: 'مثال: شارع التحرير، القاهرة',
                        maxLines: 2,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Currency Section
                  _buildSectionCard(
                    title: 'العملة',
                    icon: Icons.attach_money,
                    color: Colors.green,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildDropdown<String>(
                              label: 'رمز العملة',
                              value: _currencySymbol,
                              items: const [
                                DropdownMenuItem(value: 'ج.م', child: Text('ج.م (جنيه مصري)')),
                                DropdownMenuItem(value: 'ر.س', child: Text('ر.س (ريال سعودي)')),
                                DropdownMenuItem(value: 'د.إ', child: Text('د.إ (درهم إماراتي)')),
                                DropdownMenuItem(value: 'د.ك', child: Text('د.ك (دينار كويتي)')),
                                DropdownMenuItem(value: '\$', child: Text('\$ (دولار)')),
                                DropdownMenuItem(value: '€', child: Text('€ (يورو)')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _currencySymbol = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDropdown<int>(
                              label: 'الأرقام العشرية',
                              value: _decimalPlaces,
                              items: const [
                                DropdownMenuItem(value: 0, child: Text('0 (بدون كسور)')),
                                DropdownMenuItem(value: 1, child: Text('1 (0.0)')),
                                DropdownMenuItem(value: 2, child: Text('2 (0.00)')),
                                DropdownMenuItem(value: 3, child: Text('3 (0.000)')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _decimalPlaces = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Printing Section
                  _buildSectionCard(
                    title: 'الطباعة',
                    icon: Icons.print,
                    color: Colors.orange,
                    children: [
                      _buildSwitchTile(
                        title: 'طباعة الفاتورة تلقائياً',
                        subtitle: 'طباعة الفاتورة عند إتمام عملية البيع',
                        value: _autoPrintReceipt,
                        onChanged: (value) {
                          setState(() => _autoPrintReceipt = value);
                        },
                      ),
                      const Divider(),
                      _buildSwitchTile(
                        title: 'عرض شعار المتجر',
                        subtitle: 'إظهار شعار المتجر في أعلى الفاتورة',
                        value: _showLogoOnReceipt,
                        onChanged: (value) {
                          setState(() => _showLogoOnReceipt = value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Backup Section
                  _buildSectionCard(
                    title: 'النسخ الاحتياطي',
                    icon: Icons.backup,
                    color: Colors.purple,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.upload, color: Colors.green),
                        title: const Text('تصدير البيانات'),
                        subtitle: const Text('حفظ نسخة احتياطية من البيانات'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: _exportData,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.download, color: Colors.blue),
                        title: const Text('استيراد البيانات'),
                        subtitle: const Text('استعادة البيانات من نسخة احتياطية'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: _importData,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.delete_forever, color: Colors.red),
                        title: const Text('مسح جميع البيانات'),
                        subtitle: const Text('حذف كل البيانات وإعادة تعيين التطبيق'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: _showClearDataDialog,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // About Section
                  _buildSectionCard(
                    title: 'حول التطبيق',
                    icon: Icons.info_outline,
                    color: Colors.grey,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.apps, color: Colors.blue),
                        title: const Text('نظام نقاط البيع'),
                        subtitle: const Text('الإصدار 1.0.0'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.code, color: Colors.grey),
                        title: const Text('مبني بـ Flutter'),
                        subtitle: const Text('تطبيق بسيط وسريع لإدارة نقاط البيع'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _saveSettings,
                      icon: const Icon(Icons.save),
                      label: const Text('حفظ الإعدادات', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Card(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
    );
  }

  Future<void> _exportData() async {
    // TODO: Implement data export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('سيتم إضافة هذه الميزة قريباً')),
    );
  }

  Future<void> _importData() async {
    // TODO: Implement data import
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('سيتم إضافة هذه الميزة قريباً')),
    );
  }

  Future<void> _showClearDataDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('تحذير!'),
          ],
        ),
        content: const Text(
          'هل أنت متأكد من رغبتك في مسح جميع البيانات؟\n\n'
          'سيتم حذف:\n'
          '• جميع المنتجات\n'
          '• جميع المبيعات\n'
          '• جميع المشتريات\n'
          '• جميع المصروفات\n\n'
          'هذا الإجراء لا يمكن التراجع عنه!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('مسح البيانات'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // TODO: Implement clear data
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('سيتم إضافة هذه الميزة قريباً')),
        );
      }
    }
  }
}
