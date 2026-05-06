import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('debt_ledger.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 2, onCreate: _createDB, onUpgrade: _upgradeDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE companies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT,
        imagePath TEXT,
        createdAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE credit_sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        companyId INTEGER NOT NULL,
        billNo TEXT,
        date TEXT,
        amount REAL,
        imagePath TEXT,
        FOREIGN KEY (companyId) REFERENCES companies(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        companyId INTEGER NOT NULL,
        date TEXT,
        amount REAL,
        receiptPath TEXT,
        FOREIGN KEY (companyId) REFERENCES companies(id)
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE credit_sales ADD COLUMN imagePath TEXT');
    }
  }

  // Companies
  Future<int> insertCompany(Map<String, dynamic> company) async {
    final db = await database;
    return await db.insert('companies', company);
  }

  Future<List<Map<String, dynamic>>> getAllCompanies() async {
    final db = await database;
    return await db.query('companies', orderBy: 'name ASC');
  }

  Future<int> updateCompany(int id, Map<String, dynamic> company) async {
    final db = await database;
    return await db.update('companies', company, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCompany(int id) async {
    final db = await database;
    await db.delete('credit_sales', where: 'companyId = ?', whereArgs: [id]);
    await db.delete('payments', where: 'companyId = ?', whereArgs: [id]);
    return await db.delete('companies', where: 'id = ?', whereArgs: [id]);
  }

  // Credit Sales
  Future<int> insertCreditSale(Map<String, dynamic> sale) async {
    final db = await database;
    return await db.insert('credit_sales', sale);
  }

  Future<List<Map<String, dynamic>>> getCreditSales(int companyId) async {
    final db = await database;
    return await db.query('credit_sales',
        where: 'companyId = ?',
        whereArgs: [companyId],
        orderBy: 'date DESC');
  }

  Future<int> updateCreditSale(int id, Map<String, dynamic> sale) async {
    final db = await database;
    return await db.update('credit_sales', sale, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCreditSale(int id) async {
    final db = await database;
    return await db.delete('credit_sales', where: 'id = ?', whereArgs: [id]);
  }

  // Payments
  Future<int> insertPayment(Map<String, dynamic> payment) async {
    final db = await database;
    return await db.insert('payments', payment);
  }

  Future<List<Map<String, dynamic>>> getPayments(int companyId) async {
    final db = await database;
    return await db.query('payments',
        where: 'companyId = ?',
        whereArgs: [companyId],
        orderBy: 'date DESC');
  }

  Future<int> updatePayment(int id, Map<String, dynamic> payment) async {
    final db = await database;
    return await db.update('payments', payment, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deletePayment(int id) async {
    final db = await database;
    return await db.delete('payments', where: 'id = ?', whereArgs: [id]);
  }

  // Calculate balance for a company
  Future<double> getCompanyBalance(int companyId) async {
    final db = await database;
    final sales = await db.rawQuery(
        'SELECT SUM(amount) as total FROM credit_sales WHERE companyId = ?',
        [companyId]);
    final payments = await db.rawQuery(
        'SELECT SUM(amount) as total FROM payments WHERE companyId = ?',
        [companyId]);
    final totalSales = (sales.first['total'] as num?)?.toDouble() ?? 0.0;
    final totalPayments = (payments.first['total'] as num?)?.toDouble() ?? 0.0;
    return totalSales - totalPayments;
  }

  // Total balance across all companies
  Future<double> getTotalBalance() async {
    final db = await database;
    final sales = await db.rawQuery('SELECT SUM(amount) as total FROM credit_sales');
    final payments = await db.rawQuery('SELECT SUM(amount) as total FROM payments');
    final totalSales = (sales.first['total'] as num?)?.toDouble() ?? 0.0;
    final totalPayments = (payments.first['total'] as num?)?.toDouble() ?? 0.0;
    return totalSales - totalPayments;
  }
}