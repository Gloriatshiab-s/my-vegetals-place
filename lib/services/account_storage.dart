import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';
import '../models/user_settings_model.dart';

class AccountRecord {
  const AccountRecord({
    required this.user,
    required this.settings,
  });

  final UserModel user;
  final UserSettingsModel settings;
}

abstract interface class AccountStorage {
  Future<AccountRecord?> load();

  Future<void> save(UserModel user, UserSettingsModel settings);
}

class SqliteAccountStorage implements AccountStorage {
  SqliteAccountStorage._(this._database);

  static const _databaseName = 'my_vegetals_place.db';
  final Database _database;

  static Future<SqliteAccountStorage> open({String? databasePath}) async {
    final resolvedPath =
        databasePath ?? path.join(await getDatabasesPath(), _databaseName);
    final database = await openDatabase(
      resolvedPath,
      version: 1,
      onCreate: _createSchema,
    );
    return SqliteAccountStorage._(database);
  }

  static Future<void> _createSchema(Database database, int version) async {
    await database.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        userId TEXT NOT NULL,
        fullName TEXT NOT NULL,
        phone TEXT NOT NULL,
        commune TEXT NOT NULL,
        preferredLanguage TEXT NOT NULL,
        email TEXT NOT NULL,
        latitude REAL,
        longitude REAL
      )
    ''');
    await database.execute('''
      CREATE TABLE user_settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        mobileMoneyProvider TEXT NOT NULL,
        mobileMoneyNumber TEXT NOT NULL,
        aiFeesEnabled INTEGER NOT NULL,
        notifyAlerts INTEGER NOT NULL,
        notifyWeather INTEGER NOT NULL,
        notifyMarket INTEGER NOT NULL,
        notifyTasks INTEGER NOT NULL,
        themeMode TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<AccountRecord?> load() async {
    final profileRows = await _database.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: const [1],
      limit: 1,
    );
    if (profileRows.isEmpty) return null;

    final settingsRows = await _database.query(
      'user_settings',
      where: 'id = ?',
      whereArgs: const [1],
      limit: 1,
    );
    final profile = profileRows.single;
    final user = UserModel(
      id: profile['userId'] as String,
      fullName: profile['fullName'] as String,
      phone: profile['phone'] as String,
      commune: profile['commune'] as String,
      preferredLanguage: profile['preferredLanguage'] as String,
      email: profile['email'] as String,
      latitude: (profile['latitude'] as num?)?.toDouble(),
      longitude: (profile['longitude'] as num?)?.toDouble(),
    );
    final settings = settingsRows.isEmpty
        ? const UserSettingsModel()
        : _settingsFromRow(settingsRows.single);
    return AccountRecord(user: user, settings: settings);
  }

  @override
  Future<void> save(UserModel user, UserSettingsModel settings) async {
    await _database.transaction((transaction) async {
      await transaction.insert(
        'user_profile',
        {
          'id': 1,
          'userId': user.id,
          'fullName': user.fullName,
          'phone': user.phone,
          'commune': user.commune,
          'preferredLanguage': user.preferredLanguage,
          'email': user.email,
          'latitude': user.latitude,
          'longitude': user.longitude,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await transaction.insert(
        'user_settings',
        _settingsToRow(settings),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<void> close() => _database.close();

  static UserSettingsModel _settingsFromRow(Map<String, Object?> row) =>
      UserSettingsModel(
        mobileMoneyProvider: row['mobileMoneyProvider'] as String,
        mobileMoneyNumber: row['mobileMoneyNumber'] as String,
        aiFeesEnabled: row['aiFeesEnabled'] == 1,
        notifyAlerts: row['notifyAlerts'] == 1,
        notifyWeather: row['notifyWeather'] == 1,
        notifyMarket: row['notifyMarket'] == 1,
        notifyTasks: row['notifyTasks'] == 1,
        themeMode: row['themeMode'] as String,
      );

  static Map<String, Object?> _settingsToRow(UserSettingsModel settings) => {
        'id': 1,
        'mobileMoneyProvider': settings.mobileMoneyProvider,
        'mobileMoneyNumber': settings.mobileMoneyNumber,
        'aiFeesEnabled': settings.aiFeesEnabled ? 1 : 0,
        'notifyAlerts': settings.notifyAlerts ? 1 : 0,
        'notifyWeather': settings.notifyWeather ? 1 : 0,
        'notifyMarket': settings.notifyMarket ? 1 : 0,
        'notifyTasks': settings.notifyTasks ? 1 : 0,
        'themeMode': settings.themeMode,
      };
}
