import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/assistant_conversation_model.dart';
import '../models/agronomy_guide_model.dart';
import '../models/chat_message_model.dart';
import '../models/crop_category.dart';
import '../models/crop_health_status.dart';
import '../models/crop_model.dart';
import '../models/device_model.dart';
import '../models/garden_journal_model.dart';
import '../models/market_offer_model.dart';
import '../models/parcel_model.dart';
import '../models/seasonal_crop_recommendation.dart';
import '../models/user_model.dart';
import '../models/user_settings_model.dart';
import '../services/account_storage.dart';
import '../services/gemini_service.dart';
import '../services/kinshasa_weather_service.dart';
import '../services/mock_agri_service.dart';
import '../services/seasonal_ai_service.dart';

class AgriProvider extends ChangeNotifier {
  AgriProvider({
    SharedPreferences? preferences,
    AccountStorage? accountStorage,
    GeminiService? gemini,
  })  : _preferences = preferences,
        _accountStorage = accountStorage,
        _gemini = gemini ?? GeminiService();

  final MockAgriService _service = MockAgriService();
  final SeasonalAiService _seasonalAi = SeasonalAiService();
  final GeminiService _gemini;
  final KinshasaWeatherService _weatherService = KinshasaWeatherService();
  final SharedPreferences? _preferences;
  final AccountStorage? _accountStorage;

  UserModel? user;
  bool requiresInitialSetup = false;
  UserSettingsModel settings = const UserSettingsModel();
  List<ParcelModel> parcels = [];
  List<DeviceModel> devices = [];
  List<MarketOfferModel> offers = [];
  List<AgronomyGuideModel> guides = [];
  Map<String, GardenJournalModel> journals = {};
  final Map<String, List<ChatMessageModel>> _marketplaceMessages = {};
  final Map<String, AssistantConversationModel> _assistantConversations = {};
  String? _activeAssistantConversationId;
  KinshasaWeather? _weather;
  Timer? _weatherRefreshTimer;
  Timer? _clockRefreshTimer;

  bool isAssistantLoading = false;
  bool isWeatherLoading = false;
  String? weatherError;
  final Map<String, String> parcelDiagnostics = {};
  final Map<String, bool> parcelDiagnosticLoading = {};
  final Map<String, bool> journalTaskLoading = {};
  final Map<String, String> journalTaskErrors = {};
  String? journalPersistenceError;
  String? settingsPersistenceError;
  Future<void> _journalPersistenceQueue = Future<void>.value();
  Future<void> _accountPersistenceQueue = Future<void>.value();

  int notificationCount = 3;
  String weatherLocation = 'Kinshasa, RDC';
  Timer? _journalRefreshTimer;
  final Set<String> _refreshingJournalTaskIds = {};

  void loadInitialData() {
    user = _service.fetchUser();
    parcels = _service.fetchParcels();
    devices = _service.fetchDevices();
    offers = _service.fetchOffers();
    guides = _service.fetchGuides(currentMonth);
    journals = _service.fetchGardenJournals(parcels);
    notifyListeners();
  }

  Future<void> restoreSavedJournals() async {
    final encoded = _preferences?.getString('garden_journals');
    if (encoded == null) return;
    final decoded = jsonDecode(encoded) as Map<String, dynamic>;
    final restored = decoded.map(
      (id, value) => MapEntry(
        id,
        GardenJournalModel.fromJson(value as Map<String, dynamic>),
      ),
    );
    journals = {
      ...journals,
      for (final entry in restored.entries)
        if (parcels.any(
          (parcel) =>
              parcel.id == entry.key &&
              parcel.crop.name == entry.value.cropName,
        ))
          entry.key: entry.value,
    };
    notifyListeners();
  }

  Future<void> restoreAccountSettings() async {
    final account = await _accountStorage?.load();
    if (account != null) {
      user = account.user;
      settings = account.settings;
      requiresInitialSetup = false;
      notifyListeners();
      return;
    }

    final savedUser = _preferences?.getString('user_profile');
    final savedSettings = _preferences?.getString('user_settings');
    if (savedUser != null) {
      user = UserModel.fromJson(jsonDecode(savedUser) as Map<String, dynamic>);
      requiresInitialSetup = false;
    } else {
      user = null;
      requiresInitialSetup = true;
    }
    if (savedSettings != null) {
      settings = UserSettingsModel.fromJson(
        jsonDecode(savedSettings) as Map<String, dynamic>,
      );
    }
    if (_accountStorage != null && user != null) {
      await _accountStorage.save(user!, settings);
      await _preferences?.remove('user_profile');
      await _preferences?.remove('user_settings');
    }
    notifyListeners();
  }

  Future<void> persistAccountSettings() {
    final accountStorage = _accountStorage;
    final preferences = _preferences;
    if (accountStorage == null && preferences == null) {
      return Future<void>.value();
    }
    _accountPersistenceQueue = _accountPersistenceQueue.then((_) async {
      try {
        if (accountStorage != null) {
          final currentUser = user;
          if (currentUser == null) {
            throw StateError(
                'Le profil doit être renseigné avant sa sauvegarde.');
          }
          await accountStorage.save(currentUser, settings);
        } else if (preferences != null) {
          final savedUser = user == null
              ? true
              : await preferences.setString(
                  'user_profile',
                  jsonEncode(user!.toJson()),
                );
          final savedSettings = await preferences.setString(
            'user_settings',
            jsonEncode(settings.toJson()),
          );
          if (!savedUser || !savedSettings) {
            throw StateError('Échec de la sauvegarde des paramètres.');
          }
        }
        settingsPersistenceError = null;
      } catch (error) {
        settingsPersistenceError =
            'Sauvegarde des paramètres impossible : $error';
      }
      notifyListeners();
    });
    return _accountPersistenceQueue;
  }

  Future<void> completeInitialSetup({
    required UserModel user,
    required bool notificationsEnabled,
  }) async {
    this.user = user;
    settings = settings.copyWith(
      notifyAlerts: notificationsEnabled,
      notifyTasks: notificationsEnabled,
      notifyWeather: notificationsEnabled,
    );
    settingsPersistenceError = null;
    notifyListeners();
    await persistAccountSettings();
    if (settingsPersistenceError == null) {
      requiresInitialSetup = false;
      notifyListeners();
    }
  }

  Future<void> _persistJournals() {
    final preferences = _preferences;
    if (preferences == null) return Future<void>.value();
    _journalPersistenceQueue = _journalPersistenceQueue.then((_) async {
      try {
        final saved = await preferences.setString(
          'garden_journals',
          jsonEncode(
            journals.map((id, journal) => MapEntry(id, journal.toJson())),
          ),
        );
        if (!saved) throw StateError('Échec de la sauvegarde du journal.');
        journalPersistenceError = null;
      } catch (error) {
        journalPersistenceError = 'Sauvegarde du journal impossible : $error';
      }
      notifyListeners();
    });
    return _journalPersistenceQueue;
  }

  List<AssistantConversationModel> get assistantConversations {
    final conversations = _assistantConversations.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(conversations);
  }

  AssistantConversationModel? get activeAssistantConversation =>
      _activeAssistantConversationId == null
          ? null
          : _assistantConversations[_activeAssistantConversationId];

  List<ChatMessageModel> get messages =>
      activeAssistantConversation?.messages ?? const [];

  double? get weatherCelsius => _weather?.temperatureCelsius;

  int? get weatherHumidityPercent => _weather?.relativeHumidityPercent;

  double? get rainYesterdayMillimeters => _weather?.yesterdayPrecipitationMm;

  String? get weatherObservationTimeLabel {
    final time = _weather?.localTime;
    return time == null ? null : DateFormat('HH:mm').format(time);
  }

  String get kinshasaTimeLabel =>
      DateFormat('dd/MM/yyyy HH:mm').format(_kinshasaNow);

  DateTime get _kinshasaNow =>
      DateTime.now().toUtc().add(const Duration(hours: 1));

  int get currentMonth => _kinshasaNow.month;

  String get currentSeasonLabel {
    final m = currentMonth;
    return m >= 6 && m <= 9 ? 'Saison sèche' : 'Saison des pluies';
  }

  void startWeatherUpdates() {
    unawaited(
      refreshWeather().then((_) => refreshAllStaleJournalTasks()),
    );
    _weatherRefreshTimer?.cancel();
    _weatherRefreshTimer = Timer.periodic(
      const Duration(minutes: 30),
      (_) => unawaited(refreshWeather()),
    );
    _clockRefreshTimer?.cancel();
    _clockRefreshTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => notifyListeners(),
    );
    _journalRefreshTimer?.cancel();
    _journalRefreshTimer = Timer.periodic(
      const Duration(hours: 1),
      (_) => refreshAllStaleJournalTasks(),
    );
  }

  void refreshAllStaleJournalTasks() {
    for (final parcel in parcels) {
      unawaited(ensureDailyJournalTasks(parcel.id));
    }
  }

  bool _tasksAreCurrent(GardenJournalModel journal) {
    final generatedOn = journal.tasksGeneratedOn;
    return journal.cropName == parcelById(journal.parcelId).crop.name &&
        journal.tasks.isNotEmpty &&
        generatedOn != null &&
        generatedOn.year == currentMonthDate.year &&
        generatedOn.month == currentMonthDate.month &&
        generatedOn.day == currentMonthDate.day;
  }

  DateTime get currentMonthDate =>
      DateTime.utc(_kinshasaNow.year, _kinshasaNow.month, _kinshasaNow.day);

  Future<void> ensureDailyJournalTasks(
    String parcelId, {
    bool force = false,
  }) async {
    if (_refreshingJournalTaskIds.contains(parcelId)) return;
    final parcel = parcelById(parcelId);
    final journal = journalForParcel(parcelId);
    if (!force && _tasksAreCurrent(journal)) return;

    _refreshingJournalTaskIds.add(parcelId);
    journalTaskLoading[parcelId] = true;
    journalTaskErrors.remove(parcelId);
    notifyListeners();
    try {
      final raw = await _gemini.getDailyCropTasks(
        cropName: parcel.crop.name,
        cropVariety: parcel.crop.variety,
        daysSincePlanting: parcel.crop.daysSincePlanting,
        parcelName: parcel.name,
        location: parcel.location,
        surfaceSquareMeters: parcel.surfaceSquareMeters,
        currentSeason: currentSeasonLabel,
        localDate: DateFormat('yyyy-MM-dd').format(_kinshasaNow),
        weatherContext: _dailyWeatherContext,
      );
      if (raw.startsWith('Erreur de connexion') ||
          raw.startsWith('Clé API Gemini manquante') ||
          raw.startsWith("Impossible d'obtenir")) {
        throw StateError(raw);
      }
      final tasks = _parseDailyTasks(raw, parcelId);
      if (tasks.isEmpty) {
        throw const FormatException('L’IA n’a pas renvoyé de tâches valides.');
      }
      final latestJournal = journalForParcel(parcelId);
      journals = {
        ...journals,
        parcelId: latestJournal.copyWith(
          cropName: parcel.crop.name,
          tasks: tasks,
          tasksGeneratedOn: currentMonthDate,
        ),
      };
      await _persistJournals();
    } catch (error) {
      journalTaskErrors[parcelId] = error.toString();
    } finally {
      _refreshingJournalTaskIds.remove(parcelId);
      journalTaskLoading[parcelId] = false;
      notifyListeners();
    }
  }

  List<CropTaskModel> _parseDailyTasks(String response, String parcelId) {
    final lines = response.split('\n').map((line) => line.trim()).where(
          (line) => line.isNotEmpty,
        );
    final tasks = <CropTaskModel>[];
    for (final line in lines) {
      if (!RegExp(r'^(?:[-•*]|\d+[.)])\s*').hasMatch(line)) continue;
      final cleanLine = line.replaceFirst(
        RegExp(r'^(?:[-•*]|\d+[.)])\s*'),
        '',
      );
      final fields = cleanLine.split('|');
      final title = fields.first.trim();
      if (title.length < 5) continue;
      final dueLabel = fields.length > 1 && fields[1].trim().isNotEmpty
          ? fields[1].trim()
          : 'Aujourd’hui';
      tasks.add(
        CropTaskModel(
          id: '${parcelId}_${currentMonthDate.toIso8601String()}_${tasks.length}',
          title: title,
          isCompleted: false,
          dueLabel: dueLabel,
          isAiGenerated: true,
        ),
      );
      if (tasks.length == 5) break;
    }
    return tasks;
  }

  String get _dailyWeatherContext {
    final weather = _weather;
    if (weather == null) return 'Aucune donnée météo récente disponible.';
    final yesterdayRain = weather.yesterdayPrecipitationMm;
    return 'Kinshasa : ${weather.temperatureCelsius.toStringAsFixed(1)} °C, '
        'humidité de l’air ${weather.relativeHumidityPercent} %, '
        'pluie actuelle ${weather.currentPrecipitationMm.toStringAsFixed(1)} mm, '
        'pluie hier ${yesterdayRain?.toStringAsFixed(1) ?? 'inconnue'} mm. '
        'Ces données météo ne mesurent pas le sol de la parcelle.';
  }

  Future<void> refreshWeather() async {
    if (isWeatherLoading) return;
    isWeatherLoading = true;
    weatherError = null;
    notifyListeners();
    try {
      _weather = await _weatherService.fetch();
    } catch (error) {
      weatherError = 'Météo de Kinshasa indisponible : $error';
    } finally {
      isWeatherLoading = false;
      notifyListeners();
    }
  }

  String get assistantPlatformContext {
    final now = _kinshasaNow;
    final context = StringBuffer()
      ..writeln(
        'Lieu et heure locale : Kinshasa, RDC, ${DateFormat('yyyy-MM-dd HH:mm').format(now)} (UTC+1).',
      )
      ..writeln('Saison locale : $currentSeasonLabel.')
      ..writeln(
        'Source météo : Open-Meteo, coordonnées de Kinshasa; dernière donnée disponible.',
      );

    final weather = _weather;
    if (weather == null) {
      context.writeln(
        'Aucune météo en temps réel reçue. Température, humidité de l’air et pluie d’hier inconnues.',
      );
    } else {
      context
        ..writeln(
          'Température de l’air : ${weather.temperatureCelsius.toStringAsFixed(1)} °C.',
        )
        ..writeln(
          'Humidité relative de l’air : ${weather.relativeHumidityPercent} % (ce n’est pas l’humidité du sol).',
        )
        ..writeln(
          'Précipitations actuelles : ${weather.currentPrecipitationMm.toStringAsFixed(1)} mm.',
        );
      final yesterdayRain = weather.yesterdayPrecipitationMm;
      if (yesterdayRain == null) {
        context.writeln('Pluie d’hier : donnée indisponible.');
      } else {
        context.writeln(
          'Pluie d’hier : ${yesterdayRain.toStringAsFixed(1)} mm.',
        );
      }
      if (weatherError != null) {
        context.writeln(
          'La dernière actualisation météo a échoué; ces valeurs peuvent être anciennes.',
        );
      }
    }

    context.writeln(
      'Aucune source de mesures IoT en temps réel n’est connectée à cette application.',
    );
    return context.toString();
  }

  void startNewAssistantConversation() {
    final now = DateTime.now();
    final id = 'assistant_${now.microsecondsSinceEpoch}';
    _assistantConversations[id] = AssistantConversationModel(
      id: id,
      title: 'Nouvelle discussion',
      createdAt: now,
      updatedAt: now,
      messages: const [],
    );
    _activeAssistantConversationId = id;
    notifyListeners();
  }

  void selectAssistantConversation(String id) {
    if (!_assistantConversations.containsKey(id)) {
      throw ArgumentError.value(id, 'id', 'Discussion introuvable.');
    }
    _activeAssistantConversationId = id;
    notifyListeners();
  }

  int get totalParcels => parcels.length;

  int get optimalCount => parcels
      .where((p) => p.crop.healthStatus == CropHealthStatus.optimal)
      .length;

  int get warningCount => parcels
      .where((p) => p.crop.healthStatus == CropHealthStatus.warning)
      .length;

  int get dangerCount => parcels
      .where((p) => p.crop.healthStatus == CropHealthStatus.danger)
      .length;

  ParcelModel? get primaryParcel => parcels.isNotEmpty ? parcels.first : null;

  ParcelModel? get alertParcel {
    try {
      return parcels.firstWhere((p) => p.humidityPercent < 45);
    } catch (_) {
      return null;
    }
  }

  ParcelModel parcelById(String id) => parcels.firstWhere((p) => p.id == id);

  GardenJournalModel journalForParcel(String parcelId) {
    return journals[parcelId] ??
        GardenJournalModel(
          parcelId: parcelId,
          cropName: parcelById(parcelId).crop.name,
          tasks: const [],
          recommendations: const [],
          notes: const [],
          photoLabels: const [],
        );
  }

  DeviceModel? deviceForParcel(String parcelId) {
    try {
      return devices.firstWhere((d) => d.parcelId == parcelId);
    } catch (_) {
      return null;
    }
  }

  List<DeviceModel> get availableDevices => devices;

  Map<CropCategory, List<SeasonalCropRecommendation>> seasonalRecommendations({
    String query = '',
  }) =>
      _seasonalAi.groupedByCategory(currentMonth, query: query);

  List<ParcelModel> searchMyCultures(String query) {
    if (query.trim().isEmpty) return parcels;
    final q = query.toLowerCase();
    return parcels
        .where((p) =>
            p.crop.name.toLowerCase().contains(q) ||
            p.name.toLowerCase().contains(q) ||
            p.location.toLowerCase().contains(q))
        .toList();
  }

  List<MarketOfferModel> searchOffers(String query) {
    if (query.trim().isEmpty) return offers;
    final q = query.toLowerCase();
    return offers
        .where((o) =>
            o.cropName.toLowerCase().contains(q) ||
            o.location.toLowerCase().contains(q) ||
            o.sellerName.toLowerCase().contains(q))
        .toList();
  }

  List<MarketOfferModel> get marketplaceConversations {
    final conversations = offers
        .where((offer) => _marketplaceMessages[offer.id]?.isNotEmpty ?? false)
        .toList();
    conversations.sort(
      (a, b) => _marketplaceMessages[b.id]!
          .last
          .createdAt
          .compareTo(_marketplaceMessages[a.id]!.last.createdAt),
    );
    return conversations;
  }

  List<ChatMessageModel> marketplaceMessagesFor(String offerId) =>
      List.unmodifiable(_marketplaceMessages[offerId] ?? const []);

  void addMarketplaceMessage(String offerId, String text) {
    final normalizedText = text.trim();
    if (normalizedText.isEmpty) return;

    final message = ChatMessageModel(
      id: 'market_${offerId}_${DateTime.now().microsecondsSinceEpoch}',
      text: normalizedText,
      createdAt: DateTime.now(),
      isUser: true,
    );
    _marketplaceMessages[offerId] = [
      ...?_marketplaceMessages[offerId],
      message,
    ];
    notifyListeners();
  }

  void updateMarketOffer({
    required String offerId,
    required String quantity,
    required int priceCdf,
    required String description,
  }) {
    final normalizedQuantity = quantity.trim();
    if (normalizedQuantity.isEmpty) {
      throw ArgumentError.value(quantity, 'quantity', 'Quantité obligatoire.');
    }
    if (priceCdf <= 0) {
      throw ArgumentError.value(priceCdf, 'priceCdf', 'Prix invalide.');
    }

    final offerIndex = offers.indexWhere((offer) => offer.id == offerId);
    if (offerIndex == -1) {
      throw StateError('Offre introuvable : $offerId.');
    }
    offers = [
      ...offers.take(offerIndex),
      offers[offerIndex].copyWith(
        quantity: normalizedQuantity,
        priceCdf: priceCdf,
        description: description.trim(),
      ),
      ...offers.skip(offerIndex + 1),
    ];
    notifyListeners();
  }

  /// Diagnostic IoT Gemini pour une parcelle (mis en cache).
  Future<void> loadParcelDiagnostic(String parcelId) async {
    if (parcelDiagnosticLoading[parcelId] == true) return;

    parcelDiagnosticLoading[parcelId] = true;
    notifyListeners();

    final p = parcelById(parcelId);
    final diagnostic = await _gemini.getParcelDiagnostic(
      cropName: p.crop.name,
      platformContext: assistantPlatformContext,
    );

    parcelDiagnostics[parcelId] = diagnostic;
    parcelDiagnosticLoading[parcelId] = false;
    notifyListeners();
  }

  String? diagnosticForParcel(String parcelId) => parcelDiagnostics[parcelId];

  bool isDiagnosticLoading(String parcelId) =>
      parcelDiagnosticLoading[parcelId] == true;

  /// Conseils Gemini pour planter une culture sur une parcelle.
  Future<String> fetchCultivationAdvice(
      String parcelId, String cropName) async {
    final p = parcelById(parcelId);
    return _gemini.getCultivationAdvice(
      cropName: cropName,
      parcelName: p.name,
      platformContext: assistantPlatformContext,
    );
  }

  /// Description marketplace générée par Gemini.
  Future<String> fetchMarketDescription(String parcelId) async {
    final parcel = parcelById(parcelId);
    final journal = journalForParcel(parcelId);
    final tasksDone =
        journal.tasks.where((t) => t.isCompleted).map((t) => t.title).toList();

    return _gemini.synthesizeMarketDescription(
      cropName: parcel.crop.name,
      parcelName: parcel.name,
      notes: journal.notes.map((note) => note.text).join('\n'),
      tasksDone: tasksDone,
      platformContext: assistantPlatformContext,
    );
  }

  /// Recommandations journal via Gemini.
  Future<void> refreshJournalRecommendations(String parcelId) async {
    final p = parcelById(parcelId);
    final raw = await _gemini.getJournalRecommendations(
      cropName: p.crop.name,
      platformContext: assistantPlatformContext,
    );
    final recs = raw.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final j = journalForParcel(parcelId);
    journals = {...journals, parcelId: j.copyWith(recommendations: recs)};
    notifyListeners();
  }

  Future<void> startCultivation({
    required SeasonalCropRecommendation recommendation,
    required String parcelId,
    required String cultivationAdvice,
    String? deviceId,
  }) async {
    final newCrop = CropModel(
      id: recommendation.id,
      name: recommendation.name,
      variety: recommendation.variety,
      healthStatus: CropHealthStatus.optimal,
      daysSincePlanting: 0,
      imageUrl: '',
    );

    parcels = parcels
        .map((p) => p.id == parcelId ? p.copyWith(crop: newCrop) : p)
        .toList();

    if (deviceId != null) {
      devices = devices.map((d) {
        if (d.id == deviceId) return d.copyWith(parcelId: parcelId);
        if (d.parcelId == parcelId && d.id != deviceId) {
          return d.copyWith(parcelId: '');
        }
        return d;
      }).toList();
    }

    journals = {
      ...journals,
      parcelId: GardenJournalModel(
        parcelId: parcelId,
        cropName: recommendation.name,
        tasks: const [],
        recommendations: cultivationAdvice
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .toList(),
        notes: const [],
        photoLabels: const [],
      ),
    };

    parcelDiagnostics.remove(parcelId);
    notifyListeners();
    unawaited(_persistJournals());
  }

  Future<void> saveJournalNote(
    String parcelId, {
    required String noteId,
    required String text,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      throw ArgumentError.value(
          text, 'text', 'Une note ne peut pas être vide.');
    }

    final j = journalForParcel(parcelId);
    final note = GardenNoteModel(
      id: noteId,
      text: trimmedText,
      createdAt: DateTime.now(),
    );
    final existingIndex = j.notes.indexWhere((entry) => entry.id == noteId);
    final notes = [...j.notes];
    if (existingIndex == -1) {
      notes.add(note);
    } else {
      notes[existingIndex] = note;
    }
    journals = {...journals, parcelId: j.copyWith(notes: notes)};
    notifyListeners();
    await _persistJournals();
  }

  void toggleJournalTask(String parcelId, String taskId) {
    final j = journalForParcel(parcelId);
    journals = {
      ...journals,
      parcelId: j.copyWith(
        tasks: j.tasks
            .map((t) =>
                t.id == taskId ? t.copyWith(isCompleted: !t.isCompleted) : t)
            .toList(),
      ),
    };
    notifyListeners();
    unawaited(_persistJournals());
  }

  Future<void> addJournalPhoto(
    String parcelId,
    String label,
    String photoData,
  ) async {
    final j = journalForParcel(parcelId);
    journals = {
      ...journals,
      parcelId: j.copyWith(
        photoLabels: [...j.photoLabels, label],
        photoData: [...j.photoData, photoData],
      ),
    };
    notifyListeners();
    await _persistJournals();
  }

  Future<void> publishToMarket({
    required String parcelId,
    required String quantity,
    required int priceCdf,
  }) async {
    final parcel = parcelById(parcelId);
    final journal = journalForParcel(parcelId);
    final description = await fetchMarketDescription(parcelId);
    final commune = user?.commune.trim() ?? '';

    final offer = MarketOfferModel(
      id: 'o${offers.length + 1}',
      cropName: parcel.crop.name,
      priceCdf: priceCdf,
      quantity: quantity,
      sellerName: user?.fullName ?? 'Gloria Mbala',
      location: commune.isEmpty ? 'Kinshasa' : commune,
      harvestDate: DateTime.now(),
      description: description,
      photoLabels: journal.photoLabels,
      parcelId: parcelId,
    );

    offers = [offer, ...offers];
    notifyListeners();
  }

  Future<void> addMessage(
    String text, {
    String? imageLabel,
    Uint8List? imageBytes,
  }) async {
    if (text.trim().isEmpty && imageLabel == null && imageBytes == null) return;

    if (activeAssistantConversation == null) {
      startNewAssistantConversation();
    }
    final conversation = activeAssistantConversation!;
    final userMessage = ChatMessageModel(
      id: 'user_${DateTime.now().microsecondsSinceEpoch}',
      text: text.trim().isEmpty ? 'Photo envoyée pour diagnostic' : text.trim(),
      createdAt: DateTime.now(),
      isUser: true,
      imageLabel: imageLabel,
      imageBytes: imageBytes,
    );

    final previousMessages = conversation.messages;
    final updatedMessages = [...previousMessages, userMessage];
    final title = conversation.messages.isEmpty
        ? _conversationTitle(userMessage.text)
        : conversation.title;
    _assistantConversations[conversation.id] = conversation.copyWith(
      title: title,
      updatedAt: userMessage.createdAt,
      messages: updatedMessages,
    );
    isAssistantLoading = true;
    notifyListeners();

    final prompt = imageBytes == null
        ? userMessage.text
        : '${userMessage.text}\nAnalyse la photo jointe et décris uniquement '
            'ce qui est visible. Si l’image ne permet pas un diagnostic certain, '
            'indique les limites et demande les informations manquantes.';
    late final String responseText;
    try {
      responseText = await _gemini.askAssistant(
        userMessage: prompt,
        history: previousMessages,
        platformContext: assistantPlatformContext,
        imageBytes: imageBytes,
      );
    } finally {
      isAssistantLoading = false;
    }

    final aiResponse = ChatMessageModel(
      id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
      text: responseText,
      createdAt: DateTime.now(),
      isUser: false,
    );

    final latestConversation = _assistantConversations[conversation.id]!;
    _assistantConversations[conversation.id] = latestConversation.copyWith(
      updatedAt: aiResponse.createdAt,
      messages: [...latestConversation.messages, aiResponse],
    );
    notifyListeners();
  }

  String _conversationTitle(String text) {
    const maxLength = 42;
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength).trimRight()}…';
  }

  @override
  void dispose() {
    _weatherRefreshTimer?.cancel();
    _clockRefreshTimer?.cancel();
    _journalRefreshTimer?.cancel();
    _weatherService.close();
    super.dispose();
  }

  void pairDevice() {
    final newDevice = DeviceModel(
      id: 'd${devices.length + 1}',
      serialNumber: 'MVP-KIN-${3000 + devices.length}',
      alias: 'Nouveau boîtier',
      parcelId: '',
      batteryPercent: 100,
      isOnline: true,
    );
    devices = [...devices, newDevice];
    notifyListeners();
  }

  void renameDevice(String deviceId, String alias) {
    devices = devices
        .map((d) => d.id == deviceId ? d.copyWith(alias: alias) : d)
        .toList();
    notifyListeners();
  }

  void assignDeviceToParcel(String deviceId, String parcelId) {
    devices = devices.map((d) {
      if (d.id == deviceId) return d.copyWith(parcelId: parcelId);
      if (d.parcelId == parcelId && d.id != deviceId) {
        return d.copyWith(parcelId: '');
      }
      return d;
    }).toList();
    notifyListeners();
  }

  void updateUser(UserModel updated) {
    user = updated;
    notifyListeners();
    unawaited(persistAccountSettings());
  }

  void updateSettings(UserSettingsModel updated) {
    settings = updated;
    notifyListeners();
    unawaited(persistAccountSettings());
  }
}
