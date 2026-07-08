import 'booking_model.dart';

class PaymentModel {
  final int id;
  final int bookingId;
  final int tenantId;
  final double amount;
  final String billingMonth;
  final String status;
  final String? paymentProof;
  final BookingModel? booking;

  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.tenantId,
    required this.amount,
    required this.billingMonth,
    required this.status,
    this.paymentProof,
    this.booking,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      bookingId: int.tryParse(json['booking_id'].toString()) ?? 0,
      tenantId: int.tryParse(json['tenant_id'].toString()) ?? 0,
      amount: double.parse(json['amount'].toString()),
      billingMonth: json['billing_month'],
      status: json['status'],
      paymentProof: json['payment_proof'],
      booking: json['booking'] != null
          ? BookingModel.fromJson(json['booking'])
          : null,
    );
  }

  bool get isPaid => status == 'lunas';
  bool get hasProof => paymentProof != null && paymentProof!.isNotEmpty;
}

