import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vehicle_entity.dart';
import '../blocs/booking/booking_bloc.dart';
import '../themes/app_theme.dart';
import 'checkout_receipt_screen.dart';

class VehicleDetailScreen extends StatefulWidget {
  const VehicleDetailScreen({super.key, required this.vehicle});

  final VehicleEntity vehicle;

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  static const List<String> _cities = [
    'Tunis',
    'Hammamet',
    'Sousse',
    'Sfax',
    'Djerba',
    'Paris',
    'Lyon',
  ];

  late DateTime _startDate;
  late DateTime _endDate;
  late String _pickupCity;
  late String _dropoffCity;
  bool _withChauffeur = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day + 1);
    _endDate = DateTime(now.year, now.month, now.day + 4);
    _pickupCity = _cities.contains(widget.vehicle.city)
        ? widget.vehicle.city
        : _cities.first;
    _dropoffCity = _pickupCity;
    _requestEstimate();
  }

  void _requestEstimate() {
    context.read<BookingBloc>().add(BookingEstimateRequested(
          baseDailyPrice: widget.vehicle.dailyPrice,
          startDate: _startDate,
          endDate: _endDate,
          withChauffeur: _withChauffeur,
        ));
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final first = isStart ? DateTime.now() : _startDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      } else {
        _endDate = picked;
      }
    });
    _requestEstimate();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final v = widget.vehicle;

    return BlocListener<BookingBloc, BookingState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status &&
          curr.status == BookingFlowStatus.awaitingPayment &&
          curr.activeBooking != null,
      listener: (context, state) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CheckoutReceiptScreen(booking: state.activeBooking!),
          ),
        );
      },
      child: Scaffold(
        appBar: AppBar(title: Text(v.displayName)),
        body: BlocBuilder<BookingBloc, BookingState>(
          builder: (context, state) {
            final estimate = state.estimate;
            final isCreating = state.status == BookingFlowStatus.creating;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.displayName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${v.modelYear} • ${v.category} • ${v.city}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${v.dailyPrice.toStringAsFixed(0)} TND/day',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.emeraldAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Chip(label: Text(v.transmission)),
                            Chip(label: Text(v.fuelType)),
                            Chip(label: Text('${v.seats} seats')),
                            if (v.chauffeurAvailable)
                              const Chip(label: Text('Chauffeur Eligible')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Trip Dates & Locations',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isStart: true),
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text('From ${_fmt(_startDate)}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isStart: false),
                        icon: const Icon(Icons.event, size: 16),
                        label: Text('To ${_fmt(_endDate)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _pickupCity,
                        decoration: const InputDecoration(labelText: 'Pickup City'),
                        items: _cities
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _pickupCity = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _dropoffCity,
                        decoration: const InputDecoration(labelText: 'Dropoff City'),
                        items: _cities
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _dropoffCity = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  key: const Key('chauffeur_switch'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include Professional Chauffeur'),
                  subtitle: Text(
                    v.chauffeurAvailable
                        ? '+45 TND/day • Private driver included'
                        : 'Not available for this vehicle',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  value: _withChauffeur,
                  onChanged: v.chauffeurAvailable
                      ? (val) {
                          setState(() => _withChauffeur = val);
                          _requestEstimate();
                        }
                      : null,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: estimate == null
                        ? const Center(child: CircularProgressIndicator())
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Dynamic Price Breakdown',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.electricCobalt
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${estimate.dynamicMultiplier}x',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.electricCobalt,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                estimate.pricingNote,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.emeraldAccent,
                                ),
                              ),
                              const Divider(height: 20, color: AppColors.slateBorder),
                              _PriceRow(
                                label:
                                    'Rental (${estimate.rentalDays} days × ${estimate.baseDailyPrice.toStringAsFixed(0)} TND)',
                                value: '${estimate.rentalSubtotal.toStringAsFixed(2)} TND',
                              ),
                              if (estimate.chauffeurFee > 0)
                                _PriceRow(
                                  label: 'Chauffeur Service',
                                  value: '${estimate.chauffeurFee.toStringAsFixed(2)} TND',
                                ),
                              const Divider(height: 18, color: AppColors.slateBorder),
                              _PriceRow(
                                label: 'Total Rental',
                                value: '${estimate.totalAmount.toStringAsFixed(2)} TND',
                                bold: true,
                                highlight: true,
                              ),
                              _PriceRow(
                                label: 'Refundable Caution Hold',
                                value: '${estimate.cautionAmount.toStringAsFixed(2)} TND',
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  key: const Key('reserve_and_pay_button'),
                  onPressed: isCreating
                      ? null
                      : () {
                          context.read<BookingBloc>().add(
                                BookingCreateRequested(
                                  vehicle: v,
                                  startDate: _startDate,
                                  endDate: _endDate,
                                  withChauffeur: _withChauffeur,
                                  pickupCity: _pickupCity,
                                  dropoffCity: _dropoffCity,
                                ),
                              );
                        },
                  child: isCreating
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.pureWhite,
                          ),
                        )
                      : const Text('Reserve & Continue to Stripe Checkout'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: bold ? AppColors.textLightPrimary : AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 17 : 14,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: highlight
                  ? AppColors.emeraldAccent
                  : AppColors.textLightPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
