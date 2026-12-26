import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/main.dart';
import 'package:my_vegetals_place/models/user_settings_model.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/screens/crops_screen.dart';
import 'package:my_vegetals_place/screens/main_shell.dart';
import 'package:my_vegetals_place/screens/profile_screen.dart';
import 'package:my_vegetals_place/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('legacy irrigation alert preference migrates to crop tasks', () {
    final settings = UserSettingsModel.fromJson({
      'notifyIrrigation': false,
    });

    expect(settings.notifyTasks, isFalse);
    expect(settings.toJson(), containsPair('notifyTasks', isFalse));
    expect(settings.toJson(), isNot(contains('notifyIrrigation')));
  });

  testWidgets('dark theme gives primary text sufficient contrast',
      (tester) async {
    final provider = AgriProvider()..loadInitialData();
    provider.updateSettings(provider.settings.copyWith(themeMode: 'dark'));

    await tester.pumpWidget(MyVegetalsPlaceApp(provider: provider));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final darkTheme = app.darkTheme!;
    final greeting = tester.widget<Text>(find.text('Bonjour, Gloria'));
    final textColor = greeting.style!.color!;
    final surfaceColor = darkTheme.scaffoldBackgroundColor;
    final luminances = [
      textColor.computeLuminance(),
      surfaceColor.computeLuminance(),
    ]..sort();
    final contrastRatio = (luminances.last + 0.05) / (luminances.first + 0.05);

    expect(app.themeMode, ThemeMode.dark);
    expect(contrastRatio, greaterThan(4.5));
    expect(surfaceColor, isNot(Colors.black));
  });

  testWidgets('settings tab label fits on a phone width', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final provider = AgriProvider()..loadInitialData();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Réglages'));
    await tester.pumpAndSettle();

    expect(find.text('Paramètres'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('main page title stays visible while the page scrolls',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final provider = AgriProvider()..loadInitialData();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cultures').last);
    await tester.pumpAndSettle();

    final pinnedTitle = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Cultures'),
    );
    expect(pinnedTitle, findsOneWidget);
    final cropsList = find.descendant(
      of: find.byType(CropsScreen),
      matching: find.byType(ListView),
    );
    await tester.drag(cropsList, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(pinnedTitle, findsOneWidget);
  });

  testWidgets('settings page opens dedicated preference screens',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final provider = AgriProvider()..loadInitialData();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(body: ProfileScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('Adresse à renseigner'), findsOneWidget);
    expect(find.text('Mes Boîtiers IoT'), findsOneWidget);
    expect(find.text('Langue'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Notification'), findsOneWidget);
    expect(find.text('Thème'), findsOneWidget);
    expect(find.text('Abonnement'), findsOneWidget);
    expect(find.text('Paiement'), findsOneWidget);
    expect(find.text('Déconnexion'), findsOneWidget);
    final profileEntry = find.widgetWithText(ListTile, 'Profil');
    await tester.ensureVisible(profileEntry);
    await tester.pumpAndSettle();

    expect(find.text('Français'), findsOneWidget);
    await tester.tap(profileEntry);
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Informations personnelles'), findsOneWidget);
    expect(find.text('Partager ma position'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-address')), findsOneWidget);
    expect(find.textContaining('coordonnées GPS ne sont pas affichées'),
        findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('profile-address')),
      'Limete',
    );
    final saveProfile = find.text('Enregistrer le profil');
    await tester.ensureVisible(saveProfile);
    await tester.tap(saveProfile);
    await tester.pumpAndSettle();
    expect(find.text('Limete'), findsOneWidget);

    await tester.tap(find.widgetWithText(ListTile, 'Notification'));
    await tester.pumpAndSettle();
    expect(find.text('Suivi de mes cultures'), findsOneWidget);
    expect(find.text('Tâches du journal de culture'), findsOneWidget);
    expect(find.text('Activités et météo'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Thème'));
    await tester.pumpAndSettle();
    expect(find.text('Mode d’affichage'), findsOneWidget);
    expect(find.text('Automatique'), findsOneWidget);
    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();
    expect(provider.settings.themeMode, 'dark');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Abonnement'));
    await tester.pumpAndSettle();
    expect(find.text('Formule actuelle'), findsOneWidget);
    expect(find.textContaining('Aucun paiement actif'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Paiement'));
    await tester.pumpAndSettle();
    expect(find.text('Ajouter un moyen de paiement'), findsOneWidget);
    expect(find.text('Aucun paiement enregistré.'), findsOneWidget);
  });

  test('profile and preferences survive restoring the provider', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final provider = AgriProvider(preferences: preferences)..loadInitialData();

    provider.updateUser(
      provider.user!.copyWith(
        fullName: 'Amina Kanku',
        commune: 'Nsele',
        latitude: -4.325,
        longitude: 15.322,
      ),
    );
    provider.updateSettings(
      provider.settings.copyWith(
        mobileMoneyProvider: 'Orange Money',
        mobileMoneyNumber: '+243 811 222 333',
        notifyMarket: true,
        themeMode: 'dark',
      ),
    );
    await provider.persistAccountSettings();

    final restored = AgriProvider(preferences: preferences)..loadInitialData();
    await restored.restoreAccountSettings();

    expect(restored.user!.fullName, 'Amina Kanku');
    expect(restored.user!.locationLabel, 'Nsele');
    expect(restored.user!.latitude, -4.325);
    expect(restored.user!.longitude, 15.322);
    expect(restored.settings.mobileMoneyProvider, 'Orange Money');
    expect(restored.settings.mobileMoneyNumber, '+243 811 222 333');
    expect(restored.settings.notifyMarket, isTrue);
    expect(restored.settings.themeMode, 'dark');
  });
}
