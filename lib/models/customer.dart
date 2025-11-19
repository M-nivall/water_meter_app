// customer.dart
class Customer {
  final int id;
  final String name;
  final String? phone;
  final String? street;
  final String? meterNumber; // ← Added: Meter number field

  Customer({
    required this.id,
    required this.name,
    this.phone,
    this.street,
    this.meterNumber, // ← Added to constructor
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      street: json['street'],
      meterNumber:
          json['meter_number'] ??
          json['x_meter_number'] ??
          '', // ← Added: Support for Odoo field
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'street': street,
      'meter_number': meterNumber, // ← Added: Include in serialization
    };
  }
}
