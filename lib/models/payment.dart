// payment.dart
class Payment {
  final int id;
  final String name;
  final int partnerId;
  final String partnerName;
  final double amount;
  final String paymentDate;
  final String state;
  final String paymentMethod;
  final String reference;
  final String invoiceId;

  Payment({
    required this.id,
    required this.name,
    required this.partnerId,
    required this.partnerName,
    required this.amount,
    required this.paymentDate,
    required this.state,
    required this.paymentMethod,
    required this.reference,
    required this.invoiceId,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      partnerId: json['partner_id'] ?? 0,
      partnerName: json['partner_name'] ?? json['partner_id']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentDate: json['payment_date'] ?? '',
      state: json['state'] ?? 'draft',
      paymentMethod: json['payment_method'] ?? json['journal_id'] ?? '',
      reference: json['reference'] ?? json['name'] ?? '',
      invoiceId: json['invoice_id']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'partner_id': partnerId,
      'partner_name': partnerName,
      'amount': amount,
      'payment_date': paymentDate,
      'state': state,
      'payment_method': paymentMethod,
      'reference': reference,
      'invoice_id': invoiceId,
    };
  }

  // Helper methods
  String get displayAmount => 'KES ${amount.toStringAsFixed(2)}';

  String get displayState {
    switch (state.toLowerCase()) {
      case 'posted':
        return 'Completed';
      case 'draft':
        return 'Pending';
      case 'cancelled':
        return 'Cancelled';
      default:
        return state;
    }
  }

  bool get isCompleted => state.toLowerCase() == 'posted';
  bool get isPending => state.toLowerCase() == 'draft';
  bool get isCancelled => state.toLowerCase() == 'cancelled';

  // Copy with method for updates
  Payment copyWith({
    int? id,
    String? name,
    int? partnerId,
    String? partnerName,
    double? amount,
    String? paymentDate,
    String? state,
    String? paymentMethod,
    String? reference,
    String? invoiceId,
  }) {
    return Payment(
      id: id ?? this.id,
      name: name ?? this.name,
      partnerId: partnerId ?? this.partnerId,
      partnerName: partnerName ?? this.partnerName,
      amount: amount ?? this.amount,
      paymentDate: paymentDate ?? this.paymentDate,
      state: state ?? this.state,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      reference: reference ?? this.reference,
      invoiceId: invoiceId ?? this.invoiceId,
    );
  }
}
