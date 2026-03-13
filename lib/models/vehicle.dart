class Vehicle {
  final String id;
  final String code;
  final String plate;
  final String modelId;
  final String description;
  final String fuelType;
  final String vehicleType;

  Vehicle({
    required this.id,
    required this.code,
    required this.plate,
    required this.modelId,
    required this.description,
    required this.fuelType,
    required this.vehicleType,
  });

  factory Vehicle.fromFirestore(Map<String, dynamic> data, String id) {
    return Vehicle(
      id: id,
      code: data['code'] ?? '',
      plate: data['plate'] ?? '',
      modelId: data['modelId'] ?? '',
      description: data['description'] ?? '',
      fuelType: data['fuelType'] ?? '',
      vehicleType: data['vehicleType'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'code': code,
        'plate': plate,
        'modelId': modelId,
        'description': description,
        'fuelType': fuelType,
        'vehicleType': vehicleType,
      };
}