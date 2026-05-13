import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/booking_provider.dart';
import 'package:travel_tawau/utils/formatter.dart';
import 'package:travel_tawau/widgets/custom_button.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Booking Details Screen
class BookingDetailsScreen extends StatefulWidget {
  final String bookingId;

  const BookingDetailsScreen({super.key, required this.bookingId});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingProvider>().loadBookingById(widget.bookingId);
    });
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warning;
      case 'confirmed':
        return AppTheme.success;
      case 'cancelled':
        return AppTheme.error;
      case 'completed':
        return AppTheme.info;
      default:
        return AppTheme.grey500;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.back(context),
        ),
      ),
      body: Consumer<BookingProvider>(
        builder: (context, bookingProvider, _) {
          if (bookingProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final booking = bookingProvider.selectedBooking;
          if (booking == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: AppTheme.grey400),
                  const SizedBox(height: AppTheme.spacing16),
                  Text('Booking not found',
                      style: AppTheme.h3.copyWith(color: AppTheme.grey600)),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Column(
              children: [
                // Status Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppTheme.spacing20),
                  decoration: BoxDecoration(
                    color: _statusColor(booking.bookingStatus)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    border: Border.all(
                        color: _statusColor(booking.bookingStatus)
                            .withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        booking.isConfirmed
                            ? Icons.check_circle
                            : booking.isCancelled
                                ? Icons.cancel
                                : booking.isCompleted
                                    ? Icons.task_alt
                                    : Icons.pending,
                        size: 48,
                        color: _statusColor(booking.bookingStatus),
                      ),
                      const SizedBox(height: AppTheme.spacing8),
                      Text(
                        booking.bookingStatus.toUpperCase(),
                        style: AppTheme.h3.copyWith(
                          color: _statusColor(booking.bookingStatus),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacing16),

                // QR Code
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacing20),
                    child: Column(
                      children: [
                        QrImageView(
                          data: booking.bookingReference,
                          version: QrVersions.auto,
                          size: 150,
                          backgroundColor: Colors.white,
                        ),
                        const SizedBox(height: AppTheme.spacing8),
                        Text('Ref: ${booking.bookingReference}',
                            style: AppTheme.bodyMedium
                                .copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacing16),

                // Booking Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacing16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Booking Information',
                            style: AppTheme.bodyLarge
                                .copyWith(fontWeight: FontWeight.w600)),
                        const Divider(height: AppTheme.spacing24),
                        _InfoRow('Destination', booking.destinationName),
                        _InfoRow('Date', Formatter.date(booking.bookingDate)),
                        _InfoRow('People', '${booking.numberOfPeople} People'),
                        if (booking.totalPrice != null)
                          _InfoRow(
                              'Total', Formatter.currency(booking.totalPrice!)),
                        _InfoRow(
                            'Booked on', Formatter.date(booking.createdAt)),
                        if (booking.specialRequests != null &&
                            booking.specialRequests!.isNotEmpty)
                          _InfoRow(
                              'Special Requests', booking.specialRequests!),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacing24),

                // Actions
                if (booking.isPending) ...[
                  CustomButton(
                    text: 'Cancel Booking',
                    onPressed: () async {
                      final provider = context.read<BookingProvider>();
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Cancel Booking'),
                          content: const Text(
                              'Are you sure you want to cancel this booking?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('No'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Yes, Cancel',
                                  style: TextStyle(color: AppTheme.error)),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true && mounted) {
                        final result =
                            await provider.cancelBooking(booking.id);
                        if (mounted) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(result['message'] ?? 'Done'),
                              backgroundColor: result['success'] == true
                                  ? AppTheme.success
                                  : AppTheme.error,
                            ),
                          );
                          if (result['success'] == true) {
                            navigator.pop();
                          }
                        }
                      }
                    },
                    color: AppTheme.error,
                    width: double.infinity,
                  ),
                ],
                const SizedBox(height: AppTheme.spacing24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: AppTheme.bodySmall.copyWith(color: AppTheme.grey600)),
          ),
          Expanded(
            child: Text(value,
                style:
                    AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
