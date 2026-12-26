import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/screens/dashboard_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('dashboard shows the brand and a useful crop summary',
      (tester) async {
    final provider = AgriProvider()..loadInitialData();
    var openedCrops = false;

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: DashboardScreen(
              onNavigateToCrops: () => openedCrops = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final brandHeader = find.text('My Vegetals Place');
    final headerTop = tester.getTopLeft(brandHeader).dy;
    expect(find.text('Accueil'), findsNothing);
    expect(find.text('My Vegetals Place'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    final logo = tester.widget<Image>(find.byType(Image));
    expect(logo.image, isA<AssetImage>());
    expect((logo.image as AssetImage).assetName, 'assets/logo_mvp.png');
    expect(find.text('Bonjour, Gloria'), findsOneWidget);
    expect(find.text('Bonjour, Gloria 👋'), findsNothing);
    expect(find.text('État de vos cultures'), findsOneWidget);
    expect(find.text('Actions rapides'), findsNothing);
    expect(find.text('Dernières données du sol'), findsNothing);

    await tester.tap(find.byTooltip('Toutes les conversations'));
    await tester.pumpAndSettle();
    expect(find.text('Toutes les conversations'), findsOneWidget);
    expect(find.text('Aucune conversation pour le moment'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final allCrops = find.text('Toutes les cultures');
    await tester.ensureVisible(allCrops);
    expect(tester.getTopLeft(brandHeader).dy, headerTop);
    await tester.tap(allCrops);
    expect(openedCrops, isTrue);
  });
}
