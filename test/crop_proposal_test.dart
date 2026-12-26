import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/models/seasonal_crop_recommendation.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/screens/crops_screen.dart';
import 'package:my_vegetals_place/widgets/propose_crop_sheet.dart';
import 'package:my_vegetals_place/widgets/start_cultivation_sheet.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('crop proposal button sits beside the search field',
      (tester) async {
    final provider = AgriProvider()..loadInitialData();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(body: CropsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final search = find.byType(TextField).first;
    final propose = find.byTooltip('Proposer une culture');
    expect(propose, findsOneWidget);
    expect(tester.getRect(propose).center.dx,
        greaterThan(tester.getRect(search).center.dx));
    expect(
      (tester.getRect(propose).center.dy - tester.getRect(search).center.dy)
          .abs(),
      lessThan(8),
    );
    expect(find.text('Proposer une culture, même hors saison'), findsNothing);
  });

  testWidgets('user can ask for advice and plant a custom out-of-season crop',
      (tester) async {
    final provider = AgriProvider()..loadInitialData();
    SeasonalCropRecommendation? proposedCrop;

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async {
                    final proposal = await ProposeCropSheet.show(context);
                    proposedCrop = proposal;
                    if (proposal != null && context.mounted) {
                      await StartCultivationSheet.show(context, proposal);
                    }
                  },
                  child: const Text('Proposer'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Proposer'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('proposed-crop-name')),
      'Amarante',
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('proposed-crop-name')),
          )
          .controller!
          .text,
      'Amarante',
    );
    final continueButton = find.text('Continuer vers les conseils IA');
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(proposedCrop?.name, 'Amarante');
    expect(find.text('Cultiver Amarante'), findsOneWidget);
    expect(
      find.textContaining(
          'Une période non idéale ne bloque pas la plantation.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Parcelle 01'));
    await tester.pumpAndSettle();
    expect(find.text('Conseils IA selon la parcelle'), findsOneWidget);

    final confirmButton = find.text('Confirmer la plantation');
    await tester.ensureVisible(confirmButton);
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(provider.parcelById('p1').crop.name, 'Amarante');
  });
}
