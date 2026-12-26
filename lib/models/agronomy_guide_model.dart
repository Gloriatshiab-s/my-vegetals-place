class AgronomyGuideModel {
  const AgronomyGuideModel({
    required this.id,
    required this.title,
    required this.category,
    required this.readTimeMinutes,
    required this.summary,
    required this.seasonLabel,
    required this.details,
    this.iconName = 'bookOpen',
  });

  final String id;
  final String title;
  final String category;
  final int readTimeMinutes;
  final String summary;
  final String seasonLabel;
  final List<String> details;
  final String iconName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'readTimeMinutes': readTimeMinutes,
        'summary': summary,
        'seasonLabel': seasonLabel,
        'details': details,
        'iconName': iconName,
      };
}
