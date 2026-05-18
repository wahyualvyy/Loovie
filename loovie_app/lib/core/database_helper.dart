import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static const _databaseName = 'loovie_db.db';
  static const _databaseVersion = 1;

  // Table names
  static const tableTransactions = 'transactions';
  static const tableNotes = 'notes';
  static const tableUserLocations = 'user_locations';
  static const tableCategories = 'categories';

  // Columns common
  static const columnId = 'id';
  static const columnCreatedAt = 'created_at';
  static const columnUpdatedAt = 'updated_at';

  // Transactions columns
  static const columnTransactionType = 'type'; // 'income' or 'expense'
  static const columnAmount = 'amount';
  static const columnDescription = 'description';
  static const columnCategoryId = 'category_id';
  static const columnTransactionDate = 'transaction_date';
  static const columnUserId = 'user_id';

  // Notes columns
  static const columnNoteType = 'type'; // 'work', 'personal', 'daily'
  static const columnTitle = 'title';
  static const columnContent = 'content';
  static const columnNoteUserId = 'user_id';
  static const columnTags = 'tags';

  // Locations columns
  static const columnLatitude = 'latitude';
  static const columnLongitude = 'longitude';
  static const columnAddress = 'address';
  static const columnLocationUserId = 'user_id';

  // Categories columns
  static const columnCategoryName = 'name';
  static const columnIcon = 'icon';
  static const columnColor = 'color';

  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create categories table
    await db.execute('''
      CREATE TABLE $tableCategories (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnCategoryName TEXT NOT NULL,
        $columnIcon TEXT,
        $columnColor TEXT,
        $columnCreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        $columnUpdatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Create transactions table
    await db.execute('''
      CREATE TABLE $tableTransactions (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnTransactionType TEXT NOT NULL,
        $columnAmount REAL NOT NULL,
        $columnDescription TEXT,
        $columnCategoryId INTEGER,
        $columnTransactionDate DATETIME NOT NULL,
        $columnUserId INTEGER,
        $columnCreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        $columnUpdatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY ($columnCategoryId) REFERENCES $tableCategories($columnId)
      )
    ''');

    // Create notes table
    await db.execute('''
      CREATE TABLE $tableNotes (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnNoteType TEXT NOT NULL,
        $columnTitle TEXT NOT NULL,
        $columnContent TEXT,
        $columnNoteUserId INTEGER,
        $columnTags TEXT,
        $columnCreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        $columnUpdatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Create user locations table
    await db.execute('''
      CREATE TABLE $tableUserLocations (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnLatitude REAL NOT NULL,
        $columnLongitude REAL NOT NULL,
        $columnAddress TEXT,
        $columnLocationUserId INTEGER,
        $columnCreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        $columnUpdatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Insert default categories
    await _insertDefaultCategories(db);
  }

  Future<void> _insertDefaultCategories(Database db) async {
    final categories = [
      {'name': 'Makanan', 'icon': '🍔', 'color': '#FF6B6B'},
      {'name': 'Transportasi', 'icon': '🚗', 'color': '#4ECDC4'},
      {'name': 'Hiburan', 'icon': '🎬', 'color': '#FFE66D'},
      {'name': 'Belanja', 'icon': '🛍️', 'color': '#95E1D3'},
      {'name': 'Kesehatan', 'icon': '⚕️', 'color': '#F38181'},
      {'name': 'Gaji/Income', 'icon': '💰', 'color': '#6BCB77'},
      {'name': 'Lainnya', 'icon': '📌', 'color': '#A8DADC'},
    ];

    for (var category in categories) {
      await db.insert(tableCategories, category);
    }
  }

  // Generic operations
  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    return await db.insert(table, values);
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final db = await database;
    return await db.query(
      table,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return await db.update(table, values, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
