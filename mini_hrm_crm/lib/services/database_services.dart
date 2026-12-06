import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/employee_model.dart';
import '../models/lead_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();

  static Database? _database;

  DatabaseService._init();

  // DATABASE GETTER
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // INITIALIZE DATABASE
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, 'hrm_crm.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  // CREATE TABLES
  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE employees (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        department TEXT NOT NULL,
        designation TEXT NOT NULL,
        salary REAL NOT NULL,
        joiningDate TEXT NOT NULL,
        isActive INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE leads (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        company TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        source TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT NOT NULL
      )
    ''');
  }

  // DATABASE UPGRADE
  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE leads (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          company TEXT NOT NULL,
          phone TEXT NOT NULL,
          email TEXT NOT NULL,
          source TEXT NOT NULL,
          status TEXT NOT NULL,
          notes TEXT NOT NULL
        )
      ''');
    }
  }

  // ================= EMPLOYEE CRUD =================

  // CREATE EMPLOYEE
  Future<int> addEmployee(Employee employee) async {
    final db = await database;

    return await db.insert('employees', employee.toMap());
  }

  // READ ALL EMPLOYEES
  Future<List<Employee>> getEmployees() async {
    final db = await database;

    final result = await db.query('employees', orderBy: 'id DESC');

    return result.map((e) => Employee.fromMap(e)).toList();
  }

  // READ SINGLE EMPLOYEE
  Future<Employee?> getEmployeeById(int id) async {
    final db = await database;

    final result = await db.query(
      'employees',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return Employee.fromMap(result.first);
    }

    return null;
  }

  // UPDATE EMPLOYEE
  Future<int> updateEmployee(Employee employee) async {
    final db = await database;

    return await db.update(
      'employees',
      employee.toMap(),
      where: 'id = ?',
      whereArgs: [employee.id],
    );
  }

  // DELETE EMPLOYEE
  Future<int> deleteEmployee(int id) async {
    final db = await database;

    return await db.delete('employees', where: 'id = ?', whereArgs: [id]);
  }

  // SEARCH EMPLOYEES
  Future<List<Employee>> searchEmployees(String query) async {
    final db = await database;

    final result = await db.query(
      'employees',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'id DESC',
    );

    return result.map((e) => Employee.fromMap(e)).toList();
  }

  // FILTER EMPLOYEES
  Future<List<Employee>> filterEmployees({
    String? department,
    bool? isActive,
  }) async {
    final db = await database;

    String where = '';
    List<dynamic> args = [];

    if (department != null && department != 'All') {
      where = 'department = ?';
      args.add(department);
    }

    if (isActive != null) {
      if (where.isNotEmpty) {
        where += ' AND ';
      }

      where += 'isActive = ?';
      args.add(isActive ? 1 : 0);
    }

    final result = await db.query(
      'employees',
      where: where.isEmpty ? null : where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id DESC',
    );

    return result.map((e) => Employee.fromMap(e)).toList();
  }

  // ================= LEAD CRUD =================

  // CREATE LEAD
  Future<int> addLead(Lead lead) async {
    final db = await database;

    return await db.insert('leads', lead.toMap());
  }

  // READ ALL LEADS
  Future<List<Lead>> getLeads() async {
    final db = await database;

    final result = await db.query('leads', orderBy: 'id DESC');

    return result.map((e) => Lead.fromMap(e)).toList();
  }

  // READ SINGLE LEAD
  Future<Lead?> getLeadById(int id) async {
    final db = await database;

    final result = await db.query('leads', where: 'id = ?', whereArgs: [id]);

    if (result.isNotEmpty) {
      return Lead.fromMap(result.first);
    }

    return null;
  }

  // UPDATE LEAD
  Future<int> updateLead(Lead lead) async {
    final db = await database;

    return await db.update(
      'leads',
      lead.toMap(),
      where: 'id = ?',
      whereArgs: [lead.id],
    );
  }

  // DELETE LEAD
  Future<int> deleteLead(int id) async {
    final db = await database;

    return await db.delete('leads', where: 'id = ?', whereArgs: [id]);
  }

  // SEARCH LEADS BY NAME OR COMPANY
  Future<List<Lead>> searchLeads(String query) async {
    final db = await database;

    final result = await db.query(
      'leads',
      where: 'name LIKE ? OR company LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'id DESC',
    );

    return result.map((e) => Lead.fromMap(e)).toList();
  }

  // FILTER LEADS BY STATUS
  Future<List<Lead>> filterLeads(String status) async {
    final db = await database;

    final result = await db.query(
      'leads',
      where: status == 'All' ? null : 'status = ?',
      whereArgs: status == 'All' ? null : [status],
      orderBy: 'id DESC',
    );

    return result.map((e) => Lead.fromMap(e)).toList();
  }

  // ================= DASHBOARD COUNTS =================

  Future<int> getTotalEmployees() async {
    final db = await database;

    final result = await db.rawQuery('SELECT COUNT(*) as total FROM employees');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getActiveEmployees() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM employees WHERE isActive = 1',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getTotalLeads() async {
    final db = await database;

    final result = await db.rawQuery('SELECT COUNT(*) as total FROM leads');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getWonLeads() async {
    final db = await database;

    final result = await db.rawQuery(
      "SELECT COUNT(*) as total FROM leads WHERE status = 'Won'",
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // CLOSE DATABASE
  Future<void> closeDatabase() async {
    final db = await database;

    await db.close();

    _database = null;
  }
}
