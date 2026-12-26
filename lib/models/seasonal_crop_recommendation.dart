import 'crop_category.dart';

class SeasonalCropRecommendation {
  const SeasonalCropRecommendation({
    required this.id,
    required this.name,
    required this.category,
    required this.variety,
    required this.seasonLabel,
    required this.suitableMonths,
    required this.summary,
    required this.aiReason,
  });

  final String id;
  final String name;
  final CropCategory category;
  final String variety;
  final String seasonLabel;
  final List<int> suitableMonths;
  final String summary;
  final String aiReason;

  bool isSuitableForMonth(int month) => suitableMonths.contains(month);
}
