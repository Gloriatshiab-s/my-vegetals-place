import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/screens/marketplace_conversations_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('marketplace messages are grouped in the conversations inbox',
      (tester) async {
    final provider = AgriProvider()..loadInitialData();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: MarketplaceConversationsScreen()),
      ),
    );

    expect(find.text('Aucune conversation pour le moment'), findsOneWidget);
    await tester.tap(find.text('Voir les offres'));
    await tester.pumpAndSettle();

    expect(find.text('Marketplace Directe'), findsOneWidget);
    await tester.tap(find.text('Acheter / Discuter').first);
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(
        find.byType(TextField), 'Bonjour, est-ce disponible ?');
    await tester.tap(find.byTooltip('Envoyer'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();

    expect(find.text('Toutes les conversations'), findsOneWidget);
    expect(find.text('Maman Clarisse'), findsOneWidget);
    expect(find.textContaining('Vous : Bonjour, est-ce disponible ?'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
