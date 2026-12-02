import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/book.dart';

// Menyimpan koleksi buku di database SQLite
class DatabaseService {
  static Database? database;

  Future<Database> getDatabase() async {
    if (database != null) {
      return database!;
    }

    final String lokasi = join(await getDatabasesPath(), 'libra.db');
    database = await openDatabase(
      lokasi,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE koleksi('
          'id TEXT PRIMARY KEY, '
          'judul TEXT, '
          'penulis TEXT, '
          'deskripsi TEXT, '
          'gambar TEXT)',
        );
      },
    );
    return database!;
  }

  Future<bool> tambahKoleksi(Book buku) async {
    final Database db = await getDatabase();

    final List<Map<String, dynamic>> hasil = await db.query(
      'koleksi',
      where: 'id = ?',
      whereArgs: [buku.id],
    );
    if (hasil.isNotEmpty) {
      return false;
    }

    await db.insert('koleksi', buku.toMap());
    return true;
  }

  Future<List<Book>> getKoleksi() async {
    final Database db = await getDatabase();
    final List<Map<String, dynamic>> hasil = await db.query(
      'koleksi',
      orderBy: 'judul',
    );
    return hasil.map((baris) => Book.fromMap(baris)).toList();
  }

  Future<void> hapusKoleksi(String id) async {
    final Database db = await getDatabase();
    await db.delete(
      'koleksi',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
