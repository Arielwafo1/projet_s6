import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';

enum RegisterResult { success, emailExists, error }

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'mes_notes.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL
      )
    ''');

    await db.insert('users', {
      'nom': 'Daniel',
      'prenom': 'Demo',
      'email': 'daniel@example.com',
      'password': '1234',
    });

    final sampleNotes = [
      'Je dois apprendre les Widgets Flutter',
      'Je dois faire un peu de sport',
      'Je dois voir un documentaire sur l\'energie renouvelable',
      'Je dois appeller Marco',
    ];

    for (final content in sampleNotes) {
      await db.insert('notes', {'content': content});
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE users RENAME TO users_old');
      await db.execute('''
        CREATE TABLE users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nom TEXT NOT NULL,
          prenom TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          password TEXT NOT NULL
        )
      ''');

      final oldUsers = await db.query('users_old');
      for (final row in oldUsers) {
        final username = row['username'] as String;
        await db.insert('users', {
          'nom': username,
          'prenom': 'Utilisateur',
          'email': '${username.toLowerCase()}@example.com',
          'password': row['password'],
        });
      }

      await db.execute('DROP TABLE users_old');
    }
  }

  Future<RegisterResult> registerUser({
    required String nom,
    required String prenom,
    required String email,
    required String password,
  }) async {
    try {
      final db = await database;
      await db.insert('users', {
        'nom': nom.trim(),
        'prenom': prenom.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      });
      return RegisterResult.success;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        return RegisterResult.emailExists;
      }
      return RegisterResult.error;
    } catch (e) {
      return RegisterResult.error;
    }
  }

  Future<bool> authenticate(String email, String password) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
      limit: 1,
    );
    return results.isNotEmpty;
  }

  Future<List<Note>> getNotes() async {
    final db = await database;
    final maps = await db.query(
      'notes',
      orderBy: 'id ASC',
    );
    return maps.map(Note.fromMap).toList();
  }

  Future<int> insertNote(String content) async {
    final db = await database;
    return db.insert('notes', {'content': content.trim()});
  }

  Future<int> updateNote(Note note) async {
    final db = await database;
    return db.update(
      'notes',
      {'content': note.content.trim()},
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
