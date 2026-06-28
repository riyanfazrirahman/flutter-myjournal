import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/journal.dart';

class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('journal_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Membuat tabel saat database pertama kali dibuat
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE journals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        mood_label TEXT NOT NULL,
        date TEXT NOT NULL,
        tags TEXT
      )
    ''');
  }

  // --- FUNGSI CRUD ---

  // 1. Tambah Jurnal (Create)
  Future<int> insertJournal(Journal journal) async {
    final db = await instance.database;
    return await db.insert('journals', journal.toMap());
  }

  // 2. Ambil Semua Jurnal (Read All)
  Future<List<Journal>> getAllJournals() async {
    final db = await instance.database;
    // Mengurutkan dari yang paling baru berdasarkan tanggal
    final result = await db.query('journals', orderBy: 'date DESC');

    return result.map((json) => Journal.fromMap(json)).toList();
  }

  // 3. Ambil Jurnal Berdasarkan Id (Read Single)
  Future<Journal?> getJournalById(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'journals',
      columns: ['id', 'title', 'content', 'mood_label', 'date', 'tags'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Journal.fromMap(maps.first);
    } else {
      return null;
    }
  }

  // 4. Perbarui Jurnal (Update)
  Future<int> updateJournal(Journal journal) async {
    final db = await instance.database;
    return await db.update(
      'journals',
      journal.toMap(),
      where: 'id = ?',
      whereArgs: [journal.id],
    );
  }

  // 5. Hapus Jurnal (Delete)
  Future<int> deleteJournal(int id) async {
    final db = await instance.database;
    return await db.delete('journals', where: 'id = ?', whereArgs: [id]);
  }

  // --- FUNGSI TAMBAHAN (UNTUK FILTER & SEARCH) ---

  // Pencarian berdasarkan judul, isi, atau tag
  Future<List<Journal>> searchJournals(String query) async {
    final db = await instance.database;
    final result = await db.query(
      'journals',
      where: 'title LIKE ? OR content LIKE ? OR tags LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'date DESC',
    );
    return result.map((json) => Journal.fromMap(json)).toList();
  }

  // Menutup database jika sudah tidak digunakan
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
