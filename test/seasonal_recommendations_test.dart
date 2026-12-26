import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/models/crop_category.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/screens/advice_screen.dart';
import 'package:my_vegetals_place/services/mock_agri_service.dart';
import 'package:my_vegetals_place/services/seasonal_ai_service.dart';
import 'package:provider/provider.dart';

void main() {
  test('monthly suggestions cover every crop category', () {
    final service = SeasonalAiService();

    for (var month = 1; month <= 12; month++) {
      expect(
        service.groupedByCategory(month).keys.toSet(),
        CropCategory.values.toSet(),
        reason: 'Month $month should have suggestions in every category',
      );
    }
    final rainySeasonSuggestions = service.groupedByCategory(12);
    expect(
      rainySeasonSuggestions.values
          .fold<int>(0, (total, crops) => total + crops.length),
      greaterThanOrEqualTo(20),
    );
  });

  test('guides follow the selected season and include practical steps', () {
    final service = MockAgriService();
    final rainyGuides = service.fetchGuides(12);
    final dryGuides = service.fetchGuides(7);

    expect(
      rainyGuides.any((guide) => guide.title.contains('saison sèche')),
      isFalse,
    );
    expect(
      rainyGuides.any(
        (guide) => guide.seasonLabel.toLowerCase().contains('pluies'),
      ),
      isTrue,
    );
    expect(
      dryGuides.any(
        (guide) => guide.seasonLabel.toLowerCase().contains('saison sèche'),
      ),
      isTrue,
    );
    expect(
      [...rainyGuides, ...dryGuides].every((guide) => guide.details.isNotEmpty),
      isTrue,
    );
  });

  testWidgets('tapping a seasonal guide opens its practical details',
      (tester) async {
    final provider = AgriProvider()..loadInitialData();
    final guide = provider.guides.first;

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(body: AdviceScreen()),
        ),
      ),
    );

    final guideTitle = find.text(guide.title);
    await tester.scrollUntilVisible(
      guideTitle,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(guideTitle);
    await tester.pumpAndSettle();

    expect(find.text('À faire'), findsOneWidget);
    expect(find.text(guide.details.first), findsOneWidget);
  });
}
