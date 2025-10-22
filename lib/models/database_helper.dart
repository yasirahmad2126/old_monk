import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'user.dart';
import 'game.dart';
import 'transaction.dart' as app_transaction;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static sqflite.Database? _database;

  DatabaseHelper._init();

  // Get database instance
  Future<sqflite.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('old_monk.db');
    return _database!;
  }

  // Initialize database
  Future<sqflite.Database> _initDB(String filePath) async {
    final dbPath = await sqflite.getDatabasesPath();
    final path = join(dbPath, filePath);

    return await sqflite.openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Create database tables
  Future _createDB(sqflite.Database db, int version) async {
    // User table
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        balance REAL NOT NULL DEFAULT 0,
        total_games_played INTEGER NOT NULL DEFAULT 0,
        total_wins INTEGER NOT NULL DEFAULT 0,
        total_earnings REAL NOT NULL DEFAULT 0
      )
    ''');

    // Game history table
    await db.execute('''
      CREATE TABLE game_history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        game_type INTEGER NOT NULL,
        bet_amount REAL NOT NULL,
        win_amount REAL NOT NULL,
        is_win INTEGER NOT NULL,
        game_details TEXT NOT NULL,
        played_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Transactions table
    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        type INTEGER NOT NULL,
        amount REAL NOT NULL,
        description TEXT NOT NULL,
        transaction_id TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Create default user if none exists
    await db.insert('users', {
      'name': 'Default User',
      'email': 'user@example.com',
      'balance': 100.0,
      'total_games_played': 0,
      'total_wins': 0,
      'total_earnings': 0.0,
    });
  }

  // User CRUD operations
  Future<User> createUser(User user) async {
    final db = await instance.database;
    final id = await db.insert('users', user.toMap());
    return user.copyWith(id: id);
  }

  Future<User?> getUser(int id) async {
    final db = await instance.database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<User?> getDefaultUser() async {
    final db = await instance.database;
    final maps = await db.query('users', limit: 1);

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await instance.database;
    final result = await db.query('users');
    return result.map((json) => User.fromMap(json)).toList();
  }

  Future<int> updateUser(User user) async {
    final db = await instance.database;
    return db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await instance.database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // Game history CRUD operations
  Future<int> createGameHistory(GameHistory gameHistory) async {
    final db = await instance.database;
    return await db.insert('game_history', gameHistory.toMap());
  }

  Future<List<GameHistory>> getGameHistoryByUserId(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'game_history',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'played_at DESC',
    );

    return result.map((json) => GameHistory.fromMap(json)).toList();
  }

  Future<List<GameHistory>> getRecentGameHistory(int limit) async {
    final db = await instance.database;
    final result = await db.query(
      'game_history',
      orderBy: 'played_at DESC',
      limit: limit,
    );

    return result.map((json) => GameHistory.fromMap(json)).toList();
  }

  // Transaction CRUD operations
  Future<int> createTransaction(app_transaction.Transaction transaction) async {
    final db = await instance.database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<List<app_transaction.Transaction>> getTransactionsByUserId(
    int userId,
  ) async {
    final db = await instance.database;
    final result = await db.query('transactions', orderBy: 'created_at DESC');

    return result
        .map((json) => app_transaction.Transaction.fromMap(json))
        .toList();
  }

  // Leaderboard queries
  Future<List<Map<String, dynamic>>> getTopEarners(int limit) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      columns: [
        'id',
        'name',
        'total_earnings',
        'total_wins',
        'total_games_played',
      ],
      orderBy: 'total_earnings DESC',
      limit: limit,
    );

    return result;
  }

  Future<List<Map<String, dynamic>>> getTopWinners(int limit) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      columns: [
        'id',
        'name',
        'total_earnings',
        'total_wins',
        'total_games_played',
      ],
      orderBy: 'total_wins DESC',
      limit: limit,
    );

    return result;
  }

  // Close database
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
