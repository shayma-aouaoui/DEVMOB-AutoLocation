import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/booking_entity.dart';
import '../../domain/entities/payment_entity.dart';
import '../blocs/booking/booking_bloc.dart';
import '../themes/app_theme.dart';

class CheckoutReceiptScreen extends StatelessWidget {
  const CheckoutReceiptScreen({super.key, required this.booking});

  final BookingEntity booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stripe Checkout')),
      body: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          final isPaying = state.status == BookingFlowStatus.paying;
          final receipt = state.status == BookingFlowStatus.paid
              ? state.receipt
              : null;

          if (receipt != null) {
            return _DigitalReceiptView(
              booking: state.activeBooking ?? booking,
              receipt: receipt,
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.electricCobalt.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.electricCobalt),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: AppColors.electricCobalt),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Stripe Test Mode — No real card will be charged.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.vehicleName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${booking.pickupCity} → ${booking.dropoffCity} • ${booking.rentalDays} days',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      if (booking.withChauffeur) ...[
                        const SizedBox(height: 4),
                        const Text(
                          'Private Chauffeur Included',
                          style: TextStyle(
                            color: AppColors.emeraldAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const Divider(height: 24, color: AppColors.slateBorder),
                      _SummaryLine(
                        label: 'Rental Amount',
                        value: '${booking.totalAmount.toStringAsFixed(2)} TND',
                      ),
                      _SummaryLine(
                        label: 'Refundable Caution Hold',
                        value: '${booking.cautionAmount.toStringAsFixed(2)} TND',
                      ),
                      const Divider(height: 20, color: AppColors.slateBorder),
                      _SummaryLine(
                        label: 'Total Authorized',
                        value:
                            '${(booking.totalAmount + booking.cautionAmount).toStringAsFixed(2)} TND',
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.credit_card, color: AppColors.electricCobalt),
                  title: Text('Visa Test Card •••• 4242'),
                  subtitle: Text('Exp 12/29 • CVC 424'),
                  trailing: Icon(Icons.check_circle, color: AppColors.emeraldAccent),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                key: const Key('confirm_stripe_payment_button'),
                onPressed: isPaying
                    ? null
                    : () => context
                        .read<BookingBloc>()
                        .add(BookingCheckoutRequested(booking)),
                icon: isPaying
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.pureWhite,
                        ),
                      )
                    : const Icon(Icons.lock),
                label: Text(
                  isPaying
                      ? 'Processing Stripe Test Payment...'
                      : 'Pay ${booking.totalAmount.toStringAsFixed(2)} TND Now',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DigitalReceiptView extends StatelessWidget {
  const _DigitalReceiptView({
    required this.booking,
    required this.receipt,
  });

  final BookingEntity booking;
  final DigitalReceiptEntity receipt;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 72,
          color: AppColors.emeraldAccent,
        ),
        const SizedBox(height: 12),
        const Text(
          'Booking Confirmed!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Digital Receipt ${receipt.receiptNumber}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.emeraldAccent),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SummaryLine(label: 'Vehicle', value: booking.vehicleName),
                _SummaryLine(label: 'Status', value: booking.status),
                _SummaryLine(
                  label: 'Stripe Intent',
                  value: receipt.stripePaymentIntentId,
                ),
                const Divider(height: 20, color: AppColors.slateBorder),
                _SummaryLine(
                  label: 'Rental Paid',
                  value: '${receipt.rentalAmount.toStringAsFixed(2)} TND',
                ),
                _SummaryLine(
                  label: 'Caution Held',
                  value: '${receipt.cautionHoldAmount.toStringAsFixed(2)} TND',
                ),
                _SummaryLine(
                  label: 'Total Authorized',
                  value: '${receipt.totalAuthorized.toStringAsFixed(2)} TND',
                  bold: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          key: const Key('back_to_fleet_button'),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          child: const Text('Done — Back to Fleet'),
        ),
      ],
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: bold
                    ? AppColors.emeraldAccent
                    : AppColors.textLightPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
