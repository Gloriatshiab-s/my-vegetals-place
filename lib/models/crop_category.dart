enum CropCategory {
  legumes,
  tubercules,
  cereales,
  fruits,
  aromates,
  legumineuses,
}

extension CropCategoryX on CropCategory {
  String get label => switch (this) {
        CropCategory.legumes => 'Légumes',
        CropCategory.tubercules => 'Tubercules',
        CropCategory.cereales => 'Céréales',
        CropCategory.fruits => 'Fruits',
        CropCategory.aromates => 'Aromates',
        CropCategory.legumineuses => 'Légumineuses',
      };
}
