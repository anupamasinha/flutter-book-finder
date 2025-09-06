import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/error/exceptions.dart' as core_exceptions;
import '../models/book_model.dart';

abstract class BookLocalDataSource {
  Future<List<BookModel>> getSavedBooks();
  Future<void> saveBook(BookModel book);
  Future<void> deleteBook(String key);
  Future<BookModel?> getBook(String key);
}

class BookLocalDataSourceImpl implements BookLocalDataSource {
  static Database? _database;
  static const String _tableName = 'saved_books';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      final path = join(await getDatabasesPath(), 'books.db');
      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );
    } catch (e) {
      throw core_exceptions.CacheException();
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName(
        key TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        authors TEXT,
        coverUrl TEXT,
        firstPublishYear INTEGER,
        subjects TEXT,
        createdAt INTEGER NOT NULL
      )
    ''');
  }

  @override
  Future<List<BookModel>> getSavedBooks() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        orderBy: 'createdAt DESC',
      );

      return maps.map((map) => BookModel.fromDatabase(map)).toList();
    } catch (e) {
      throw core_exceptions.CacheException();
    }
  }

  @override
  Future<void> saveBook(BookModel book) async {
    try {
      final db = await database;
      final bookData = book.toDatabase();
      bookData['createdAt'] = DateTime.now().millisecondsSinceEpoch;

      await db.insert(
        _tableName,
        bookData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw core_exceptions.CacheException();
    }
  }

  @override
  Future<void> deleteBook(String key) async {
    try {
      final db = await database;
      await db.delete(
        _tableName,
        where: 'key = ?',
        whereArgs: [key],
      );
    } catch (e) {
      throw core_exceptions.CacheException();
    }
  }

  @override
  Future<BookModel?> getBook(String key) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        _tableName,
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return BookModel.fromDatabase(maps.first);
      }
      return null;
    } catch (e) {
      throw core_exceptions.CacheException();
    }
  }
}
