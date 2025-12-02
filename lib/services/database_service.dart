// database_service.dart - COMPLETE UPDATED FILE
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService extends ChangeNotifier {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'filmtrail.db');
    return await openDatabase(
      path,
      version: 3, // Increment version for new schema
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE users(
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        displayName TEXT NOT NULL,
        createdAt INTEGER
      )
    ''');

    // Create favorites table
    await db.execute('''
      CREATE TABLE favorites(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        movieId INTEGER NOT NULL,
        title TEXT,
        posterPath TEXT,
        rating REAL,
        releaseDate TEXT,
        addedAt INTEGER,
        UNIQUE(userId, movieId)
      )
    ''');
    print('✅ Database created with users and favorites tables');
  }

  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Migration for adding userId to favorites
      await db.execute('''
        CREATE TABLE favorites_new(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          userId TEXT NOT NULL,
          movieId INTEGER NOT NULL,
          title TEXT,
          posterPath TEXT,
          rating REAL,
          releaseDate TEXT,
          addedAt INTEGER,
          UNIQUE(userId, movieId)
        )
      ''');

      await db.execute('''
        INSERT INTO favorites_new (userId, movieId, title, posterPath, rating, releaseDate, addedAt)
        SELECT 'default_user', movieId, title, posterPath, rating, releaseDate, addedAt FROM favorites
      ''');

      await db.execute('DROP TABLE favorites');
      await db.execute('ALTER TABLE favorites_new RENAME TO favorites');
    }

    if (oldVersion < 3) {
      // Add users table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users(
          id TEXT PRIMARY KEY,
          email TEXT UNIQUE NOT NULL,
          displayName TEXT NOT NULL,
          createdAt INTEGER
        )
      ''');
    }
  }

  // User management methods
  Future<void> saveUser(String userId, String email, String displayName) async {
    try {
      final db = await database;
      await db.insert(
        'users',
        {
          'id': userId,
          'email': email,
          'displayName': displayName,
          'createdAt': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      print('✅ User saved to database: $email');
    } catch (e) {
      print('Error saving user: $e');
    }
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );
      return maps.isNotEmpty ? maps.first : null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  // Favorite movies methods
  Future<List<int>> getFavoriteMovieIds(String userId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'favorites',
        where: 'userId = ?',
        whereArgs: [userId],
        columns: ['movieId'],
      );
      return maps.map((map) => map['movieId'] as int).toList();
    } catch (e) {
      print('Error getting favorite movie IDs: $e');
      return [];
    }
  }

  Future<bool> isMovieFavorite(String userId, int movieId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'favorites',
        where: 'userId = ? AND movieId = ?',
        whereArgs: [userId, movieId],
      );
      return maps.isNotEmpty;
    } catch (e) {
      print('Error checking if movie is favorite: $e');
      return false;
    }
  }

  Future<void> saveMovie(String userId, Map<String, dynamic> movie) async {
    try {
      final db = await database;
      await db.insert(
        'favorites',
        {
          'userId': userId,
          'movieId': movie['id'],
          'title': movie['title'],
          'posterPath': movie['posterPath'] ?? '',
          'rating': movie['voteAverage'] ?? 0.0,
          'releaseDate': movie['releaseDate'] ?? '',
          'addedAt': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      print('✅ Movie saved to favorites for user: $userId');
      notifyListeners();
    } catch (e) {
      print('Error saving movie: $e');
    }
  }

  Future<void> deleteMovie(String userId, int movieId) async {
    try {
      final db = await database;
      await db.delete(
        'favorites',
        where: 'userId = ? AND movieId = ?',
        whereArgs: [userId, movieId],
      );
      print('✅ Movie removed from favorites for user: $userId');
      notifyListeners();
    } catch (e) {
      print('Error deleting movie: $e');
    }
  }

  Future<void> clearAllFavorites(String userId) async {
    try {
      final db = await database;
      await db.delete(
        'favorites',
        where: 'userId = ?',
        whereArgs: [userId],
      );
      print('✅ All favorites cleared for user: $userId');
      notifyListeners();
    } catch (e) {
      print('Error clearing favorites: $e');
    }
  }

  // Get all favorite movies for a user with full details
  Future<List<Map<String, dynamic>>> getFavoriteMovies(String userId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'favorites',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'addedAt DESC',
      );
      return maps;
    } catch (e) {
      print('Error getting favorite movies: $e');
      return [];
    }
  }

  // Get favorite movies count for a user
  Future<int> getFavoriteMoviesCount(String userId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'favorites',
        where: 'userId = ?',
        whereArgs: [userId],
      );
      return maps.length;
    } catch (e) {
      print('Error getting favorite movies count: $e');
      return 0;
    }
  }
}