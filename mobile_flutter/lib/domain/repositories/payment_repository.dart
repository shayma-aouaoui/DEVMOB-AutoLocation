import '../entities/payment_entity.dart';

abstract class PaymentRepository {
  Future<DigitalReceiptEntity> payAndConfirm({
    required String bookingId,
    required double rentalAmount,
    required double cautionAmount,
    String currency = 'TND',
  });
}
