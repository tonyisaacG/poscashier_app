import 'package:flutter/material.dart';
import 'package:pos_cashier/providers/expense_provider.dart';
import 'package:pos_cashier/providers/sale_provider.dart';
import 'package:provider/provider.dart';
import 'database/database_helper.dart';
import 'providers/purchase_provider.dart';
import 'package:pos_cashier/providers/product_provider.dart';
import 'package:pos_cashier/providers/report_provider.dart';
import 'screens/home_screen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/app_logger.dart';
import 'dart:ui';

// نقطة البداية للتطبيق
void main() async {
  // تهيئة Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة نظام التسجيل (Logger)
  await AppLogger.init();

  // معالجة أخطاء Flutter (أخطاء الواجهة والبناء)
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    AppLogger.error(
      'Flutter Error: ${details.exceptionAsString()}',
      details.exception,
      details.stack,
    );
  };

  // معالجة الأخطاء غير المتوقعة (Async errors)
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    AppLogger.error('Uncaught Error', error, stack);
    return true;
  };

  // تهيئة تنسيق التاريخ للغة العربية والإنجليزية
  await initializeDateFormatting('ar', null);
  await initializeDateFormatting('en', null);

  // تهيئة قاعدة البيانات
  await DatabaseHelper.instance.database;

  // تشغيل التطبيق
  runApp(const MyApp());
}

// التطبيق الرئيسي
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // مزود إدارة المنتجات
        ChangeNotifierProvider(
          create: (_) => ProductProvider()..loadProducts(),
        ),

        // مزود إدارة المشتريات
        ChangeNotifierProvider(
          create: (_) => PurchaseProvider()..loadPurchases(),
        ),

        // يمكنك إضافة المزودات الأخرى هنا لاحقاً:
        // - SaleProvider (للمبيعات)
        ChangeNotifierProvider(
          create: (_) => SaleProvider()..loadSales(),
        ),

        // - ExpenseProvider (للمصروفات)
        ChangeNotifierProvider(
          create: (_) => ExpenseProvider()..loadExpenses(),
        ),
        
        // - ReportProvider (للتقارير)
        ChangeNotifierProvider(
          create: (_) => ReportProvider(DatabaseHelper.instance),
        )
      ],
      child: MaterialApp(
        title: 'نظام نقاط البيع - بسيط',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,

          // تخصيص شكل البطاقات
          cardTheme: const CardThemeData(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),

          // تخصيص شكل الأزرار المرفوعة
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),

          // تخصيص شكل حقول الإدخال
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),

          // تخصيص شكل شريط التطبيق
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 2,
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),

          // تخصيص الألوان
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
        ),

        // الصفحة الرئيسية
        home: const HomeScreen(),
      ),
    );
  }
}
