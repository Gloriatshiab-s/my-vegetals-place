import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/models/market_offer_model.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/screens/marketplace_conversations_screen.dart';
import 'package:my_vegetals_place/screens/marketplace_screen.dart';
import 'package:my_vegetals_place/widgets/sell_harvest_sheet.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('seller can edit an offer instead of opening a chat',
      (tester) async {
    final provider = AgriProvider()..loadInitialData();
    final ownOffer = MarketOfferModel(
      id: 'own_offer',
      cropName: 'Amarante',
      priceCdf: 5000,
      quantity: '10 kg',
      sellerName: provider.user!.fullName,
      location: provider.user!.commune,
      harvestDate: DateTime(2026),
    );
    provider.offers = [ownOffer, ...provider.offers];

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(body: MarketplaceScreen()),
        ),
      ),
    );

    final editButton = find.text('Modifier mon offre').first;
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const ValueKey('edit-offer-quantity')), '25 kg disponibles');
    await tester.enterText(
        find.byKey(const ValueKey('edit-offer-price')), '12000');
    await tester.enterText(find.byKey(const ValueKey('edit-offer-description')),
        'Récolte du jour');
    final saveButton = find.text('Enregistrer les modifications');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final updatedOffer =
        provider.offers.firstWhere((offer) => offer.id == ownOffer.id);
    expect(updatedOffer.quantity, '25 kg disponibles');
    expect(updatedOffer.priceCdf, 12000);
    expect(updatedOffer.description, 'Récolte du jour');
    expect(provider.marketplaceMessagesFor(ownOffer.id), isEmpty);
    expect(find.byType(MarketplaceScreen), findsOneWidget);
    expect(find.byType(MarketplaceConversationScreen), findsNothing);
  });

  testWidgets('sale quantity accepts units such as kg', (tester) async {
    final provider = AgriProvider()..loadInitialData();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => SellHarvestSheet.show(
                    context,
                    preselectedParcelId: 'p1',
                  ),
                  child: const Text('Vendre'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Vendre'));
    await tester.pumpAndSettle();

    final quantityField = tester.widget<TextField>(
      find.byKey(const ValueKey('sale-quantity')),
    );
    expect(quantityField.keyboardType, TextInputType.text);
    await tester.enterText(
      find.byKey(const ValueKey('sale-quantity')),
      '25 kg',
    );
    await tester.enterText(
      find.byKey(const ValueKey('sale-price')),
      '12000',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('sale-quantity')))
          .controller!
          .text,
      '25 kg',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('sale-price')))
          .controller!
          .text,
      '12000',
    );
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Confirmer'),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmer'));
    await tester.pumpAndSettle();

    expect(provider.offers.first.quantity, '25 kg');
  });
}
