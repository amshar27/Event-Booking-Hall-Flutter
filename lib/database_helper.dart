import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _database;

  // Singleton pattern to get the instance of the database
  static Future<Database> getDatabase() async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  // Initialize the database
  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'eventhall.db');

    return await openDatabase(
      path,
      version: 3, // Update the version number---- here
      onCreate: (db, version) async {
        // Create the 'users' table
        await db.execute('''
          CREATE TABLE users(
            userid INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT,
            phone TEXT,
            username TEXT,
            password TEXT
          )
        ''');

        // Create the 'hallbook' table with a reference to the 'users' table
        await db.execute('''
          CREATE TABLE hallbook(
            bookid INTEGER PRIMARY KEY AUTOINCREMENT,
            userid INTEGER,
            bookdate TEXT,
            booktime TEXT,
            eventdate TEXT,
            eventtime TEXT,
            halltype TEXT,
            additem TEXT,
            price REAL,
            FOREIGN KEY(userid) REFERENCES users(userid)
          )
        ''');

        // Create administrator table
        await db.execute('''
          CREATE TABLE administrator(
            adminid INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT,
            password TEXT
          )
        ''');

        // Insert the default admin account after table creation
        await _insertDefaultAdmin(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Handle database upgrades (like adding or modifying tables)
        if (oldVersion < newVersion) {
          await db.execute('DROP TABLE IF EXISTS hallbook');
          await db.execute('''
            CREATE TABLE hallbook(
              bookid INTEGER PRIMARY KEY AUTOINCREMENT,
              userid INTEGER,
              bookdate TEXT,
              booktime TEXT,
              eventdate TEXT,
              eventtime TEXT,
              halltype TEXT,
              additem TEXT,
              price REAL,
              FOREIGN KEY(userid) REFERENCES users(userid)
            )
          ''');

          // Ensure that the administrator table is also created if necessary
          await db.execute(''' 
            CREATE TABLE IF NOT EXISTS administrator(
              adminid INTEGER PRIMARY KEY AUTOINCREMENT,
              username TEXT,
              password TEXT
            )
          ''');

          // Reinsert the default admin if the table is empty
          await _insertDefaultAdmin(db);
        }
      },
    );
  }

  // Method to insert default admin if not present
  static Future<void> _insertDefaultAdmin(Database db) async {
    // Check if the administrator table has any records
    List<Map<String, dynamic>> result = await db.query('administrator');
    
    // If no records exist, insert the default admin account
    if (result.isEmpty) {
      await db.insert('administrator', {
        'username': 'admin', // Default admin username
        'password': 'admin123', // Default admin password
      });
    }
  }

  // Method to update a booking
  static Future<void> updateBooking(Map<String, dynamic> updatedBooking) async {
    final db = await getDatabase();

    // Ensure that we never set `userid` to NULL
    if (updatedBooking['userid'] == null) {
      throw Exception('User ID cannot be null');
    }

    print("Updated booking data: $updatedBooking");  // Debugging statement to check the updated data

    await db.update(
      'hallbook',
      {
        'bookid': updatedBooking['bookid'],
        'userid': updatedBooking['userid'], 
        'bookdate': updatedBooking['bookdate'],
        'booktime': updatedBooking['booktime'],
        'eventdate': updatedBooking['eventdate'],
        'eventtime': updatedBooking['eventtime'],
        'halltype': updatedBooking['halltype'],
        'additem': updatedBooking['additem'],
        'price': updatedBooking['price'],
      },
      where: 'bookid = ?',
      whereArgs: [updatedBooking['bookid']],
    );
  }



  // Insert a user
  static Future<void> insertUser(String name, String email, String phone, String username, String password) async {
    final db = await getDatabase();
    await db.insert('users', {
      'name': name,
      'email': email,
      'phone': phone,
      'username': username,
      'password': password,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Get user by email for login
  static Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await getDatabase();
    final result = await db.query('users', where: 'email = ?', whereArgs: [email]);
    return result.isNotEmpty ? result.first : null;
  }

  // Method to fetch user by ID (returns a map containing user details)
static Future<Map<String, dynamic>?> getUserById(int userId) async {
  final db = await getDatabase();
  
  // Query the 'users' table to get user details by ID
  final result = await db.query(
    'users',
    where: 'userid = ?',
    whereArgs: [userId],
  );

  // If the result is not empty, return the first user (since IDs are unique)
  return result.isNotEmpty ? result.first : null;
}

  // Insert a booking
  static Future<void> insertBooking(String bookDate, String bookTime, String hallType, String additionalItems, double price, int userId, String eventDate, String eventTime) async {
    final db = await getDatabase();
    String currentDate = DateTime.now().toUtc().add(Duration(hours: 8)).toString().split(' ')[0];
    String currentTime = DateTime.now().toUtc().add(Duration(hours: 8)).toString().split(' ')[1].split('.')[0];

    await db.insert('hallbook', {
      'bookdate': currentDate,
      'booktime': currentTime,
      'eventdate': eventDate,
      'eventtime': eventTime,
      'halltype': hallType,
      'additem': additionalItems,
      'price': price,
      'userid': userId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Insert an administrator into the 'administrator' table
  static Future<void> insertAdministrator(String username, String password) async {
    final db = await getDatabase();
    
    await db.insert('administrator', {
      'username': username,
      'password': password,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Retrieve all users from the 'users' table
  static Future<List<Map<String, dynamic>>> getUsers() async {
    final db = await getDatabase();
    return await db.query('users');
  }

  // Retrieve all bookings from the 'hallbook' table
  static Future<List<Map<String, dynamic>>> getBookings() async {
    final db = await getDatabase();
    return await db.query('hallbook');
  }

  // Retrieve all administrators from the 'administrator' table
  static Future<List<Map<String, dynamic>>> getAdministrators() async {
    final db = await getDatabase();
    return await db.query('administrator');
  }

  // Update user info
  static Future<int> updateUser(int userid, Map<String, dynamic> userData) async {
    final db = await getDatabase();
    return await db.update('users', userData, where: 'userid = ?', whereArgs: [userid]);
  }

  static Future<int> updateUserById(int userid, Map<String, dynamic> userData) async {
    final db = await getDatabase();
    return await db.update('users', userData, where: 'userid = ?', whereArgs: [userid]);
  }

  // Delete user
  static Future<void> deleteUser(int userid) async {
    final db = await getDatabase();
  
    // First, delete the related bookings in the hallbook table
    await db.delete('hallbook', where: 'userid = ?', whereArgs: [userid]);

    // Then, delete the user from the users table
    await db.delete('users', where: 'userid = ?', whereArgs: [userid]);
  }

  // Delete a booking from the 'hallbook' table
  static Future<void> deleteBooking(int bookId) async {
    final db = await getDatabase();
    
    await db.delete(
      'hallbook', 
      where: 'bookid = ?', 
      whereArgs: [bookId]
    );
  }

  // Delete an administrator from the 'administrator' table
  static Future<void> deleteAdministrator(int adminId) async {
    final db = await getDatabase();

    await db.delete(
      'administrator',
      where: 'adminid = ?',
      whereArgs: [adminId],
    );
  }

  // Fetch all bookings from the 'hallbook' table and join with 'users' table to get the user name
  static Future<List<Map<String, dynamic>>> getAllBookings() async {
    final db = await getDatabase();

    // Query 'hallbook' and join it with 'users' to get 'name' from users table
    final bookings = await db.rawQuery('''
      SELECT hallbook.bookid, hallbook.userid, hallbook.bookdate, hallbook.booktime, hallbook.eventdate, 
      hallbook.eventtime, hallbook.halltype, hallbook.additem, hallbook.price, users.name 
      FROM hallbook
      JOIN users ON hallbook.userid = users.userid
    ''');

    // If there is no name, provide a default value
    bookings.forEach((booking) {
      if (booking['name'] == null) {
        booking['name'] = 'Unknown Name'; // Default value if name is missing
      }
      if (booking['halltype'] == null) {
        booking['halltype'] = 'No Hall'; // Default value if halltype is missing
      }
      if (booking['bookdate'] == null) {
        booking['bookdate'] = 'No Date'; // Default value if bookdate is missing
      }
      if (booking['booktime'] == null) {
        booking['booktime'] = 'No Time'; // Default value if booktime is missing
      }
      if (booking['eventdate'] == null) {
        booking['eventdate'] = 'No Event Date'; // Default value if eventdate is missing
      }
      if (booking['eventtime'] == null) {
        booking['eventtime'] = 'No Event Time'; // Default value if eventtime is missing
      }
    });

    return bookings;
  }

  // Validate admin login
  static Future<bool> validateAdminLogin(String username, String password) async {
    final db = await getDatabase();
    final result = await db.query(
      'administrator',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  // Close the database
  static Future close() async {
    final db = await getDatabase();
    db.close();
  }
}
