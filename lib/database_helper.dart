import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models/donor.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'lifesaver.db');
    _db = await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE donors(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT, blood TEXT, city TEXT, phone TEXT,
            available INTEGER, lastDonation TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT, phone TEXT UNIQUE, password TEXT, role TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE requests(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            patientName TEXT, donorName TEXT, blood TEXT, status TEXT
          )
        ''');
        for (final d in donors) {
          await db.insert('donors', {
            'name': d.name,
            'blood': d.blood,
            'city': d.city,
            'phone': d.phone,
            'available': d.available ? 1 : 0,
            'lastDonation': d.lastDonation,
          });
        }
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT, phone TEXT UNIQUE, password TEXT, role TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS requests(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            patientName TEXT, donorName TEXT, blood TEXT, status TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<List<Donor>> getDonors() async {
    final db = await database;
    final rows = await db.query('donors');
    return rows
        .map(
          (r) => Donor(
            r['name'] as String,
            r['blood'] as String,
            r['city'] as String,
            r['phone'] as String,
            (r['available'] as int) == 1,
            r['lastDonation'] as String,
          ),
        )
        .toList();
  }

  static Future<void> insertDonor(Donor d) async {
    final db = await database;
    await db.insert('donors', {
      'name': d.name,
      'blood': d.blood,
      'city': d.city,
      'phone': d.phone,
      'available': d.available ? 1 : 0,
      'lastDonation': d.lastDonation,
    });
  }

  static Future<void> deleteDonor(String name, String phone) async {
    final db = await database;
    await db.delete(
      'donors',
      where: 'name = ? AND phone = ?',
      whereArgs: [name, phone],
    );
  }

  static Future<bool> registerUser(
    String name,
    String phone,
    String password,
    String role,
  ) async {
    final db = await database;
    final old = await db.query('users', where: 'phone = ?', whereArgs: [phone]);
    if (old.isNotEmpty) return false;
    await db.insert('users', {
      'name': name,
      'phone': phone,
      'password': password,
      'role': role,
    });
    return true;
  }

  static Future<Map<String, Object?>?> loginUser(
    String phone,
    String password,
  ) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'phone = ? AND password = ?',
      whereArgs: [phone, password],
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  static Future<void> sendRequest(
    String patientName,
    String donorName,
    String blood,
  ) async {
    final db = await database;
    await db.insert('requests', {
      'patientName': patientName,
      'donorName': donorName,
      'blood': blood,
      'status': 'Pending',
    });
  }

  static Future<List<Map<String, Object?>>> getRequests() async {
    final db = await database;
    return db.query('requests', orderBy: 'id DESC');
  }

  static Future<void> updateRequestStatus(int id, String status) async {
    final db = await database;
    await db.update(
      'requests',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> updateAvailability(String name, bool available) async {
    final db = await database;
    await db.update(
      'donors',
      {'available': available ? 1 : 0},
      where: 'LOWER(name) = ?',
      whereArgs: [name.toLowerCase()],
    );
  }
}
