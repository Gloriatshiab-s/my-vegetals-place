import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/agri_provider.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/account_storage.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final supportsSqlite = !kIsWeb &&
      {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform);
  final accountStorage =
      supportsSqlite ? await SqliteAccountStorage.open() : null;
  final provider = AgriProvider(
    preferences: preferences,
    accountStorage: accountStorage,
  )..loadInitialData();
  await provider.restoreAccountSettings();
  await provider.restoreSavedJournals();
  provider.startWeatherUpdates();
  runApp(MyVegetalsPlaceApp(provider: provider));
}

class MyVegetalsPlaceApp extends StatelessWidget {
  const MyVegetalsPlaceApp({super.key, required this.provider});

  final AgriProvider provider;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: provider,
      child: Consumer<AgriProvider>(
        builder: (context, provider, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'My Vegetals Place',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: switch (provider.settings.themeMode) {
            'light' => ThemeMode.light,
            'dark' => ThemeMode.dark,
            _ => ThemeMode.system,
          },
          home: provider.requiresInitialSetup
              ? const OnboardingScreen()
              : const MainShell(),
        ),
      ),
    );
  }
}
