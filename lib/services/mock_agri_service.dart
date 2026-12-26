import '../models/garden_journal_model.dart';
import '../models/agronomy_guide_model.dart';
import '../models/crop_health_status.dart';
import '../models/crop_model.dart';
import '../models/device_model.dart';
import '../models/market_offer_model.dart';
import '../models/measurement_model.dart';
import '../models/parcel_model.dart';
import '../models/user_model.dart';

/// Service mock prêt pour remplacement Firebase / REST API.
class MockAgriService {
  UserModel fetchUser() {
    return const UserModel(
      id: 'u1',
      fullName: 'Gloria Mbala',
      phone: '+243 840 000 000',
      commune: '',
      preferredLanguage: 'Français',
    );
  }

  List<MeasurementModel> _generateMeasurements(
    double humidity,
    double temperature,
    double ph,
  ) {
    final now = DateTime.now();
    return List.generate(7, (index) {
      return MeasurementModel(
        timestamp: now.subtract(Duration(hours: 6 * (6 - index))),
        humidityPercent: humidity + index * 1.8 - 4,
        temperatureCelsius: temperature + index * 0.4,
        soilPH: ph + index * 0.04,
      );
    });
  }

  List<ParcelModel> fetchParcels() {
    return [
      ParcelModel(
        id: 'p1',
        name: 'Parcelle 01',
        location: 'Kimwenza',
        surfaceSquareMeters: 480,
        crop: const CropModel(
          id: 'tomato',
          name: 'Tomates',
          variety: 'Roma VF',
          healthStatus: CropHealthStatus.optimal,
          daysSincePlanting: 42,
          imageUrl: '',
        ),
        humidityPercent: 62,
        temperatureCelsius: 27.4,
        soilPH: 6.4,
        measurements: _generateMeasurements(57, 26.4, 6.1),
      ),
      ParcelModel(
        id: 'p2',
        name: 'Parcelle 02',
        location: 'Nsele',
        surfaceSquareMeters: 730,
        crop: const CropModel(
          id: 'pepper',
          name: 'Piment',
          variety: 'Oiseau',
          healthStatus: CropHealthStatus.warning,
          daysSincePlanting: 31,
          imageUrl: '',
        ),
        humidityPercent: 38,
        temperatureCelsius: 30.1,
        soilPH: 6.0,
        measurements: _generateMeasurements(34, 28.9, 5.9),
      ),
      ParcelModel(
        id: 'p3',
        name: 'Parcelle 03',
        location: 'Mont-Ngafula',
        surfaceSquareMeters: 1200,
        crop: const CropModel(
          id: 'corn',
          name: 'Maïs',
          variety: 'Samaru',
          healthStatus: CropHealthStatus.danger,
          daysSincePlanting: 55,
          imageUrl: '',
        ),
        humidityPercent: 29,
        temperatureCelsius: 32.2,
        soilPH: 5.7,
        measurements: _generateMeasurements(30, 30.6, 5.6),
      ),
    ];
  }

  List<DeviceModel> fetchDevices() {
    return const [
      DeviceModel(
        id: 'd1',
        serialNumber: 'MVP-KIN-1042',
        alias: 'Boîtier tomates',
        parcelId: 'p1',
        batteryPercent: 86,
        isOnline: true,
      ),
      DeviceModel(
        id: 'd2',
        serialNumber: 'MVP-KIN-2019',
        alias: 'Boîtier piment',
        parcelId: 'p2',
        batteryPercent: 64,
        isOnline: true,
      ),
      DeviceModel(
        id: 'd3',
        serialNumber: 'MVP-KIN-3001',
        alias: 'Boîtier disponible',
        parcelId: '',
        batteryPercent: 92,
        isOnline: true,
      ),
    ];
  }

  Map<String, GardenJournalModel> fetchGardenJournals(
      List<ParcelModel> parcels) {
    return {
      for (final p in parcels)
        p.id: GardenJournalModel(
          parcelId: p.id,
          cropName: p.crop.name,
          tasks: const [],
          recommendations: [
            if (p.humidityPercent < 45)
              'Humidité basse (${p.humidityPercent.round()} %) : augmenter l’arrosage.'
            else
              'Humidité correcte (${p.humidityPercent.round()} %).',
            if (p.soilPH < 6.0)
              'pH légèrement acide (${p.soilPH}) : corriger avec calcaire.'
            else
              'pH adapté (${p.soilPH}) pour ${p.crop.name}.',
            'Température actuelle : ${p.temperatureCelsius.toStringAsFixed(1)}°C.',
          ],
          notes: const [],
          photoLabels: const [],
        ),
    };
  }

  List<MarketOfferModel> fetchOffers() {
    return [
      MarketOfferModel(
        id: 'o1',
        cropName: 'Tomates fraîches',
        priceCdf: 18500,
        quantity: '35 kg',
        sellerName: 'Maman Clarisse',
        location: 'Matete',
        harvestDate: DateTime.now(),
      ),
      MarketOfferModel(
        id: 'o2',
        cropName: 'Piment rouge',
        priceCdf: 28000,
        quantity: '12 kg',
        sellerName: 'Ferme Bopeto',
        location: 'Nsele',
        harvestDate: DateTime.now(),
      ),
      MarketOfferModel(
        id: 'o3',
        cropName: 'Maïs sec',
        priceCdf: 42000,
        quantity: '80 kg',
        sellerName: 'Patrick M.',
        location: 'Kimbanseke',
        harvestDate: DateTime.now(),
      ),
    ];
  }

  List<AgronomyGuideModel> fetchGuides(int month) {
    final isRainySeason = month < 6 || month > 9;
    final seasonalGuides = isRainySeason
        ? const [
            AgronomyGuideModel(
              id: 'rainy_planting',
              title: 'Réussir les semis pendant les pluies',
              category: 'Semis',
              readTimeMinutes: 5,
              seasonLabel: 'Saison des pluies à Kinshasa',
              summary:
                  'Choisir le bon moment et protéger les jeunes plants de l’excès d’eau.',
              details: [
                'Semez quand le sol est humide mais pas détrempé. Si une forte pluie est annoncée, attendez ou protégez la pépinière.',
                'Faites les semis fins en pépinière, puis repiquez des plants robustes lorsque leurs racines sont bien formées.',
                'Pour les cultures en lignes, laissez assez d’espace pour circuler et désherber après les pluies.',
              ],
            ),
            AgronomyGuideModel(
              id: 'rainy_drainage',
              title: 'Éviter l’eau stagnante au jardin',
              category: 'Sol et drainage',
              readTimeMinutes: 4,
              seasonLabel: 'Saison des pluies à Kinshasa',
              summary:
                  'Un drainage simple protège les racines contre l’asphyxie et la pourriture.',
              details: [
                'Repérez les zones où l’eau reste après une pluie avant de choisir l’emplacement des cultures sensibles.',
                'Ouvrez de petits sillons d’évacuation et plantez sur des planches ou buttes lorsque le terrain est lourd.',
                'Ne creusez pas de rigoles qui déplacent l’eau vers les parcelles voisines ou les habitations.',
              ],
            ),
            AgronomyGuideModel(
              id: 'rainy_disease',
              title: 'Limiter les maladies liées à l’humidité',
              category: 'Protection des cultures',
              readTimeMinutes: 5,
              seasonLabel: 'Saison des pluies à Kinshasa',
              summary:
                  'L’air doit circuler entre les plants et le feuillage doit sécher rapidement.',
              details: [
                'Respectez l’espacement recommandé et tuteurez les plants qui touchent le sol.',
                'Arrosez au pied seulement si nécessaire et évitez de manipuler les feuilles lorsqu’elles sont mouillées.',
                'Retirez les parties malades et ne les laissez pas au milieu de la parcelle.',
              ],
            ),
          ]
        : const [
            AgronomyGuideModel(
              id: 'dry_irrigation',
              title: 'Arroser efficacement en saison sèche',
              category: 'Irrigation',
              readTimeMinutes: 5,
              seasonLabel: 'Saison sèche à Kinshasa',
              summary:
                  'Garder l’humidité utile aux racines sans gaspiller l’eau.',
              details: [
                'Arrosez tôt le matin ou en fin d’après-midi, directement au pied des plants.',
                'Touchez la terre sous la surface avant d’arroser : un sol encore frais n’a pas besoin d’un nouvel apport.',
                'Arrosez moins souvent mais suffisamment pour humidifier la zone des racines, selon la culture et le type de sol.',
              ],
            ),
            AgronomyGuideModel(
              id: 'dry_mulch',
              title: 'Protéger le sol contre le dessèchement',
              category: 'Sol et paillage',
              readTimeMinutes: 4,
              seasonLabel: 'Saison sèche à Kinshasa',
              summary:
                  'Le paillage réduit l’évaporation et limite les herbes concurrentes.',
              details: [
                'Étalez une couche de matières végétales sèches autour des plants sans coller le paillis aux tiges.',
                'Désherbez avant de pailler et gardez les bordures propres pour repérer les ravageurs.',
                'Renouvelez le paillage lorsqu’il se décompose et utilisez des matières saines.',
              ],
            ),
            AgronomyGuideModel(
              id: 'dry_planning',
              title: 'Préparer les prochaines plantations',
              category: 'Planification',
              readTimeMinutes: 5,
              seasonLabel: 'Saison sèche à Kinshasa',
              summary:
                  'Profiter de la période sèche pour préparer les planches et les semences.',
              details: [
                'Dégagez les résidus malades et ajoutez du compost mûr avant les prochains semis.',
                'Vérifiez l’écoulement de l’eau et préparez les pépinières à l’abri des pluies intenses.',
                'Choisissez des semences adaptées à la saison et notez la date de semis pour suivre les résultats.',
              ],
            ),
          ];

    return [
      ...seasonalGuides,
      const AgronomyGuideModel(
        id: 'soil_ph',
        title: 'Comprendre le pH du sol',
        category: 'Sol',
        readTimeMinutes: 5,
        seasonLabel: 'Toute saison',
        summary: 'Vérifier le pH avant toute correction du sol.',
        details: [
          'Mesurez le pH à plusieurs endroits représentatifs de la parcelle.',
          'Comparez le résultat aux besoins de la culture prévue ; toutes les plantes n’ont pas les mêmes préférences.',
          'Évitez les corrections à l’aveugle. Demandez un conseil local avant d’ajouter de la chaux ou un autre amendement.',
        ],
      ),
      const AgronomyGuideModel(
        id: 'crop_rotation',
        title: 'Alterner les cultures',
        category: 'Planification',
        readTimeMinutes: 5,
        seasonLabel: 'Toute saison',
        summary:
            'La rotation aide à préserver le sol et à réduire certains ravageurs.',
        details: [
          'Évitez de remettre la même famille de plantes au même endroit à chaque cycle.',
          'Alternez si possible légumes-feuilles, légumineuses et cultures à racines.',
          'Notez les cultures et les problèmes rencontrés pour planifier la parcelle suivante.',
        ],
      ),
    ];
  }
}
