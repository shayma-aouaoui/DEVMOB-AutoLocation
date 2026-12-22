import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/booking_entity.dart';
import '../blocs/booking/booking_bloc.dart';
import '../themes/app_theme.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BookingBloc>().add(const BookingHistoryRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          if (state.history.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 56,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No bookings yet',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Explore the fleet and reserve your first vehicle.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.history.length,
            itemBuilder: (context, index) {
              final b = state.history[index];
              return _BookingCard(booking: b);
            },
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});

  final BookingEntity booking;

  Color _statusColor(String status) {
    return switch (status) {
      'CONFIRMED' || 'ACTIVE' || 'COMPLETED' => AppColors.emeraldAccent,
      'CANCELLED' => AppColors.dangerCrimson,
      _ => AppColors.warningAmber,
    };
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _statusColor(booking.status);
    final canCancel =
        booking.status == 'PENDING_PAYMENT' || booking.status == 'CONFIRMED';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.vehicleName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: badgeColor),
                  ),
                  child: Text(
                    booking.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${booking.pickupCity} → ${booking.dropoffCity} • ${booking.rentalDays} days',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (booking.withChauffeur) ...[
              const SizedBox(height: 4),
              const Text(
                'Includes Chauffeur',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.emeraldAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const Divider(height: 20, color: AppColors.slateBorder),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${booking.totalAmount.toStringAsFixed(2)} TND',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.emeraldAccent,
                  ),
                ),
                if (canCancel)
                  TextButton.icon(
                    onPressed: () => context
                        .read<BookingBloc>()
                        .add(BookingCancelRequested(booking)),
                    icon: const Icon(
                      Icons.cancel_outlined,
                      size: 18,
                      color: AppColors.dangerCrimson,
                    ),
                    label: const Text(
                      'Cancel',
                      style: TextStyle(color: AppColors.dangerCrimson),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
