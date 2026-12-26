import 'dart:typed_data';

import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/chat_message_model.dart';

/// Service Gemini — clé via `--dart-define-from-file=gemini.secrets.json`
class GeminiService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  /// Modèles testés par ordre de priorité (1.5-flash est retiré depuis 09/2025).
  static const _modelCandidates = [
    'gemini-2.5-flash',
    'gemini-2.0-flash',
    'gemini-2.5-flash-lite',
  ];

  late final String? _activeModel;
  late final GenerativeModel? _model;

  GeminiService() {
    if (_apiKey.isNotEmpty) {
      _activeModel = _modelCandidates.first;
      _model = _createModel(_activeModel!);
    } else {
      _activeModel = null;
      _model = null;
    }
  }

  GenerativeModel _createModel(
    String modelName, {
    String? platformContext,
  }) {
    return GenerativeModel(
      model: modelName,
      apiKey: _apiKey,
      systemInstruction: Content.system('''
Tu es l'assistant agronomique de My Vegetals Place à Kinshasa, en RDC.
Réponds en français, directement à la question et de façon concise et pratique.
Ne commence pas par une salutation générique, ne répète pas ton rôle ou ta
formation et ne reformule pas la question sans raison. Tiens compte des messages
précédents de cette discussion.
Ne confonds jamais humidité relative de l'air et humidité du sol. Sans mesure
d'un capteur réellement connecté, ne donne pas de valeur exacte d'humidité du
sol et présente la météo comme un indice, pas comme une mesure de parcelle.
N'invente aucune météo, pluie passée, heure, donnée IoT ou observation de plante.

Contexte actualisé de la plateforme :
${platformContext ?? 'Aucune donnée météo en temps réel disponible.'}
'''),
    );
  }

  bool get isConfigured => _model != null;

  Future<String> _generate(
    String userPrompt, {
    String? platformContext,
  }) async {
    if (_model == null) {
      return 'Clé API Gemini manquante. Lancez avec '
          '--dart-define-from-file=gemini.secrets.json';
    }

    Object? lastError;

    for (final modelName in _modelCandidates) {
      try {
        final model = _createModel(
          modelName,
          platformContext: platformContext,
        );
        final response = await model.generateContent([
          Content.text(userPrompt),
        ]);
        final text = response.text?.trim();
        if (text != null && text.isNotEmpty) return text;
        return "Impossible d'obtenir une réponse pour le moment.";
      } catch (e) {
        lastError = e;
        final msg = e.toString();
        // Essayer le modèle suivant si celui-ci n'existe plus
        if (msg.contains('not found') || msg.contains('NOT_FOUND')) {
          continue;
        }
        return 'Erreur de connexion à l\'IA : $e';
      }
    }

    return 'Erreur de connexion à l\'IA : $lastError\n'
        'Aucun modèle Gemini disponible. Vérifiez votre clé API sur '
        'https://aistudio.google.com';
  }

  Future<String> getParcelDiagnostic({
    required String cropName,
    required String platformContext,
  }) {
    return _generate('''
Un utilisateur demande un diagnostic pour sa culture de $cropName à Kinshasa.
Aucune mesure de sol ni donnée de capteur IoT réel n'est disponible.
Donne uniquement un conseil général fondé sur la météo fournie; précise ce
qu'il faudrait mesurer avant de conclure sur l'humidité ou le pH du sol.
Réponds en 2-3 phrases.
''', platformContext: platformContext);
  }

  Future<String> askAssistant({
    required String userMessage,
    required List<ChatMessageModel> history,
    required String platformContext,
    Uint8List? imageBytes,
  }) async {
    if (_model == null) {
      return 'Clé API Gemini manquante. Lancez avec '
          '--dart-define-from-file=gemini.secrets.json';
    }

    Object? lastError;
    final recentHistory =
        history.length <= 20 ? history : history.sublist(history.length - 20);
    for (final modelName in _modelCandidates) {
      try {
        final chat = _createModel(
          modelName,
          platformContext: platformContext,
        ).startChat(
          history: recentHistory
              .map(
                (message) => Content(
                  message.isUser ? 'user' : 'model',
                  [TextPart(message.text)],
                ),
              )
              .toList(),
        );
        final content = imageBytes == null
            ? Content.text(userMessage)
            : Content.multi([
                TextPart(userMessage),
                DataPart('image/jpeg', imageBytes),
              ]);
        final response = await chat.sendMessage(content);
        final text = response.text?.trim();
        if (text != null && text.isNotEmpty) return text;
        return "Je n'ai pas pu formuler une réponse. Peux-tu préciser ta question ?";
      } catch (e) {
        lastError = e;
        final message = e.toString();
        if (message.contains('not found') || message.contains('NOT_FOUND')) {
          continue;
        }
        return 'Erreur de connexion à l\'IA : $e';
      }
    }

    return 'Erreur de connexion à l\'IA : $lastError\n'
        'Aucun modèle Gemini disponible. Vérifiez votre clé API sur '
        'https://aistudio.google.com';
  }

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
  }) {
    return _generate('''
Prépare les tâches d'entretien du jour pour cette culture à Kinshasa.
Culture : $cropName ($cropVariety), plantée il y a $daysSincePlanting jour(s).
Parcelle : $parcelName, $location, ${surfaceSquareMeters.round()} m².
Saison locale : $currentSeason. Date locale : $localDate.
Météo disponible : $weatherContext.
Adapte les tâches à la plante, à son stade et à la météo. Donne 3 ou 4 actions
concrètes et réalisables aujourd'hui. Ne propose que des actions réalisables
dans l'application ou des gestes agronomiques manuels. Évite les traitements
chimiques et les corrections de sol sans preuve ou besoin établi.
Réponds uniquement avec une action par ligne, au format :
- Action précise | échéance courte
N'ajoute ni introduction, ni titre, ni valeur de capteur inventée.
''');
  }

  Future<String> diagnoseLeaf({
    required String userMessage,
    required String platformContext,
    String? imageLabel,
  }) {
    return _generate('''
L'application n'envoie pas les pixels de la photo${imageLabel == null ? '' : ' "$imageLabel"'}.
Ne prétends pas l'avoir analysée. Demande à l'utilisateur de décrire les
symptômes visibles et réponds à sa demande : $userMessage
''', platformContext: platformContext);
  }

  Future<String> getCultivationAdvice({
    required String cropName,
    required String parcelName,
    required String platformContext,
  }) {
    return _generate('''
Je veux planter $cropName dans $parcelName (Kinshasa).
Aucune mesure fiable du sol ni donnée IoT réelle n'est disponible.
Évalue franchement si la saison et la météo actuelles sont favorables. Même si
ce n'est pas la période idéale, n'empêche pas la plantation : explique les
risques, propose des mesures concrètes pour la tenter maintenant et indique
quand attendre serait préférable. Termine par les mesures de sol à vérifier.
''', platformContext: platformContext);
  }

  Future<String> synthesizeMarketDescription({
    required String cropName,
    required String parcelName,
    required String notes,
    required List<String> tasksDone,
    required String platformContext,
  }) {
    final tasks =
        tasksDone.isEmpty ? 'entretien régulier' : tasksDone.join(', ');
    return _generate('''
Rédige une description commerciale courte (3-4 phrases) pour vendre $cropName
cultivé à $parcelName, Kinshasa.
Entretien : $tasks. Notes : $notes.
N'ajoute aucune caractéristique de qualité ou mesure non fournie.
Ton professionnel mais chaleureux, style marketplace locale.
''', platformContext: platformContext);
  }

  Future<String> getJournalRecommendations({
    required String cropName,
    required String platformContext,
  }) {
    return _generate('''
Pour $cropName à Kinshasa, donne 3 recommandations d'entretien cette semaine,
une par ligne avec •. Ne suppose aucune valeur d'humidité du sol ou de pH.
''', platformContext: platformContext);
  }
}
