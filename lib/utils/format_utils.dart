// lib/utils/format_utils.dart

class FormatUtils {
  /// Safely formats a double to a string with a fixed number of decimal places.
  /// Handles NaN and Infinity by returning '0.00'.
  static String formatCurrency(double? value, {int decimalPlaces = 2}) {
    if (value == null || value.isNaN || value.isInfinite) {
      return '0'.padRight(decimalPlaces + 2, '0').replaceFirst('00', '.00');
    }
    
    // Using toStringAsFixed(2) manually to ensure "0.00" format
    String formatted = value.toStringAsFixed(decimalPlaces);
    return '$formatted ج.م';
  }

  /// Safely converts dynamic value to double
  static double toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
