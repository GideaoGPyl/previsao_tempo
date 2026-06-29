import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class BancoService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String caminho = join(
      await getDatabasesPath(),
      'clima.db',
    );

    return await openDatabase(
      caminho,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE localizacao(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cidade TEXT,
            estado TEXT,
            latitude REAL,
            longitude REAL
          )
        ''');
      },
    );
  }

  Future<void> salvarLocalizacao(
    String cidade,
    String estado,
    double latitude,
    double longitude,
  ) async {
    final db = await database;

    await db.delete('localizacao');

    await db.insert(
      'localizacao',
      {
        'cidade': cidade,
        'estado': estado,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
  }

  Future<List<Map<String, dynamic>>> buscarLocalizacao() async {
    final db = await database;

    return await db.query('localizacao');
  }
}