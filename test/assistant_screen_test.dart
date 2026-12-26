import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/screens/assistant_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('assistant exposes separate conversation threads',
      (tester) async {
    final provider = AgriProvider()..loadInitialData();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(body: AssistantScreen()),
        ),
      ),
    );

    expect(
        find.text('Posez votre question pour démarrer cette discussion. '
            'Chaque discussion garde son propre historique.'),
        findsOneWidget);
    expect(find.byTooltip('Joindre une photo'), findsOneWidget);
    expect(find.byTooltip('Dicter un message'), findsOneWidget);

    await tester.tap(find.byTooltip('Joindre une photo'));
    await tester.pumpAndSettle();
    expect(find.text('Choisir dans la galerie'), findsOneWidget);
    expect(find.text('Prendre une photo'), findsOneWidget);
    await tester.tapAt(const Offset(400, 100));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Nouvelle discussion'));
    await tester.pump();
    expect(provider.assistantConversations, hasLength(1));

    await tester.tap(find.byTooltip('Discussions'));
    await tester.pumpAndSettle();
    expect(find.text('Discussions IA'), findsOneWidget);
    expect(find.text('Aucun message'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
