// invoice_line.dart - matches your Odoo account.move.line model
class InvoiceLine {
  final int id;
  final int productId;
  final String productName;
  final double quantity;
  final double previousMeterReading;
  final double newMeterReading;
  final double actualMeterReading;
  final bool isWaterMeter;
  final double unitPrice;
  final double totalPrice;

  InvoiceLine({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.previousMeterReading,
    required this.newMeterReading,
    required this.actualMeterReading,
    required this.isWaterMeter,
    this.unitPrice = 0.0,
    this.totalPrice = 0.0,
  });

  factory InvoiceLine.fromJson(Map<String, dynamic> json) {
    // Handle product_id which might be [id, name] or just id
    int productId = 0;
    String productName = '';

    if (json['product_id'] != null) {
      if (json['product_id'] is List && json['product_id'].length >= 2) {
        productId = json['product_id'][0] as int? ?? 0;
        productName = json['product_id'][1] as String? ?? '';
      } else if (json['product_id'] is int) {
        productId = json['product_id'] as int;
        productName = json['name'] as String? ?? '';
      }
    }

    final quantity = (json['quantity'] as num?)?.toDouble() ?? 0.0;
    final previousReading =
        (json['previous_meter_reading'] as num?)?.toDouble() ?? 0.0;
    final newReading = (json['new_meter_reading'] as num?)?.toDouble() ?? 0.0;
    final actualReading =
        (json['actual_meter_reading'] as num?)?.toDouble() ?? 0.0;
    final unitPrice = (json['price_unit'] as num?)?.toDouble() ?? 0.0;
    final totalPrice =
        (json['price_subtotal'] as num?)?.toDouble() ?? (quantity * unitPrice);

    return InvoiceLine(
      id: json['id'] ?? 0,
      productId: productId,
      productName: productName,
      quantity: quantity,
      previousMeterReading: previousReading,
      newMeterReading: newReading,
      actualMeterReading: actualReading,
      isWaterMeter: json['is_water_meter'] ?? false,
      unitPrice: unitPrice,
      totalPrice: totalPrice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': [productId, productName],
      'quantity': quantity,
      'previous_meter_reading': previousMeterReading,
      'new_meter_reading': newMeterReading,
      'actual_meter_reading': actualMeterReading,
      'is_water_meter': isWaterMeter,
      'price_unit': unitPrice,
      'price_subtotal': totalPrice,
    };
  }

  // Helper methods
  bool get isValidReading => newMeterReading >= previousMeterReading;
  double get consumption => newMeterReading - previousMeterReading;
  bool get hasReading => previousMeterReading > 0 || newMeterReading > 0;

  // Copy with method for updates
  InvoiceLine copyWith({
    int? id,
    int? productId,
    String? productName,
    double? quantity,
    double? previousMeterReading,
    double? newMeterReading,
    double? actualMeterReading,
    bool? isWaterMeter,
    double? unitPrice,
    double? totalPrice,
  }) {
    return InvoiceLine(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      previousMeterReading: previousMeterReading ?? this.previousMeterReading,
      newMeterReading: newMeterReading ?? this.newMeterReading,
      actualMeterReading: actualMeterReading ?? this.actualMeterReading,
      isWaterMeter: isWaterMeter ?? this.isWaterMeter,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }

  @override
  String toString() {
    return 'InvoiceLine(id: $id, product: $productName, previous: $previousMeterReading, new: $newMeterReading, actual: $actualMeterReading)';
  }
}
