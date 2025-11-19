// meter_reading.dart
class MeterReading {
  final int id;
  final String customerName;
  final int customerId;
  final int productId;
  final String productName;
  final double previousReading;
  final double newReading;
  final double actualConsumption;
  final String readingDate;
  final bool isWaterMeter;
  final double unitPrice;
  final double totalPrice;
  final String meterNumber;
  final String status;

  MeterReading({
    required this.id,
    required this.customerName,
    required this.customerId,
    required this.productId,
    required this.productName,
    required this.previousReading,
    required this.newReading,
    required this.actualConsumption,
    required this.readingDate,
    required this.isWaterMeter,
    this.unitPrice = 0.0,
    this.totalPrice = 0.0,
    this.meterNumber = '',
    this.status = 'draft',
  });

  factory MeterReading.fromJson(Map<String, dynamic> json) {
    return MeterReading(
      id: json['id'] ?? 0,
      customerName: json['customer_name'] ?? json['partner_name'] ?? '',
      customerId: json['customer_id'] ?? json['partner_id'] ?? 0,
      productId: json['product_id'] ?? 0,
      productName: json['product_name'] ?? json['name'] ?? '',
      previousReading:
          (json['previous_reading'] as num?)?.toDouble() ??
          (json['previous_meter_reading'] as num?)?.toDouble() ??
          0.0,
      newReading:
          (json['new_reading'] as num?)?.toDouble() ??
          (json['new_meter_reading'] as num?)?.toDouble() ??
          0.0,
      actualConsumption:
          (json['actual_consumption'] as num?)?.toDouble() ??
          (json['actual_meter_reading'] as num?)?.toDouble() ??
          0.0,
      readingDate: json['reading_date'] ?? json['date'] ?? '',
      isWaterMeter: json['is_water_meter'] ?? false,
      unitPrice:
          (json['unit_price'] as num?)?.toDouble() ??
          (json['price_unit'] as num?)?.toDouble() ??
          0.0,
      totalPrice:
          (json['total_price'] as num?)?.toDouble() ??
          (json['price_subtotal'] as num?)?.toDouble() ??
          0.0,
      meterNumber: json['meter_number'] ?? json['serial_number'] ?? '',
      status: json['status'] ?? json['state'] ?? 'draft',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'customer_id': customerId,
      'product_id': productId,
      'product_name': productName,
      'previous_reading': previousReading,
      'new_reading': newReading,
      'actual_consumption': actualConsumption,
      'reading_date': readingDate,
      'is_water_meter': isWaterMeter,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'meter_number': meterNumber,
      'status': status,
    };
  }

  // Get the difference between readings
  double get consumption => newReading - previousReading;

  // Validate if new reading is valid
  bool get isValidReading => newReading >= previousReading && newReading >= 0;

  // Calculate total amount based on consumption and unit price
  double get calculatedTotal => consumption * unitPrice;

  // Check if reading is complete
  bool get isComplete => newReading > 0 && isValidReading;

  // Check if reading needs review
  bool get needsReview => !isValidReading && newReading > 0;

  // Get display amount
  String get displayAmount => 'KES ${calculatedTotal.toStringAsFixed(2)}';

  // Get display consumption
  String get displayConsumption => '${consumption.toStringAsFixed(2)} m³';

  // Get status display text
  String get displayStatus {
    switch (status.toLowerCase()) {
      case 'draft':
        return 'Pending';
      case 'posted':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  // Copy with method for updates
  MeterReading copyWith({
    int? id,
    String? customerName,
    int? customerId,
    int? productId,
    String? productName,
    double? previousReading,
    double? newReading,
    double? actualConsumption,
    String? readingDate,
    bool? isWaterMeter,
    double? unitPrice,
    double? totalPrice,
    String? meterNumber,
    String? status,
  }) {
    return MeterReading(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerId: customerId ?? this.customerId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      previousReading: previousReading ?? this.previousReading,
      newReading: newReading ?? this.newReading,
      actualConsumption: actualConsumption ?? this.actualConsumption,
      readingDate: readingDate ?? this.readingDate,
      isWaterMeter: isWaterMeter ?? this.isWaterMeter,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      meterNumber: meterNumber ?? this.meterNumber,
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return 'MeterReading(id: $id, customer: $customerName, previous: $previousReading, new: $newReading, consumption: $consumption)';
  }

  // Check if two readings are equal
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MeterReading &&
        other.id == id &&
        other.customerId == customerId &&
        other.productId == productId &&
        other.newReading == newReading;
  }

  @override
  int get hashCode {
    return Object.hash(id, customerId, productId, newReading);
  }
}
