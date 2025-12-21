/// تصنيفات المصروفات المحددة مسبقاً
/// يمكن استخدامها في Dropdown عند إضافة مصروف جديد
class ExpenseCategories {
  /// قائمة التصنيفات المتاحة
  static const List<String> categories = [
    'إيجار',
    'رواتب وأجور',
    'كهرباء',
    'مياه',
    'غاز',
    'صيانة وإصلاحات',
    'نقل ومواصلات',
    'تسويق وإعلان',
    'ضرائب ورسوم',
    'اتصالات وإنترنت',
    'مستلزمات مكتبية',
    'نظافة',
    'تأمينات',
    'مشتريات متفرقة',
    'أخرى',
  ];

  /// الحصول على إيموجي مناسب لكل تصنيف
  static String getEmoji(String category) {
    switch (category) {
      case 'إيجار':
        return '🏠';
      case 'رواتب وأجور':
        return '👥';
      case 'كهرباء':
        return '⚡';
      case 'مياه':
        return '💧';
      case 'غاز':
        return '🔥';
      case 'صيانة وإصلاحات':
        return '🔧';
      case 'نقل ومواصلات':
        return '🚗';
      case 'تسويق وإعلان':
        return '📢';
      case 'ضرائب ورسوم':
        return '📋';
      case 'اتصالات وإنترنت':
        return '📶';
      case 'مستلزمات مكتبية':
        return '📎';
      case 'نظافة':
        return '🧹';
      case 'تأمينات':
        return '🛡️';
      case 'مشتريات متفرقة':
        return '🛒';
      case 'أخرى':
        return '💰';
      default:
        return '💰';
    }
  }

  /// الحصول على لون مناسب لكل تصنيف (لاستخدامه في الرسوم البيانية)
  static int getColorValue(String category) {
    switch (category) {
      case 'إيجار':
        return 0xFF1976D2; // Blue
      case 'رواتب وأجور':
        return 0xFF388E3C; // Green
      case 'كهرباء':
        return 0xFFFBC02D; // Yellow
      case 'مياه':
        return 0xFF0288D1; // Light Blue
      case 'غاز':
        return 0xFFFF5722; // Deep Orange
      case 'صيانة وإصلاحات':
        return 0xFF7B1FA2; // Purple
      case 'نقل ومواصلات':
        return 0xFF00897B; // Teal
      case 'تسويق وإعلان':
        return 0xFFE91E63; // Pink
      case 'ضرائب ورسوم':
        return 0xFF455A64; // Blue Grey
      case 'اتصالات وإنترنت':
        return 0xFF5C6BC0; // Indigo
      case 'مستلزمات مكتبية':
        return 0xFF8D6E63; // Brown
      case 'نظافة':
        return 0xFF26A69A; // Teal Light
      case 'تأمينات':
        return 0xFF5D4037; // Brown Dark
      case 'مشتريات متفرقة':
        return 0xFFFF7043; // Deep Orange Light
      case 'أخرى':
        return 0xFF78909C; // Blue Grey Light
      default:
        return 0xFF9E9E9E; // Grey
    }
  }
}
