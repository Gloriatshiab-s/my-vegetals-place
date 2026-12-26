class MarketOfferModel {
  const MarketOfferModel({
    required this.id,
    required this.cropName,
    required this.priceCdf,
    required this.quantity,
    required this.sellerName,
    required this.location,
    required this.harvestDate,
    this.imageUrl = '',
    this.description = '',
    this.photoLabels = const [],
    this.parcelId,
  });

  final String id;
  final String cropName;
  final int priceCdf;
  final String quantity;
  final String sellerName;
  final String location;
  final DateTime harvestDate;
  final String imageUrl;
  final String description;
  final List<String> photoLabels;
  final String? parcelId;

  MarketOfferModel copyWith({
    String? quantity,
    int? priceCdf,
    String? description,
  }) {
    return MarketOfferModel(
      id: id,
      cropName: cropName,
      priceCdf: priceCdf ?? this.priceCdf,
      quantity: quantity ?? this.quantity,
      sellerName: sellerName,
      location: location,
      harvestDate: harvestDate,
      imageUrl: imageUrl,
      description: description ?? this.description,
      photoLabels: photoLabels,
      parcelId: parcelId,
    );
  }
}
