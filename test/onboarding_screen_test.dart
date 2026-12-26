import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/main.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/screens/main_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('first launch collects and stores a local profile',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final provider = AgriProvider(preferences: preferences)..loadInitialData();
    await provider.restoreAccountSettings();

    await tester.pumpWidget(MyVegetalsPlaceApp(provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Bienvenue sur My Vegetals Place'), findsOneWidget);
    expect(find.byType(MainShell), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('onboarding-name')),
      'Amina Kanku',
    );
    await tester.enterText(
      find.byKey(const ValueKey('onboarding-phone')),
      '+243 811 222 333',
    );
    await tester.enterText(
      find.byKey(const ValueKey('onboarding-commune')),
      'Nsele',
    );
    await tester.tap(find.byKey(const ValueKey('onboarding-notifications')));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('onboarding-submit')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('onboarding-submit')));
    await tester.pumpAndSettle();

    expect(find.byType(MainShell), findsOneWidget);
    expect(provider.user?.fullName, 'Amina Kanku');
    expect(provider.user?.phone, '+243 811 222 333');
    expect(provider.user?.commune, 'Nsele');
    expect(provider.settings.notifyAlerts, isTrue);
    expect(provider.settings.notifyTasks, isTrue);
    expect(provider.settings.notifyWeather, isTrue);
    expect(provider.requiresInitialSetup, isFalse);

    final restored = AgriProvider(preferences: preferences)..loadInitialData();
    await restored.restoreAccountSettings();
    expect(restored.user?.fullName, 'Amina Kanku');
    expect(restored.user?.commune, 'Nsele');
  });
}
