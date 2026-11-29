import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/booking.dart';
import '../models/service.dart';
import '../data/default_services.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  DatabaseHelper._init();
  Database? _database;

  Future<Database> get database async => _database ??= await _openDatabase();

  Future<Database> _openDatabase() async {
    final folder = await getDatabasesPath();
    return openDatabase(join(folder, 'bookeasy.db'), version: 5,
      onCreate: (db, version) async {
        await _createTables(db);
        await _seed(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Older database from our original code had no booking snapshots.
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE bookings ADD COLUMN booked_price INTEGER');
          await db.execute('ALTER TABLE bookings ADD COLUMN booked_duration INTEGER');
          await db.execute('''UPDATE bookings SET
            booked_price = (SELECT price FROM services WHERE id = bookings.service_id),
            booked_duration = (SELECT duration FROM services WHERE id = bookings.service_id)''');
        }
        if (oldVersion < 3) {
          await _upgradeDefaultServices(db);
        }
        if (oldVersion < 5) {
          await _createGymMemberships(db);
        }
      },
    );
  }

  Future<void> _createGymMemberships(Database db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS gym_memberships (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      customer_id INTEGER NOT NULL,
      business_id TEXT NOT NULL,
      service_id INTEGER NOT NULL,
      start_date TEXT NOT NULL,
      end_date TEXT NOT NULL,
      plan TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'pending'
    )''');
  }

  Future<int> addGymMembership({
    required int customerId,
    required String businessId,
    required int serviceId,
    required DateTime startDate,
    required DateTime endDate,
    required String plan,
  }) async {
    if (businessId != 'gym1' || !['15 days', '1 month'].contains(plan)) {
      throw Exception('Invalid gym membership');
    }
    DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
    String format(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    if (dateOnly(startDate).isBefore(dateOnly(DateTime.now())) ||
        endDate.isBefore(startDate)) {
      throw Exception('Choose a valid future start date');
    }
    final db = await database;
    return db.transaction((txn) async {
      final service = await txn.query('services', columns: ['id'],
          where: 'id = ? AND business_id = ? AND is_active = 1',
          whereArgs: [serviceId, businessId], limit: 1);
      if (service.isEmpty) throw Exception('Gym service unavailable');
      final duplicate = await txn.query('gym_memberships', columns: ['id'],
          where: "customer_id = ? AND service_id = ? AND status IN ('pending', 'confirmed') AND start_date <= ? AND end_date >= ?",
          whereArgs: [customerId, serviceId, format(endDate), format(startDate)], limit: 1);
      if (duplicate.isNotEmpty) throw Exception('You already have an overlapping membership for this service');
      return txn.insert('gym_memberships', {
        'customer_id': customerId,
        'business_id': businessId,
        'service_id': serviceId,
        'start_date': format(startDate),
        'end_date': format(endDate),
        'plan': plan,
        'status': 'pending',
      });
    });
  }

  Future<List<Map<String, dynamic>>> getCustomerGymMemberships(int customerId) async {
    final db = await database;
    return db.rawQuery('''SELECT m.*, s.name AS service_name
      FROM gym_memberships m LEFT JOIN services s ON s.id = m.service_id
      WHERE m.customer_id = ? ORDER BY m.start_date DESC''', [customerId]);
  }

  Future<List<Map<String, dynamic>>> getBusinessGymMemberships(String businessId) async {
    final db = await database;
    return db.rawQuery('''SELECT m.*, s.name AS service_name, u.name AS customer_name
      FROM gym_memberships m LEFT JOIN services s ON s.id = m.service_id
      LEFT JOIN users u ON u.id = m.customer_id
      WHERE m.business_id = ? ORDER BY m.start_date DESC''', [businessId]);
  }

  Future<int> cancelGymMembership(int id, int customerId) async {
    final db = await database;
    return db.update('gym_memberships', {'status': 'cancelled'},
        where: "id = ? AND customer_id = ? AND status IN ('pending', 'confirmed')",
        whereArgs: [id, customerId]);
  }

  Future<int> decideGymMembership(int id, String businessId, bool accept) async {
    final db = await database;
    return db.update('gym_memberships',
        {'status': accept ? 'confirmed' : 'rejected'},
        where: "id = ? AND business_id = ? AND status = 'pending'",
        whereArgs: [id, businessId]);
  }

  Future<void> _createTables(Database db) async {
    await _createGymMemberships(db);
    await db.execute('''CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL, email TEXT NOT NULL UNIQUE,
      password TEXT NOT NULL, role TEXT NOT NULL, business_id TEXT
    )''');
    await db.execute('''CREATE TABLE services (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      business_id TEXT NOT NULL, name TEXT NOT NULL,
      price INTEGER NOT NULL, duration INTEGER NOT NULL,
      is_active INTEGER NOT NULL DEFAULT 1
    )''');
    await db.execute('''CREATE TABLE bookings (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      customer_id INTEGER NOT NULL, business_id TEXT NOT NULL,
      service_id INTEGER NOT NULL, date TEXT NOT NULL, time TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'pending',
      booked_price INTEGER, booked_duration INTEGER
    )''');
    await db.execute('''CREATE TABLE working_hours (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      business_id TEXT NOT NULL, day INTEGER NOT NULL,
      opening_time TEXT NOT NULL, closing_time TEXT NOT NULL,
      is_open INTEGER NOT NULL DEFAULT 1,
      UNIQUE(business_id, day)
    )''');
  }

  Future<void> _seed(Database db) async {
    for (final item in DefaultServices.services) {
      await db.insert('services', {
        'business_id': item[0], 'name': item[1],
        'price': item[2], 'duration': item[3],
      });
    }
    for (final id in ['barber1', 'clinic1', 'salon1', 'gym1']) {
      for (var day = 1; day <= 7; day++) {
        await db.insert('working_hours', {
          'business_id': id, 'day': day,
          'opening_time': '09:00', 'closing_time': '17:00',
          'is_open': day == 7 ? 0 : 1,
        });
      }
    }
  }

  // Add new defaults to existing installations without deleting bookings or
  // replacing services that owners have added themselves.
  Future<void> _upgradeDefaultServices(Database db) async {
    const retiredNames = <String, List<String>>{
      'clinic1': ['General Consultation', 'Dental Check-up', 'Blood Test', 'Vaccination'],
      'salon1': ['Skin Care'],
      'gym1': ['Cardio'],
    };
    for (final entry in retiredNames.entries) {
      for (final name in entry.value) {
        await db.update('services', {'is_active': 0},
            where: 'business_id = ? AND name = ? AND is_active = 1',
            whereArgs: [entry.key, name]);
      }
    }

    for (final item in DefaultServices.services) {
      final businessId = item[0] as String;
      if (businessId == 'barber1') continue; // Keep Barber exactly as it is.
      final name = item[1] as String;
      final existing = await db.query('services',
          columns: ['id'], where: 'business_id = ? AND name = ? AND is_active = 1',
          whereArgs: [businessId, name], limit: 1);
      if (existing.isEmpty) {
        await db.insert('services', {
          'business_id': businessId, 'name': name,
          'price': item[2], 'duration': item[3],
        });
      }
    }
  }

  // Demo-only local password login; not production authentication.
  Future<int> registerUser({required String name, required String email,
    required String password, required String role, String? businessId}) async {
    final db = await database;
    if (role != 'customer' && role != 'owner') throw Exception('Invalid role');
    return db.insert('users', {
      'name': name.trim(), 'email': email.trim().toLowerCase(),
      'password': password, 'role': role,
      'business_id': role == 'owner' ? businessId : null,
    });
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await database;
    final result = await db.query('users',
        where: 'email = ? AND password = ?',
        whereArgs: [email.trim().toLowerCase(), password], limit: 1);
    return result.isEmpty ? null : result.first;
  }

  Future<Map<String, dynamic>?> getUser(int userId) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [userId], limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<Service>> getServices(String businessId) async {
    final db = await database;
    final rows = await db.query('services',
        where: 'business_id = ? AND is_active = 1',
        whereArgs: [businessId], orderBy: 'id ASC');
    return rows.map(Service.fromMap).toList();
  }

  Future<Service?> getServiceById(int id) async {
    final db = await database;
    final rows = await db.query('services', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Service.fromMap(rows.first);
  }

  Future<int> addService(Service service) async {
    final db = await database;
    final values = service.toMap()..remove('id');
    return db.insert('services', values);
  }

  Future<int> updateService(Service service) async {
    if (service.id == null) return 0;
    final db = await database;
    final values = service.toMap()..remove('id');
    return db.update('services', values,
        where: 'id = ? AND business_id = ? AND is_active = 1',
        whereArgs: [service.id, service.businessId]);
  }

  // Soft delete preserves old appointment references.
  Future<int> deleteService(int serviceId, String businessId) async {
    final db = await database;
    return db.update('services', {'is_active': 0},
        where: 'id = ? AND business_id = ?', whereArgs: [serviceId, businessId]);
  }

  Future<List<Map<String, dynamic>>> getWorkingHours(String businessId) async {
    final db = await database;
    return db.query('working_hours', where: 'business_id = ?',
        whereArgs: [businessId], orderBy: 'day ASC');
  }

  Future<int> updateWorkingHours({required String businessId, required int day,
    required String openingTime, required String closingTime,
    required bool isOpen}) async {
    final db = await database;
    return db.insert('working_hours', {
      'business_id': businessId, 'day': day,
      'opening_time': openingTime, 'closing_time': closingTime,
      'is_open': isOpen ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<bool> isBusinessOpen(String businessId, DateTime date) async {
    final db = await database;
    final rows = await db.query('working_hours',
        where: 'business_id = ? AND day = ?',
        whereArgs: [businessId, date.weekday], limit: 1);
    return rows.isNotEmpty && rows.first['is_open'] == 1;
  }

  Future<List<Booking>> getCustomerBookings(int customerId) async {
    final db = await database;
    final rows = await db.query('bookings', where: 'customer_id = ?',
        whereArgs: [customerId], orderBy: 'date DESC, time DESC');
    return rows.map(Booking.fromMap).toList();
  }

  Future<List<Booking>> getBusinessBookings(String businessId) async {
    final db = await database;
    final rows = await db.query('bookings', where: 'business_id = ?',
        whereArgs: [businessId], orderBy: 'date ASC, time ASC');
    return rows.map(Booking.fromMap).toList();
  }

  int _minutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  // True when any active booking overlaps this proposed appointment.
  Future<bool> isTimeBooked({required String businessId, required String date,
    required String time, int duration = 30}) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT b.time, COALESCE(b.booked_duration, s.duration, 30) AS duration
      FROM bookings b LEFT JOIN services s ON b.service_id = s.id
      WHERE b.business_id = ? AND b.date = ?
        AND b.status IN ('pending', 'confirmed')
    ''', [businessId, date]);
    final start = _minutes(time);
    for (final row in rows) {
      final otherStart = _minutes(row['time'] as String);
      final otherEnd = otherStart + (row['duration'] as int);
      if (start < otherEnd && start + duration > otherStart) return true;
    }
    return false;
  }

  // Use a transaction: check working hours and conflicts again before inserting.
  Future<int> addBooking(Booking booking) async {
    final db = await database;
    return db.transaction((txn) async {
      final serviceRows = await txn.query('services',
          where: 'id = ? AND business_id = ? AND is_active = 1',
          whereArgs: [booking.serviceId, booking.businessId], limit: 1);
      if (serviceRows.isEmpty) throw Exception('Service unavailable');
      final service = Service.fromMap(serviceRows.first);
      final date = DateTime.parse(booking.date);
      final start = _minutes(booking.time);
      final appointmentDate = DateTime(date.year, date.month, date.day,
          start ~/ 60, start % 60);
      if (!appointmentDate.isAfter(DateTime.now())) {
        throw Exception('Choose a future appointment');
      }
      final hours = await txn.query('working_hours',
          where: 'business_id = ? AND day = ?',
          whereArgs: [booking.businessId, date.weekday], limit: 1);
      if (hours.isEmpty || hours.first['is_open'] != 1 ||
          start < _minutes(hours.first['opening_time'] as String) ||
          start + service.duration > _minutes(hours.first['closing_time'] as String)) {
        throw Exception('Outside business hours');
      }
      final existing = await txn.rawQuery('''
        SELECT b.time, COALESCE(b.booked_duration, s.duration, 30) AS duration
        FROM bookings b LEFT JOIN services s ON b.service_id = s.id
        WHERE b.business_id = ? AND b.date = ?
          AND b.status IN ('pending', 'confirmed')
      ''', [booking.businessId, booking.date]);
      for (final row in existing) {
        final otherStart = _minutes(row['time'] as String);
        final otherEnd = otherStart + (row['duration'] as int);
        if (start < otherEnd && start + service.duration > otherStart) {
          throw Exception('Appointment time is already booked');
        }
      }
      final values = booking.toMap()..remove('id');
      values['booked_price'] = service.price;
      values['booked_duration'] = service.duration;
      return txn.insert('bookings', values);
    });
  }

  Future<int> updateBookingStatus(int id, String status) async {
    if (!['pending', 'confirmed', 'rejected', 'cancelled'].contains(status)) {
      throw Exception('Invalid status');
    }
    final db = await database;
    return db.update('bookings', {'status': status},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<int> cancelBooking(int id, int customerId) async {
    final db = await database;
    return db.update('bookings', {'status': 'cancelled'},
        where: "id = ? AND customer_id = ? AND status IN ('pending','confirmed')",
        whereArgs: [id, customerId]);
  }

  Future<int> acceptBooking(int id, String businessId) async {
    final db = await database;
    return db.update('bookings', {'status': 'confirmed'},
        where: "id = ? AND business_id = ? AND status = 'pending'",
        whereArgs: [id, businessId]);
  }

  Future<int> rejectBooking(int id, String businessId) async {
    final db = await database;
    return db.update('bookings', {'status': 'rejected'},
        where: "id = ? AND business_id = ? AND status = 'pending'",
        whereArgs: [id, businessId]);
  }

  Future<void> close() async {
    if (_database != null) await _database!.close();
    _database = null;
  }
}