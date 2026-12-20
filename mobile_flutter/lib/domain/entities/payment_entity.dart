import 'package:equatable/equatable.dart';

class DigitalReceiptEntity extends Equatable {
  const DigitalReceiptEntity({
    required this.receiptNumber,
    required this.paymentId,
    required this.bookingId,
    required this.rentalAmount,
    required this.cautionHoldAmount,
    required this.totalAuthorized,
    required this.currency,
    required this.stripePaymentIntentId,
    required this.status,
    required this.issuedAt,
  });

  final String receiptNumber;
  final String paymentId;
  final String bookingId;
  final double rentalAmount;
  final double cautionHoldAmount;
  final double totalAuthorized;
  final String currency;
  final String stripePaymentIntentId;
  final String status;
  final DateTime issuedAt;

  @override
  List<Object?> get props => [
        receiptNumber,
        paymentId,
        bookingId,
        rentalAmount,
        cautionHoldAmount,
        totalAuthorized,
        currency,
        stripePaymentIntentId,
        status,
        issuedAt,
      ];
}
