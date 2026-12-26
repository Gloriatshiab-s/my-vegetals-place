import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/models/chat_message_model.dart';
import 'package:my_vegetals_place/models/crop_category.dart';
import 'package:my_vegetals_place/models/garden_journal_model.dart';
import 'package:my_vegetals_place/models/seasonal_crop_recommendation.dart';
import 'package:my_vegetals_place/providers/agri_provider.dart';
import 'package:my_vegetals_place/screens/garden_journal_screen.dart';
import 'package:my_vegetals_place/services/gemini_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('daily tasks are AI-generated per crop and refresh once per day',
      () async {
    final gemini = _FakeGeminiService();
    final provider = AgriProvider(gemini: gemini)..loadInitialData();

    await provider.ensureDailyJournalTasks('p1');
    await provider.ensureDailyJournalTasks('p2');
    await provider.ensureDailyJournalTasks('p1');

    expect(gemini.requestedCrops, ['Tomates', 'Piment']);
    expect(
      provider.journalForParcel('p1').tasks.first.title,
      'Inspecter les feuilles de Tomates',
    );
    expect(
      provider.journalForParcel('p2').tasks.first.title,
      'Inspecter les feuilles de Piment',
    );
    expect(provider.journalForParcel('p1').tasks.first.isAiGenerated, isTrue);
    expect(provider.journalForParcel('p1').tasksGeneratedOn, isNotNull);

    await provider.ensureDailyJournalTasks('p1', force: true);
    expect(gemini.requestedCrops, ['Tomates', 'Piment', 'Tomates']);
  });

  test('assistant sends the selected image bytes to Gemini', () async {
    final gemini = _FakeGeminiService();
    final provider = AgriProvider(gemini: gemini)..loadInitialData();
    final imageBytes = Uint8List.fromList([1, 2, 3, 4]);

    await provider.addMessage(
      'Que vois-tu sur cette feuille ?',
      imageLabel: 'feuille.jpg',
      imageBytes: imageBytes,
    );

    expect(gemini.receivedImageBytes, same(imageBytes));
    expect(provider.messages.first.imageBytes, same(imageBytes));
    expect(provider.messages.last.text, 'Analyse agronomique terminée.');
  });

  test('notes and photos persist only in their own crop journal', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final provider = AgriProvider(preferences: preferences)..loadInitialData();

    await provider.saveJournalNote(
      'p1',
      noteId: 'note-1',
      text: 'Les feuilles sont bien vertes.',
    );
    await provider.saveJournalNote(
      'p1',
      noteId: 'note-2',
      text: 'Une nouvelle feuille est apparue.',
    );
    await provider.addJournalPhoto('p1', 'tomate.jpg', 'cGhvdG8=');

    final restored = AgriProvider(preferences: preferences)..loadInitialData();
    await restored.restoreSavedJournals();

    expect(
      restored.journalForParcel('p1').notes.map((note) => note.text),
      [
        'Les feuilles sont bien vertes.',
        'Une nouvelle feuille est apparue.',
      ],
    );
    expect(restored.journalForParcel('p1').photoLabels, ['tomate.jpg']);
    expect(restored.journalForParcel('p1').photoData, ['cGhvdG8=']);
    expect(restored.journalForParcel('p2').notes, isEmpty);
    expect(restored.journalForParcel('p2').photoData, isEmpty);
  });

  test('legacy single-string journal notes are restored as one entry', () {
    final journal = GardenJournalModel.fromJson({
      'parcelId': 'p1',
      'cropName': 'Tomates',
      'tasks': [],
      'recommendations': [],
      'notes': 'Ancienne observation',
      'photoLabels': [],
    });

    expect(journal.notes.single.text, 'Ancienne observation');
    expect(journal.toJson()['notes'], isA<List<Map<String, dynamic>>>());
  });

  test('planting a different crop starts a clean crop journal', () async {
    final provider = AgriProvider()..loadInitialData();
    await provider.saveJournalNote(
      'p1',
      noteId: 'note-old',
      text: 'Note de la culture précédente.',
    );
    await provider.addJournalPhoto('p1', 'ancienne.jpg', 'cGhvdG8=');

    await provider.startCultivation(
      recommendation: const SeasonalCropRecommendation(
        id: 'new_crop',
        name: 'Amarante',
        category: CropCategory.legumes,
        variety: 'Locale',
        seasonLabel: 'Toute saison',
        suitableMonths: [],
        summary: '',
        aiReason: '',
      ),
      parcelId: 'p1',
      cultivationAdvice: 'Conseils de plantation.',
    );

    expect(provider.journalForParcel('p1').notes, isEmpty);
    expect(provider.journalForParcel('p1').photoLabels, isEmpty);
    expect(provider.journalForParcel('p1').tasks, isEmpty);
    expect(provider.journalForParcel('p1').cropName, 'Amarante');
  });

  testWidgets('garden journal exposes gallery and camera photo sources',
      (tester) async {
    final provider = AgriProvider()..loadInitialData();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: GardenJournalScreen(parcelId: 'p1'),
        ),
      ),
    );
    await tester.pump();

    final notesField = find.byKey(const ValueKey('garden-journal-note-input'));
    await tester.scrollUntilVisible(
      notesField,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      notesField,
      'Observation propre aux tomates.',
    );
    expect(
      tester.widget<TextField>(notesField).controller!.text,
      'Observation propre aux tomates.',
    );
    await tester.pumpAndSettle();
    final saveButton = find.widgetWithText(FilledButton, 'Enregistrer');
    await tester.scrollUntilVisible(
      saveButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNotNull);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(
      provider.journalForParcel('p1').notes.map((note) => note.text),
      ['Observation propre aux tomates.'],
    );
    expect(tester.widget<TextField>(notesField).controller!.text, isEmpty);
    expect(find.text('Observation propre aux tomates.'), findsOneWidget);
    expect(provider.journalForParcel('p2').notes, isEmpty);

    final addPhoto = find.text('Ajouter');
    await tester.ensureVisible(addPhoto);
    await tester.pumpAndSettle();
    await tester.tap(addPhoto);
    await tester.pumpAndSettle();

    expect(find.text('Choisir dans la galerie'), findsOneWidget);
    expect(find.text('Prendre une photo'), findsOneWidget);
  });
}

class _FakeGeminiService extends GeminiService {
  final List<String> requestedCrops = [];
  Uint8List? receivedImageBytes;

  @override
  Future<String> getDailyCropTasks({
    required String cropName,
    required String cropVariety,
    required int daysSincePlanting,
    required String parcelName,
    required String location,
    required double surfaceSquareMeters,
    required String currentSeason,
    required String localDate,
    required String weatherContext,
  }) async {
    requestedCrops.add(cropName);
    return '- Inspecter les feuilles de $cropName | Aujourd’hui\n'
        '- Désherber autour de $cropName | Aujourd’hui\n'
        '- Vérifier le drainage de la parcelle | Aujourd’hui';
  }

  @override
  Future<String> askAssistant({
    required String userMessage,
    required List<ChatMessageModel> history,
    required String platformContext,
    Uint8List? imageBytes,
  }) async {
    receivedImageBytes = imageBytes;
    return 'Analyse agronomique terminée.';
  }
}
