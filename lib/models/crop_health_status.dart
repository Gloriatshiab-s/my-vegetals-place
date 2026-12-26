enum CropHealthStatus { optimal, warning, danger }

extension CropHealthStatusX on CropHealthStatus {
  String get label => switch (this) {
        CropHealthStatus.optimal => 'Optimal',
        CropHealthStatus.warning => 'À surveiller',
        CropHealthStatus.danger => 'Critique',
      };
}
