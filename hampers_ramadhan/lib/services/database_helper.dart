import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/hamper.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('hampers_cache.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE hampers_cache (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        stock INTEGER NOT NULL,
        image_url TEXT,
        category TEXT NOT NULL,
        is_featured INTEGER NOT NULL
      )
    ''');
  }

  Future<void> cacheHampers(List<Hamper> hampers) async {
    final db = await instance.database;
    final batch = db.batch();
    
    // Bersihkan cache lama
    batch.delete('hampers_cache');
    
    for (var h in hampers) {
      batch.insert('hampers_cache', {
        'id': h.id,
        'name': h.name,
        'description': h.description,
        'price': h.price,
        'stock': h.stock,
        'image_url': h.imageUrl,
        'category': h.category,
        'is_featured': h.isFeatured ? 1 : 0,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List<Hamper>> getCachedHampers() async {
    final db = await instance.database;
    final result = await db.query('hampers_cache');
    return result.map((json) => Hamper(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: json['price'] as double,
      stock: json['stock'] as int,
      imageUrl: json['image_url'] as String?,
      category: json['category'] as String,
      isFeatured: json['is_featured'] == 1,
    )).toList();
  }
}