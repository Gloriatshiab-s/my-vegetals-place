import '../models/crop_category.dart';
import '../models/seasonal_crop_recommendation.dart';

/// Recommandations IA adaptées aux saisons de Kinshasa (RDC).
class SeasonalAiService {
  static const _allRecommendations = [
    SeasonalCropRecommendation(
      id: 'rec_tomate',
      name: 'Tomate',
      category: CropCategory.legumes,
      variety: 'Roma VF',
      seasonLabel: 'Toute saison, avec précautions',
      suitableMonths: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary:
          'Possible toute l’année ; en période pluvieuse, prévoir drainage et tuteurage.',
      aiReason:
          'La tomate est possible en saison des pluies si l’eau stagne peu et si le feuillage reste aéré.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_aubergine',
      name: 'Aubergine',
      category: CropCategory.legumes,
      variety: 'Black Beauty',
      seasonLabel: 'Toute saison',
      suitableMonths: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary:
          'Culture ensoleillée ; éviter l’eau stagnante et espacer les plants.',
      aiReason:
          'L’aubergine peut se cultiver toute l’année avec un sol drainé.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_chou',
      name: 'Chou',
      category: CropCategory.legumes,
      variety: 'Copenhagen',
      seasonLabel: 'Périodes moins chaudes',
      suitableMonths: [3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary: 'Préférer une pépinière ombragée et surveiller les chenilles.',
      aiReason:
          'Le chou réussit mieux quand les fortes chaleurs sont limitées.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_amarante',
      name: 'Amarante (bitekuteku)',
      category: CropCategory.legumes,
      variety: 'Locale',
      seasonLabel: 'Toute saison',
      suitableMonths: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary:
          'Légume-feuille à cycle court ; récolter régulièrement les jeunes feuilles.',
      aiReason:
          'L’amarante pousse rapidement et convient aux petites parcelles.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_gombo',
      name: 'Gombo',
      category: CropCategory.legumes,
      variety: 'Clemson',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3, 4],
      summary: 'Semis direct dans un sol meuble ; récolter les gousses jeunes.',
      aiReason: 'La chaleur et l’humidité soutiennent la croissance du gombo.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_laitue',
      name: 'Laitue',
      category: CropCategory.legumes,
      variety: 'Locale',
      seasonLabel: 'Périodes moins chaudes',
      suitableMonths: [3, 4, 5, 6, 7, 8, 9, 10, 11],
      summary:
          'Faire une pépinière à l’ombre légère et assurer un bon écoulement de l’eau.',
      aiReason:
          'Une humidité régulière convient à la laitue, sans laisser le sol détrempé.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_concombre',
      name: 'Concombre',
      category: CropCategory.legumes,
      variety: 'Marketmore',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3, 4],
      summary:
          'Semis direct ; palisser les tiges et éviter que les fruits touchent le sol.',
      aiReason:
          'Le concombre profite de l’humidité si les feuilles et les racines restent aérées.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_courge',
      name: 'Courge',
      category: CropCategory.legumes,
      variety: 'Locale',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3, 4],
      summary:
          'Prévoir de l’espace, un sol drainé et surveiller les jeunes plants.',
      aiReason:
          'La courge se développe bien pendant les pluies avec suffisamment d’espace.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_oignon',
      name: 'Oignon',
      category: CropCategory.legumes,
      variety: 'Violet de Galmi',
      seasonLabel: 'Saison sèche',
      suitableMonths: [5, 6, 7, 8, 9],
      summary:
          'Préférer une période moins humide et un sol fin, meuble et drainé.',
      aiReason:
          'Un temps moins pluvieux limite le risque de pourriture des bulbes.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_manioc',
      name: 'Manioc',
      category: CropCategory.tubercules,
      variety: 'F100',
      seasonLabel: 'Toute saison',
      suitableMonths: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary: 'Boutures saines ; le début des pluies facilite la reprise.',
      aiReason:
          'Le manioc est adapté à la région et peut être planté toute l’année.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_patate',
      name: 'Patate douce',
      category: CropCategory.tubercules,
      variety: 'Orange',
      seasonLabel: 'Saison humide',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3, 4, 5],
      summary:
          'Planter des boutures saines sur des buttes pour évacuer l’excès d’eau.',
      aiReason:
          'Les pluies aident à l’installation des boutures ; les buttes protègent les racines.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_igname',
      name: 'Igname',
      category: CropCategory.tubercules,
      variety: 'Florido',
      seasonLabel: 'Saison humide',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3, 4, 5],
      summary:
          'Planter en sol meuble, sans eau stagnante, avec un support pour les tiges.',
      aiReason:
          'Le début de la saison des pluies favorise l’installation de l’igname.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_taro',
      name: 'Taro (macabo)',
      category: CropCategory.tubercules,
      variety: 'Local',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [10, 11, 12, 1, 2, 3, 4],
      summary:
          'Aime l’humidité, mais choisir un emplacement où l’eau ne stagne pas.',
      aiReason: 'Le taro apprécie les sols humides de la saison des pluies.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_mais',
      name: 'Maïs',
      category: CropCategory.cereales,
      variety: 'Samaru',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3, 4],
      summary:
          'Semer en lignes ; désherber tôt et éviter les parcelles inondables.',
      aiReason:
          'Le maïs profite des pluies pour démarrer, à condition que la parcelle soit drainée.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_riz',
      name: 'Riz',
      category: CropCategory.cereales,
      variety: 'Nerica',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [10, 11, 12, 1, 2, 3, 4],
      summary:
          'À réserver aux bas-fonds ou parcelles aménagées qui retiennent l’eau.',
      aiReason:
          'Le riz pluvial peut profiter des pluies, mais demande un terrain adapté.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_sorgho',
      name: 'Sorgho',
      category: CropCategory.cereales,
      variety: 'Locale',
      seasonLabel: 'Saison sèche',
      suitableMonths: [5, 6, 7, 8, 9],
      summary:
          'Céréale résistante à la sécheresse ; choisir une variété adaptée à la zone.',
      aiReason:
          'Le sorgho tolère mieux les périodes sèches que plusieurs autres céréales.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_millet',
      name: 'Mil',
      category: CropCategory.cereales,
      variety: 'Locale',
      seasonLabel: 'Saison sèche',
      suitableMonths: [5, 6, 7, 8, 9],
      summary:
          'Culture résistante à la sécheresse, à semer dans un sol bien préparé.',
      aiReason:
          'Le mil peut convenir aux périodes moins pluvieuses selon la variété locale.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_papaye',
      name: 'Papaye',
      category: CropCategory.fruits,
      variety: 'Solo',
      seasonLabel: 'Toute saison',
      suitableMonths: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary:
          'Planter en sol profond et drainé ; protéger les jeunes plants du vent.',
      aiReason:
          'La papaye est adaptée au climat local si ses racines ne restent pas dans l’eau.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_banane',
      name: 'Banane plantain',
      category: CropCategory.fruits,
      variety: 'Grand Nain',
      seasonLabel: 'Saison humide',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3, 4],
      summary:
          'Planter des rejets sains dans un sol riche ; garder de l’espace entre les pieds.',
      aiReason: 'Les pluies facilitent la reprise des rejets de bananier.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_ananas',
      name: 'Ananas',
      category: CropCategory.fruits,
      variety: 'Cayenne lisse',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3],
      summary: 'Planter des rejets sains dans un sol léger et bien drainé.',
      aiReason: 'La période pluvieuse facilite l’enracinement des rejets.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_pasteque',
      name: 'Pastèque',
      category: CropCategory.fruits,
      variety: 'Sugar Baby',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [9, 10, 11, 12, 1, 2],
      summary:
          'Prévoir un emplacement ensoleillé, spacieux et sans stagnation d’eau.',
      aiReason:
          'La pastèque peut être lancée au début des pluies, avec un bon drainage.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_avocat',
      name: 'Avocatier',
      category: CropCategory.fruits,
      variety: 'Greffé si disponible',
      seasonLabel: 'Début des pluies',
      suitableMonths: [10, 11, 12, 1, 2, 3],
      summary:
          'Planter un jeune arbre en sol profond et drainé ; prévoir de l’espace.',
      aiReason:
          'Les pluies aident l’installation d’un jeune avocatier sans remplacer le drainage.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_piment',
      name: 'Piment',
      category: CropCategory.aromates,
      variety: 'Oiseau',
      seasonLabel: 'Toute saison, avec précautions',
      suitableMonths: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary:
          'Pépinière abritée et sol drainé ; surveiller les maladies en période humide.',
      aiReason:
          'Le piment peut se cultiver toute l’année si l’humidité est maîtrisée.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_basilic',
      name: 'Basilic',
      category: CropCategory.aromates,
      variety: 'Grand vert',
      seasonLabel: 'Toute saison',
      suitableMonths: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary:
          'Récolter les extrémités régulièrement et garder le sol frais, sans excès.',
      aiReason:
          'Le basilic pousse rapidement et s’intègre facilement au potager.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_gingembre',
      name: 'Gingembre',
      category: CropCategory.aromates,
      variety: 'Jaune',
      seasonLabel: 'Saison humide',
      suitableMonths: [10, 11, 12, 1, 2, 3, 4],
      summary:
          'Planter des rhizomes sains sous ombrage léger, dans un sol meuble.',
      aiReason:
          'L’humidité de la saison des pluies favorise le démarrage du gingembre.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_curcuma',
      name: 'Curcuma',
      category: CropCategory.aromates,
      variety: 'Local',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [10, 11, 12, 1, 2, 3, 4],
      summary:
          'Planter des rhizomes sains dans un sol meuble et légèrement ombragé.',
      aiReason:
          'Le curcuma apprécie l’humidité et la chaleur de la saison des pluies.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_citronnelle',
      name: 'Citronnelle',
      category: CropCategory.aromates,
      variety: 'Locale',
      seasonLabel: 'Toute saison',
      suitableMonths: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary: 'Planter des éclats en bordure, dans un endroit ensoleillé.',
      aiReason:
          'La citronnelle est rustique et peut être installée toute l’année.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_arachide',
      name: 'Arachide',
      category: CropCategory.legumineuses,
      variety: 'Locale',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3, 4],
      summary:
          'Semer en sol léger ; éviter les terrains inondables et la récolte trop tardive.',
      aiReason:
          'Les pluies aident le démarrage de l’arachide, qui demande ensuite un sol drainé.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_haricot',
      name: 'Haricot',
      category: CropCategory.legumineuses,
      variety: 'Nain',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [9, 10, 11, 12, 1, 2, 3, 4],
      summary:
          'Semer dans un sol drainé et espacer les plants pour limiter les maladies.',
      aiReason:
          'Le haricot peut profiter des pluies si le feuillage reste aéré.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_niebe',
      name: 'Niébé',
      category: CropCategory.legumineuses,
      variety: 'Local',
      seasonLabel: 'Toute saison',
      suitableMonths: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12],
      summary:
          'Légumineuse adaptée à la chaleur ; surveiller les insectes sur les gousses.',
      aiReason:
          'Le niébé est une option robuste pour diversifier les cultures vivrières toute l’année.',
    ),
    SeasonalCropRecommendation(
      id: 'rec_soja',
      name: 'Soja',
      category: CropCategory.legumineuses,
      variety: 'Locale',
      seasonLabel: 'Saison des pluies',
      suitableMonths: [10, 11, 12, 1, 2, 3],
      summary:
          'Semer au début des pluies dans une parcelle propre et bien drainée.',
      aiReason:
          'Le soja se développe avec une humidité régulière et un bon drainage.',
    ),
  ];

  List<SeasonalCropRecommendation> recommendationsForMonth(int month) {
    return _allRecommendations
        .where((r) => r.isSuitableForMonth(month))
        .toList();
  }

  Map<CropCategory, List<SeasonalCropRecommendation>> groupedByCategory(
    int month, {
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    final filtered = recommendationsForMonth(month).where((r) {
      if (q.isEmpty) return true;
      return r.name.toLowerCase().contains(q) ||
          r.variety.toLowerCase().contains(q) ||
          r.category.label.toLowerCase().contains(q);
    });

    final map = <CropCategory, List<SeasonalCropRecommendation>>{};
    for (final cat in CropCategory.values) {
      final items = filtered.where((r) => r.category == cat).toList();
      if (items.isNotEmpty) map[cat] = items;
    }
    return map;
  }

  String parcelAdvice({
    required String cropName,
    required double humidity,
    required double temperature,
    required double ph,
    required String parcelName,
  }) {
    final buffer =
        StringBuffer('Conseils IA pour $cropName dans $parcelName :\n');
    if (humidity < 45) {
      buffer.write(
          '• Humidité basse (${humidity.round()} %) : arrosez tôt le matin.\n');
    } else if (humidity > 70) {
      buffer.write(
          '• Humidité élevée (${humidity.round()} %) : surveillez le mildiou.\n');
    } else {
      buffer.write('• Humidité optimale (${humidity.round()} %).\n');
    }
    if (temperature > 32) {
      buffer.write(
          '• Température chaude (${temperature.toStringAsFixed(1)}°C) : ombrage léger conseillé.\n');
    } else {
      buffer.write(
          '• Température favorable (${temperature.toStringAsFixed(1)}°C).\n');
    }
    if (ph < 6.0) {
      buffer.write(
          '• pH acide ($ph) : ajoutez du calcaire agricole en faible dose.\n');
    } else if (ph > 7.0) {
      buffer.write('• pH alcalin ($ph) : compost acide recommandé.\n');
    } else {
      buffer.write('• pH du sol adapté ($ph).\n');
    }
    return buffer.toString().trim();
  }

  String synthesizeMarketDescription({
    required String cropName,
    required String parcelName,
    required String notes,
    required List<String> tasksDone,
    required double humidity,
    required double ph,
  }) {
    final done =
        tasksDone.isEmpty ? 'entretien régulier' : tasksDone.join(', ');
    return 'Récolte de $cropName cultivée à $parcelName (Kinshasa). '
        '$done. Humidité moyenne ${humidity.round()} %, pH $ph. '
        '${notes.isNotEmpty ? notes : "Culture suivie dans le journal et accompagnée par l’assistant IA."}';
  }
}
