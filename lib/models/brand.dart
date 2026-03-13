class Brand {
  final String id;
  final String code;
  final String name;

  Brand({required this.id, required this.code, required this.name});

  factory Brand.fromFirestore(Map<String, dynamic> data, String id) {
    return Brand(
      id: id,
      code: data['code'] ?? '',
      name: data['name'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {'code': code, 'name': name};
}