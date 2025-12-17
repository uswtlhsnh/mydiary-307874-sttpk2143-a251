import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:mydiary/diarylist.dart';

class DatabaseHelper {
  static final _databaseName = "mydiary.db";
  static final _databaseVersion = 1;
  static final tablename = 'diary';

  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tablename (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            date TEXT NOT NULL,
            imagename TEXT
          )
        ''');
      },
    );
  }

  //CREATE
  Future<int> insertDiary(Diarylist entry) async {
    final db = await database;

    final data = entry.toMap();
    data.remove("id");

    return await db.insert(tablename, data);
  }

  //READ
  Future<List<Diarylist>> readAllDiary() async {
    final db = await database;
    final result = await db.query(tablename, orderBy: 'date DESC');
    return result.map((e) => Diarylist.fromMap(e)).toList();
  }

  //UPDATE
  Future<int> updateDiary(Diarylist entry) async {
    final db = await database;
    return await db.update(
      tablename,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  //DELETE
  Future<int> deleteDiary(int id) async {
    final db = await database;
    return await db.delete(tablename, where: 'id = ?', whereArgs: [id]);
  }

  //CLOSE DATABASE
  Future<void> closeDb() async {
    final db = await database;
    await db.close();
  }
}
