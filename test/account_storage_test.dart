import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/models/user_model.dart';
import 'package:my_vegetals_place/models/user_settings_model.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/services/account_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('SQLite stores and restores the profile and preferences', () async {
    final storage =
        await SqliteAccountStorage.open(databasePath: inMemoryDatabasePath);
    addTearDown(storage.close);
    const user = UserModel(
      id: 'local-test-user',
      fullName: 'Amina Kanku',
      phone: '+243 811 222 333',
      commune: 'Nsele',
      preferredLanguage: 'Français',
      latitude: -4.325,
      longitude: 15.322,
    );
    const settings = UserSettingsModel(
      mobileMoneyProvider: 'Orange Money',
      mobileMoneyNumber: '+243 811 222 333',
      notifyAlerts: true,
      notifyWeather: false,
      notifyMarket: true,
      notifyTasks: false,
      themeMode: 'dark',
    );

    await storage.save(user, settings);
    final restored = await storage.load();

    expect(restored?.user.toJson(), user.toJson());
    expect(restored?.settings.toJson(), settings.toJson());
  });

  test('provider completes and restores initial setup through SQLite',
      () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final storage =
        await SqliteAccountStorage.open(databasePath: inMemoryDatabasePath);
    addTearDown(storage.close);
    final provider = AgriProvider(
      preferences: preferences,
      accountStorage: storage,
    )..loadInitialData();

    await provider.restoreAccountSettings();
    expect(provider.requiresInitialSetup, isTrue);
    expect(provider.user, isNull);

    await provider.completeInitialSetup(
      user: const UserModel(
        id: 'local-user',
        fullName: 'Amina Kanku',
        phone: '+243 811 222 333',
        commune: 'Nsele',
        preferredLanguage: 'Français',
      ),
      notificationsEnabled: false,
    );

    final restored = AgriProvider(
      preferences: preferences,
      accountStorage: storage,
    )..loadInitialData();
    await restored.restoreAccountSettings();

    expect(restored.requiresInitialSetup, isFalse);
    expect(restored.user?.fullName, 'Amina Kanku');
    expect(restored.settings.notifyAlerts, isFalse);
  });
}
