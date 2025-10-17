import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
// dart:io removed — not needed here

import '../models/user.dart';
import '../models/teacher.dart';
import '../models/course.dart';
import '../models/schedule.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('flutterBase.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'flutterBase.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        email TEXT,
        dateNaissance TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE teachers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firstName TEXT,
        lastName TEXT,
        email TEXT,
        phone TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        description TEXT,
        teacherId INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        courseId INTEGER,
        date TEXT,
        startTime TEXT,
        endTime TEXT,
        room TEXT
      )
    ''');
  }

  // --- User CRUD ---
  Future<int> insertUser(User user) async {
    final db = await database;
    try {
      return await db.insert('users', user.toMap());
    } catch (e) {
      if (e.toString().contains('UNIQUE constraint failed')) {
        throw Exception('Email déjà utilisé');
      }
      rethrow;
    }
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  Future<User?> findUserByEmailAndPassword(String email, String password) async {
    final db = await database;
    final maps = await db.query('users', where: 'email = ? AND password = ?', whereArgs: [email, password]);
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final maps = await db.query('users');
    return maps.map((m) => User.fromMap(m)).toList();
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // --- Teacher CRUD ---
  Future<int> insertTeacher(Teacher teacher) async {
    final db = await database;
    return await db.insert('teachers', teacher.toMap());
  }

  Future<Teacher?> getTeacherById(int id) async {
    final db = await database;
    final maps = await db.query('teachers', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return Teacher.fromMap(maps.first);
    return null;
  }

  Future<List<Teacher>> getAllTeachers() async {
    final db = await database;
    final maps = await db.query('teachers');
    return maps.map((m) => Teacher.fromMap(m)).toList();
  }

  Future<int> updateTeacher(Teacher teacher) async {
    final db = await database;
    return await db.update('teachers', teacher.toMap(), where: 'id = ?', whereArgs: [teacher.id]);
  }

  Future<int> deleteTeacher(int id) async {
    final db = await database;
    return await db.delete('teachers', where: 'id = ?', whereArgs: [id]);
  }

  // --- Course CRUD ---
  Future<int> insertCourse(Course course) async {
    final db = await database;
    return await db.insert('courses', course.toMap());
  }

  Future<Course?> getCourseById(int id) async {
    final db = await database;
    final maps = await db.query('courses', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return Course.fromMap(maps.first);
    return null;
  }

  Future<List<Course>> getAllCourses() async {
    final db = await database;
    final maps = await db.query('courses');
    return maps.map((m) => Course.fromMap(m)).toList();
  }

  Future<int> updateCourse(Course course) async {
    final db = await database;
    return await db.update('courses', course.toMap(), where: 'id = ?', whereArgs: [course.id]);
  }

  Future<int> deleteCourse(int id) async {
    final db = await database;
    return await db.delete('courses', where: 'id = ?', whereArgs: [id]);
  }

  // --- Schedule CRUD ---
  Future<int> insertSchedule(Schedule s) async {
    final db = await database;
    return await db.insert('schedules', s.toMap());
  }

  Future<Schedule?> getScheduleById(int id) async {
    final db = await database;
    final maps = await db.query('schedules', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return Schedule.fromMap(maps.first);
    return null;
  }

  Future<List<Schedule>> getSchedulesForCourse(int courseId) async {
    final db = await database;
    final maps = await db.query('schedules', where: 'courseId = ?', whereArgs: [courseId]);
    return maps.map((m) => Schedule.fromMap(m)).toList();
  }

  Future<List<Schedule>> getAllSchedules() async {
    final db = await database;
    final maps = await db.query('schedules');
    return maps.map((m) => Schedule.fromMap(m)).toList();
  }

  Future<int> updateSchedule(Schedule s) async {
    final db = await database;
    return await db.update('schedules', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  }

  Future<int> deleteSchedule(int id) async {
    final db = await database;
    return await db.delete('schedules', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
