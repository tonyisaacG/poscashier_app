import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pos_cashier.db');
    await _applyTables(_database!);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4, // Incremented version to include Type and ReferenceId
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _applyTables(Database db) async {
    // Products table
    await db.execute('''
CREATE TABLE IF NOT EXISTS Products (
  Id INTEGER PRIMARY KEY AUTOINCREMENT,
  Barcode TEXT NOT NULL UNIQUE,
  Name TEXT NOT NULL,
  Quantity REAL NOT NULL DEFAULT 0,
  CostPrice REAL NOT NULL DEFAULT 0,
  SalePrice REAL NOT NULL DEFAULT 0,
  MinQuantity REAL DEFAULT 0,
  CreatedAt TEXT DEFAULT CURRENT_TIMESTAMP,
  UpdatedAt TEXT
);
''');

    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_products_barcode ON Products(Barcode)');

    // Purchases table (includes normal and return purchases)
    await db.execute('''
CREATE TABLE IF NOT EXISTS Purchases (
  Id INTEGER PRIMARY KEY AUTOINCREMENT,
  Type TEXT NOT NULL DEFAULT 'Purchase' CHECK(Type IN ('Purchase','ReturnPurchase')),
  ReferenceId INTEGER,
  Date TEXT NOT NULL,
  SupplierName TEXT,
  SupplierPhone TEXT,
  TotalAmount REAL NOT NULL DEFAULT 0,
  RemainingAmount REAL NOT NULL DEFAULT 0,
  Discount REAL NOT NULL DEFAULT 0,
  PaymentType TEXT CHECK(PaymentType IN ('Cash','Credit','Partial')),
  Notes TEXT,
  ImagePath TEXT,
  CreatedAt TEXT DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (ReferenceId) REFERENCES Purchases(Id)
);
''');

    // Add columns if they don't exist (for existing databases)
    try {
      await db.execute('ALTER TABLE Purchases ADD COLUMN SupplierPhone TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE Purchases ADD COLUMN ImagePath TEXT');
    } catch (_) {}

    // PurchaseDetails table
    await db.execute('''
CREATE TABLE IF NOT EXISTS PurchaseDetails (
  Id INTEGER PRIMARY KEY AUTOINCREMENT,
  PurchaseId INTEGER NOT NULL,
  ProductId INTEGER NOT NULL,
  Quantity REAL NOT NULL DEFAULT 0,
  Price REAL NOT NULL DEFAULT 0,
  FOREIGN KEY (PurchaseId) REFERENCES Purchases(Id) ON DELETE CASCADE,
  FOREIGN KEY (ProductId) REFERENCES Products(Id)
);
''');

    // PurchasePayments table
    await db.execute('''
CREATE TABLE IF NOT EXISTS PurchasePayments (
  Id INTEGER PRIMARY KEY AUTOINCREMENT,
  PurchaseId INTEGER NOT NULL,
  Date TEXT NOT NULL,
  Amount REAL NOT NULL DEFAULT 0,
  PaymentMethod TEXT DEFAULT 'Cash',
  Notes TEXT,
  CreatedAt TEXT DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (PurchaseId) REFERENCES Purchases(Id) ON DELETE CASCADE
);
''');

    // Sales table (includes normal sales and return sales)
    await db.execute('''
CREATE TABLE IF NOT EXISTS Sales (
  Id INTEGER PRIMARY KEY AUTOINCREMENT,
  Type TEXT NOT NULL DEFAULT 'Sale' CHECK(Type IN ('Sale','ReturnSale')),
  ReferenceId INTEGER,
  Date TEXT NOT NULL,
  CustomerName TEXT,
  CustomerPhone TEXT,
  TotalAmount REAL NOT NULL DEFAULT 0,
  RemainingAmount REAL NOT NULL DEFAULT 0,
  Discount REAL NOT NULL DEFAULT 0,
  PaymentType TEXT CHECK(PaymentType IN ('Cash','Credit','Partial')),
  Notes TEXT,
  ImagePath TEXT,
  CreatedAt TEXT DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (ReferenceId) REFERENCES Sales(Id)
);
''');

    // Add columns if they don't exist (for existing databases)
    try {
      await db.execute('ALTER TABLE Sales ADD COLUMN CustomerPhone TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE Sales ADD COLUMN ImagePath TEXT');
    } catch (_) {}

    // SaleDetails table
    await db.execute('''
CREATE TABLE IF NOT EXISTS SaleDetails (
  Id INTEGER PRIMARY KEY AUTOINCREMENT,
  SaleId INTEGER NOT NULL,
  ProductId INTEGER NOT NULL,
  Quantity REAL NOT NULL DEFAULT 0,
  Price REAL NOT NULL DEFAULT 0,
  FOREIGN KEY (SaleId) REFERENCES Sales(Id) ON DELETE CASCADE,
  FOREIGN KEY (ProductId) REFERENCES Products(Id)
);
''');

    // SalePayments table
    await db.execute('''
CREATE TABLE IF NOT EXISTS SalePayments (
  Id INTEGER PRIMARY KEY AUTOINCREMENT,
  SaleId INTEGER NOT NULL,
  Date TEXT NOT NULL,
  Amount REAL NOT NULL DEFAULT 0,
  PaymentMethod TEXT DEFAULT 'Cash',
  Notes TEXT,
  CreatedAt TEXT DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (SaleId) REFERENCES Sales(Id) ON DELETE CASCADE
);
''');

    // Expenses table
    await db.execute('''
CREATE TABLE IF NOT EXISTS Expenses (
  Id INTEGER PRIMARY KEY AUTOINCREMENT,
  Date TEXT NOT NULL,
  Type TEXT NOT NULL,
  Amount REAL NOT NULL DEFAULT 0,
  Notes TEXT,
  CreatedAt TEXT DEFAULT CURRENT_TIMESTAMP
);
''');
  }

  // Generic CRUD operations
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<dynamic>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final db = await database;
    return await db.query(
      table,
      distinct: distinct,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      groupBy: groupBy,
      having: having,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  Future<int> update(
    String table,
    Map<String, dynamic> data, {
    required String where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return await db.update(
      table,
      data,
      where: where,
      whereArgs: whereArgs,
    );
  }

  Future<int> delete(
    String table, {
    required String where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return await db.delete(
      table,
      where: where,
      whereArgs: whereArgs,
    );
  }

  Future<T> transaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await database;
    return await db.transaction<T>(action);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
