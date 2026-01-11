import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('toko_sepatu.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Tabel Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // 2. Tabel Sepatu
    await db.execute('''
      CREATE TABLE sepatu (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        merk TEXT NOT NULL,
        model TEXT NOT NULL,
        harga INTEGER NOT NULL,
        stok INTEGER NOT NULL,
        deskripsi TEXT NOT NULL
      )
    ''');

    // Insert Akun Default (Admin)
    await db.insert('users', {'username': 'admin', 'password': '123'});
  }

  // --- CRUD Method ---

  // Create
  Future<int> createSepatu(Sepatu sepatu) async {
    final db = await instance.database;
    return await db.insert('sepatu', sepatu.toMap());
  }

  // Read All
  Future<List<Sepatu>> readAllSepatu() async {
    final db = await instance.database;
    final result = await db.query('sepatu');
    return result.map((json) => Sepatu.fromMap(json)).toList();
  }

  // Update
  Future<int> updateSepatu(Sepatu sepatu) async {
    final db = await instance.database;
    return db.update(
      'sepatu',
      sepatu.toMap(),
      where: 'id = ?',
      whereArgs: [sepatu.id],
    );
  }

  // Delete
  Future<int> deleteSepatu(int id) async {
    final db = await instance.database;
    return await db.delete(
      'sepatu',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Login Method ---
  Future<bool> login(String user, String pass) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [user, pass],
    );
    return result.isNotEmpty;
  }
}