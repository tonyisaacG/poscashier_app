# POS Cashier System

A comprehensive offline Point of Sale (POS) system built with Flutter, designed for small to medium businesses. This application provides complete inventory management, sales processing, purchase tracking, expense management, and detailed reporting capabilities - all working offline with local SQLite database.

## Features

### ✅ Product & Inventory Management
- Add, edit, and delete products with full details
- Automatic inventory tracking
- Barcode support
- Product search functionality
- Low stock alerts
- Category management
- Purchase and sale price tracking
- Profit margin calculations

### ✅ Point of Sale (POS)
- Fast and intuitive sales interface
- Grid view of products
- One-click add to cart
- Quantity adjustments
- Discount application
- Multiple payment methods (Cash, Card, Mixed)
- Customer information tracking
- Receipt generation

### ✅ Purchases Management
- Purchase invoice creation
- Supplier management
- Bulk product additions
- Automatic inventory updates
- Payment status tracking (Paid, Partial, Unpaid)
- Purchase history

### ✅ Expenses Tracking
- Expense categorization
- Payment method tracking
- Date-wise recording
- Detailed descriptions
- Category-based reports

### ✅ Reports & Analytics
The system provides comprehensive reporting capabilities to help you track business performance:

#### Sales Reports
- Total sales revenue
- Number of invoices/transactions
- Average invoice value
- Sales trends by time period (daily, weekly, monthly)
- Top-selling products
- Sales by payment method

#### Purchase Reports
- Total purchase costs
- Purchase history by supplier
- Purchase trends by time period
- Supplier performance analysis
- Cost analysis per product

#### Expense Reports
- Total expenses breakdown
- Expenses by category
- Expense trends over time
- Payment method analysis for expenses

#### Inventory Reports
- Low stock alerts and reports
- Total inventory value
- Best-selling products analysis
- Stock movement history
- Product profitability reports

#### Profit & Loss Reports
- Net profit calculations
- Profit margin analysis
- Period-over-period comparisons
- Gross profit tracking

#### Additional Features
- Date range filtering for all reports
- Export capabilities (Excel, PDF)
- Print-friendly report formats
- Real-time data updates

### ✅ Offline-First Architecture
- Local SQLite database
- No internet connection required
- High performance
- Data persistence
- Secure local storage

## Technical Architecture

```
lib/
├── main.dart                 # Application entry point
├── models/                   # Data models (Product, Sale, etc.)
├── database/                 # SQLite database management
├── providers/                # State management with Provider
├── screens/                  # UI screens (Home, Products, Sales, etc.)
├── widgets/                  # Reusable UI components
├── services/                 # Business logic services
└── repositories/             # Data access layer
```

## Prerequisites

- Flutter SDK >= 3.0.0
- Android Studio or VS Code with Flutter extensions
- Java JDK (for Android development)
- Android device/emulator or iOS device/simulator

## Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd posCashier
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Verify Flutter setup:**
   ```bash
   flutter doctor
   ```

## Running the Application

### Development Mode
```bash
flutter run
```

### On Android Emulator/Device
```bash
flutter run
```

### On iOS Simulator/Device (macOS only)
```bash
flutter run
```

## Building for Production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS (macOS only)
```bash
flutter build ios --release
```

## Database Schema

The application uses SQLite with the following main tables:
- Products (inventory, pricing, categories)
- Sales (transactions, customer info)
- Purchases (supplier transactions)
- Expenses (categorized expenses)
- Categories (product/expense categories)

See [pos_schema.sql](Documentation/pos_schema.sql) for complete database schema.

## Key Dependencies

- **sqflite**: Local SQLite database
- **provider**: State management
- **mobile_scanner**: Barcode scanning
- **pdf/printing**: Report generation and printing
- **excel**: Data export
- **shared_preferences**: Local settings storage

## Screenshots

*(Add screenshots here when available)*

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support and questions:
- Create an issue in the repository
- Check the documentation in the `Documentation/` folder
- Review the setup guides and troubleshooting docs

## Version History

- **v1.0.0**: Initial release with core POS functionality
  - Product management
  - Sales processing
  - Basic reporting
  - Offline operation

## Future Enhancements

- [ ] Cloud backup and sync
- [ ] Multi-user support
- [ ] Advanced analytics dashboard
- [ ] Loyalty program integration
- [ ] Mobile payment integrations
- [ ] Multi-language support beyond Arabic

## المتطلبات

- Flutter SDK 3.0.0 أو أحدث
- Dart 3.0.0 أو أحدث
- Android Studio / VS Code

## الترخيص

هذا المشروع للاستخدام الشخصي والتجاري.
