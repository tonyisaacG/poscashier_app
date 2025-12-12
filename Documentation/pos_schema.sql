
-- POS Database Schema (SQLite / MySQL compatible syntax)
-- Generated: 2025-12-12 19:19:12 UTC
PRAGMA foreign_keys = ON;

-- Products
CREATE TABLE IF NOT EXISTS Products (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    Barcode TEXT UNIQUE,
    Name TEXT NOT NULL,
    Quantity REAL DEFAULT 0,
    CostPrice REAL DEFAULT 0,
    SalePrice REAL DEFAULT 0,
    MinQuantity REAL DEFAULT 0,
    CreatedAt TEXT DEFAULT (datetime('now')),
    UpdatedAt TEXT DEFAULT (datetime('now'))
);

-- Purchases (header)
CREATE TABLE IF NOT EXISTS Purchases (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    Type TEXT NOT NULL, -- Purchase | PurchaseReturn
    ReferenceId TEXT,
    Date TEXT DEFAULT (datetime('now')),
    SupplierName TEXT,
    TotalAmount REAL DEFAULT 0,
    Remaining REAL DEFAULT 0,
    Discount REAL DEFAULT 0,
    PaymentType TEXT, -- Paid | Partial | Credit
    Notes TEXT
);

-- PurchaseDetails
CREATE TABLE IF NOT EXISTS PurchaseDetails (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    PurchaseId INTEGER NOT NULL,
    ProductId INTEGER NOT NULL,
    Quantity REAL DEFAULT 0,
    Price REAL DEFAULT 0,
    FOREIGN KEY (PurchaseId) REFERENCES Purchases(Id) ON DELETE CASCADE,
    FOREIGN KEY (ProductId) REFERENCES Products(Id)
);

-- PurchasePayments
CREATE TABLE IF NOT EXISTS PurchasePayments (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    PurchaseId INTEGER NOT NULL,
    Date TEXT DEFAULT (datetime('now')),
    Amount REAL DEFAULT 0,
    PaymentMethod TEXT,
    Notes TEXT,
    FOREIGN KEY (PurchaseId) REFERENCES Purchases(Id) ON DELETE CASCADE
);

-- Sales (header)
CREATE TABLE IF NOT EXISTS Sales (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    Type TEXT NOT NULL, -- Sale | SaleReturn
    ReferenceId TEXT,
    Date TEXT DEFAULT (datetime('now')),
    CustomerName TEXT,
    TotalAmount REAL DEFAULT 0,
    Remaining REAL DEFAULT 0,
    Discount REAL DEFAULT 0,
    PaymentType TEXT, -- Paid | Partial | Credit
    Notes TEXT
);

-- SaleDetails
CREATE TABLE IF NOT EXISTS SaleDetails (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    SaleId INTEGER NOT NULL,
    ProductId INTEGER NOT NULL,
    Quantity REAL DEFAULT 0,
    Price REAL DEFAULT 0,
    FOREIGN KEY (SaleId) REFERENCES Sales(Id) ON DELETE CASCADE,
    FOREIGN KEY (ProductId) REFERENCES Products(Id)
);

-- SalePayments
CREATE TABLE IF NOT EXISTS SalePayments (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    SaleId INTEGER NOT NULL,
    Date TEXT DEFAULT (datetime('now')),
    Amount REAL DEFAULT 0,
    PaymentMethod TEXT,
    Notes TEXT,
    FOREIGN KEY (SaleId) REFERENCES Sales(Id) ON DELETE CASCADE
);

-- Expenses
CREATE TABLE IF NOT EXISTS Expenses (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    Date TEXT DEFAULT (datetime('now')),
    Type TEXT,
    Amount REAL DEFAULT 0,
    Notes TEXT,
    CreatedAt TEXT DEFAULT (datetime('now'))
);

-- Optional: InventoryLedger (recommended)
CREATE TABLE IF NOT EXISTS InventoryLedger (
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    ProductId INTEGER NOT NULL,
    ChangeType TEXT, -- Sale, Purchase, ReturnSale, ReturnPurchase, Adjustment
    QtyChange REAL DEFAULT 0,
    CurrentBalance REAL DEFAULT 0,
    ReferenceId INTEGER,
    CreatedAt TEXT DEFAULT (datetime('now')),
    FOREIGN KEY (ProductId) REFERENCES Products(Id)
);
