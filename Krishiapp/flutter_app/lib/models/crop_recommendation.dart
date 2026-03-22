class CropRecommendation {
  final String district;
  final String recommendedCrop;
  final String cropYield;
  final String expectedPrice;

  CropRecommendation({
    required this.district,
    required this.recommendedCrop,
    required this.cropYield,
    required this.expectedPrice,
  });

  factory CropRecommendation.fromJson(Map<String, dynamic> json) {
    return CropRecommendation(
      district: json['District'],
      recommendedCrop: json['Recommended_Crop'],
      cropYield: json['Yield'].toString(),
      expectedPrice: json['Expected_Price'].toString(),
    );
  }
}
