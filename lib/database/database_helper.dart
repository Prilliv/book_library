import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/book.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB('books.db');
    return _database!;
  }

  /// Ініціалізація бази даних
  Future<Database> initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: createDB,
    );
  }

  /// Створення таблиці books з індексом на author
  Future createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE books (
        id $idType,
        title $textType,
        author $textType,
        pages $intType,
        genre $textType,
        isRead $intType,
        addedDate $textType
      )
    ''');

    // Індекс на полі author для швидкого пошуку
    await db.execute('''
      CREATE INDEX idx_author ON books(author)
    ''');
  }

  // ==================== CRUD ОПЕРАЦІЇ ====================

  /// Додати книгу (INSERT)
  Future<int> insertBook(Book book) async {
    final db = await instance.database;
    return await db.insert('books', book.toMap());
  }

  /// Отримати всі книги (SELECT ALL) з сортуванням за датою додавання
  Future<List<Book>> getAllBooks({bool ascending = false}) async {
    final db = await instance.database;
    final order = ascending ? 'ASC' : 'DESC';
    final result = await db.query(
      'books',
      orderBy: 'addedDate $order',
    );
    return result.map((map) => Book.fromMap(map)).toList();
  }

  /// Оновити статус прочитання (UPDATE)
  Future<int> updateReadStatus(int id, bool isRead) async {
    final db = await instance.database;
    return await db.update(
      'books',
      {'isRead': isRead ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Оновити всю книгу
  Future<int> updateBook(Book book) async {
    final db = await instance.database;
    return await db.update(
      'books',
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  /// Видалити книгу (DELETE)
  Future<int> deleteBook(int id) async {
    final db = await instance.database;
    return await db.delete(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== ПОШУК ТА ФІЛЬТРАЦІЯ ====================

  /// Пошук книг за автором
  Future<List<Book>> searchByAuthor(String author) async {
    final db = await instance.database;
    final result = await db.query(
      'books',
      where: 'author LIKE ?',
      whereArgs: ['%$author%'],
      orderBy: 'addedDate DESC',
    );
    return result.map((map) => Book.fromMap(map)).toList();
  }

  /// Фільтр прочитаних/непрочитаних
  Future<List<Book>> filterByReadStatus(bool isRead) async {
    final db = await instance.database;
    final result = await db.query(
      'books',
      where: 'isRead = ?',
      whereArgs: [isRead ? 1 : 0],
      orderBy: 'addedDate DESC',
    );
    return result.map((map) => Book.fromMap(map)).toList();
  }

  /// Комбінований пошук: автор + статус прочитання
  Future<List<Book>> searchAndFilter({
    String? author,
    bool? isRead,
  }) async {
    final db = await instance.database;
    String? where;
    List<dynamic> whereArgs = [];

    if (author != null && author.isNotEmpty && isRead != null) {
      where = 'author LIKE ? AND isRead = ?';
      whereArgs = ['%$author%', isRead ? 1 : 0];
    } else if (author != null && author.isNotEmpty) {
      where = 'author LIKE ?';
      whereArgs = ['%$author%'];
    } else if (isRead != null) {
      where = 'isRead = ?';
      whereArgs = [isRead ? 1 : 0];
    }

    final result = await db.query(
      'books',
      where: where,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'addedDate DESC',
    );
    return result.map((map) => Book.fromMap(map)).toList();
  }

  /// Статистика: всього / прочитано
  Future<Map<String, int>> getStatistics() async {
    final db = await instance.database;
    final totalResult = await db.rawQuery('SELECT COUNT(*) as count FROM books');
    final readResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM books WHERE isRead = 1',
    );

    final total = Sqflite.firstIntValue(totalResult) ?? 0;
    final read = Sqflite.firstIntValue(readResult) ?? 0;

    return {
      'total': total,
      'read': read,
      'unread': total - read,
    };
  }

  /// Закрити базу даних
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
