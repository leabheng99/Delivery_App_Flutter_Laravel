class Delivery {
  final int id;
  final String name;
  final String? phone;
  final String? vehicleType;
  final String status;

  Delivery({
    required this.id,
    required this.name,
    this.phone,
    this.vehicleType,
    required this.status,
  });

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      vehicleType: json['vehicle_type'],
      status: json['status'] ?? 'Available',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'vehicle_type': vehicleType,
      'status': status,
    };
  }
}
