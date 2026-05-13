import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/models/destination.dart';
import 'package:travel_tawau/utils/formatter.dart';
import 'package:travel_tawau/widgets/custom_button.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Booking Confirmation Screen
class BookingConfirmationScreen extends StatelessWidget {
  final Destination destination;
  final DateTime date;
  final int people;
  final double total;
  final String reference;

  const BookingConfirmationScreen({
    super.key,
    required this.destination,
    required this.date,
    required this.people,
    required this.total,
    required this.reference,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacing24),
          child: Column(
            children: [
              const SizedBox(height: AppTheme.spacing32),

              // Success Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 60,
                  color: AppTheme.success,
                ),
              ),
              const SizedBox(height: AppTheme.spacing24),

              Text('Booking Confirmed!', style: AppTheme.h2),
              const SizedBox(height: AppTheme.spacing8),
              Text(
                'Your adventure awaits you!',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.grey600),
              ),
              const SizedBox(height: AppTheme.spacing32),

              // Booking Details Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacing20),
                  child: Column(
                    children: [
                      // QR Code
                      QrImageView(
                        data: reference,
                        version: QrVersions.auto,
                        size: 150,
                        backgroundColor: Colors.white,
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      Text(
                        'Booking Reference',
                        style: AppTheme.caption,
                      ),
                      Text(
                        reference,
                        style: AppTheme.h3.copyWith(color: AppTheme.primary),
                      ),
                      const Divider(height: AppTheme.spacing32),

                      _DetailRow(
                        icon: Icons.location_on,
                        label: 'Destination',
                        value: destination.destinationName,
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      _DetailRow(
                        icon: Icons.calendar_today,
                        label: 'Date',
                        value: DateFormat('EEEE, MMM dd, yyyy').format(date),
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      _DetailRow(
                        icon: Icons.people,
                        label: 'People',
                        value: '$people ${people == 1 ? 'Person' : 'People'}',
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      _DetailRow(
                        icon: Icons.category,
                        label: 'Category',
                        value: destination.categoryName,
                      ),

                      const Divider(height: AppTheme.spacing32),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Paid',
                              style: AppTheme.bodyLarge
                                  .copyWith(fontWeight: FontWeight.w600)),
                          Text(
                            Formatter.currency(total),
                            style: AppTheme.h3.copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacing12),

              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing16,
                  vertical: AppTheme.spacing8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
                  border: Border.all(color: AppTheme.warning),
                ),
                child: Text(
                  'Pending Confirmation',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacing32),

              // Actions
              CustomButton(
                text: 'View My Bookings',
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/my-bookings',
                    (route) => route.settings.name == '/home',
                  );
                },
                width: double.infinity,
              ),
              const SizedBox(height: AppTheme.spacing12),
              CustomButton(
                text: 'Back to Home',
                onPressed: () {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/home', (_) => false);
                },
                isOutlined: true,
                width: double.infinity,
              ),
              const SizedBox(height: AppTheme.spacing24),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.grey500, size: 20),
        const SizedBox(width: AppTheme.spacing12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTheme.caption),
              Text(value, style: AppTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
