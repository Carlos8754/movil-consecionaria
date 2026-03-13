class VehicleModel {
  final String id;
  final String code;
  final String name;
  final String brandId;

  VehicleModel({
    required this.id,
    required this.code,
    required this.name,
    required this.brandId,
  });

  factory VehicleModel.fromFirestore(Map<String, dynamic> data, String id) {
    return VehicleModel(
      id: id,
      code: data['code'] ?? '',
      name: data['name'] ?? '',
      brandId: data['brandId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'code': code,
        'name': name,
        'brandId': brandId,
      };
}