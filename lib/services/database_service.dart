
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/meal.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();

  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('resepku.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await _createTables(db);
  }

  Future<void> _createTables(Database db) async {
    // Tabel Favorite.
    await db.execute('''
      CREATE TABLE favorites (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        image TEXT,
        category TEXT,
        area TEXT,
        instructions TEXT,
        ingredients TEXT
      )
    ''');

    // Tabel Meal Planner.
    await db.execute('''
      CREATE TABLE meal_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        meal_id TEXT NOT NULL,
        meal_name TEXT NOT NULL,
        meal_image TEXT,
        plan_date TEXT NOT NULL,
        plan_time TEXT NOT NULL,
        notes TEXT,
        status TEXT DEFAULT 'Belum dimasak'
      )
    ''');

    // Tabel Resep Saya.
    await db.execute('''
      CREATE TABLE my_recipes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        image TEXT,
        category TEXT,
        area TEXT,
        instructions TEXT,
        ingredients TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(
      Database db,
      int oldVersion,
      int newVersion,
      ) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE meal_plans (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          meal_id TEXT NOT NULL,
          meal_name TEXT NOT NULL,
          meal_image TEXT,
          plan_date TEXT NOT NULL,
          plan_time TEXT NOT NULL,
          notes TEXT,
          status TEXT DEFAULT 'Belum dimasak'
        )
      ''');
    }

    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE my_recipes (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          image TEXT,
          category TEXT,
          area TEXT,
          instructions TEXT,
          ingredients TEXT
        )
      ''');
    }
  }

  // =========================
  // FAVORITE
  // =========================

  Future<void> addFavorite(Meal meal) async {
    final db = await database;

    await db.insert(
      'favorites',
      {
        'id': meal.id,
        'name': meal.name,
        'image': meal.image,
        'category': meal.category,
        'area': meal.area,
        'instructions': meal.instructions,
        'ingredients': meal.ingredients.join('|||'),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Meal>> getFavorites() async {
    final db = await database;
    final result = await db.query('favorites');

    return result.map((row) {
      return _mealFromRow(row);
    }).toList();
  }

  Future<void> removeFavorite(String id) async {
    final db = await database;

    await db.delete(
      'favorites',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> isFavorite(String id) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      where: 'id = ?',
      whereArgs: [id],
    );

    return result.isNotEmpty;
  }

  // =========================
  // MEAL PLANNER
  // =========================

  Future<int> addMealPlan({
    required String mealId,
    required String mealName,
    required String mealImage,
    required String planDate,
    required String planTime,
    String notes = '',
  }) async {
    final db = await database;

    return await db.insert(
      'meal_plans',
      {
        'meal_id': mealId,
        'meal_name': mealName,
        'meal_image': mealImage,
        'plan_date': planDate,
        'plan_time': planTime,
        'notes': notes,
        'status': 'Belum dimasak',
      },
    );
  }

  Future<List<Map<String, dynamic>>> getMealPlans() async {
    final db = await database;

    return await db.query(
      'meal_plans',
      orderBy: 'plan_date ASC, plan_time ASC',
    );
  }

  Future<int> updateMealPlan({
    required int id,
    required String planDate,
    required String planTime,
    required String notes,
    required String status,
  }) async {
    final db = await database;

    return await db.update(
      'meal_plans',
      {
        'plan_date': planDate,
        'plan_time': planTime,
        'notes': notes,
        'status': status,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteMealPlan(int id) async {
    final db = await database;

    return await db.delete(
      'meal_plans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================
  // RESEP SAYA
  // =========================

  // Menambahkan resep buatan pengguna.
  Future<void> addMyRecipe(Meal meal) async {
    final db = await database;

    await db.insert(
      'my_recipes',
      {
        'id': meal.id,
        'name': meal.name,
        'image': meal.image,
        'category': meal.category,
        'area': meal.area,
        'instructions': meal.instructions,
        'ingredients': meal.ingredients.join('|||'),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Mengambil semua resep buatan pengguna.
  Future<List<Meal>> getMyRecipes() async {
    final db = await database;

    final result = await db.query(
      'my_recipes',
      orderBy: 'name COLLATE NOCASE ASC',
    );

    return result.map((row) {
      return _mealFromRow(row);
    }).toList();
  }

  // Mengubah resep buatan pengguna.
  Future<void> updateMyRecipe(Meal meal) async {
    final db = await database;

    await db.update(
      'my_recipes',
      {
        'name': meal.name,
        'image': meal.image,
        'category': meal.category,
        'area': meal.area,
        'instructions': meal.instructions,
        'ingredients': meal.ingredients.join('|||'),
      },
      where: 'id = ?',
      whereArgs: [meal.id],
    );
  }

  // Menghapus resep buatan pengguna.
  Future<void> deleteMyRecipe(String id) async {
    final db = await database;

    await db.delete(
      'my_recipes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Mengubah data SQLite menjadi objek Meal.
  Meal _mealFromRow(Map<String, dynamic> row) {
    return Meal(
      id: row['id'] as String,
      name: row['name'] as String,
      image: (row['image'] as String?) ?? '',
      category: (row['category'] as String?) ?? '-',
      area: (row['area'] as String?) ?? '-',
      instructions: (row['instructions'] as String?) ?? '',
      ingredients: ((row['ingredients'] as String?) ?? '')
          .split('|||')
          .where((item) => item.isNotEmpty)
          .toList(),
    );
  }
}
