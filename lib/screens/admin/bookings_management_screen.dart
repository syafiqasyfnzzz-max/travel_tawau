import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/booking_provider.dart';
import 'package:travel_tawau/utils/formatter.dart';

/// Bookings Management Screen - Admin manages all bookings
class BookingsManagementScreen extends StatefulWidget {
  const BookingsManagementScreen({super.key});

  @override
  State<BookingsManagementScreen> createState() =>
      _BookingsManagementScreenState();
}

class _BookingsManagementScreenState extends State<BookingsManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingProvider>().loadAllBookings(); 
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
        title: const Text('Manage Bookings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.adminBack(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'Confirmed'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: Consumer<BookingProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildBookingList(provider.bookings),
              _buildBookingList(provider.getBookingsByStatus('pending')),
              _buildBookingList(provider.getBookingsByStatus('confirmed')),
              _buildBookingList(provider.getBookingsByStatus('completed')),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBookingList(List bookings) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today, size: 64, color: AppTheme.grey400),
            const SizedBox(height: AppTheme.spacing16),
            Text('No bookings',
                style: AppTheme.h3.copyWith(color: AppTheme.grey600)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<BookingProvider>().loadAllBookings(),
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return Card(
            margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          booking.destinationName,
                          style: AppTheme.bodyLarge
                              .copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor(booking.bookingStatus)
                              .withValues(alpha: 0.1),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSmall),
                        ),
                        child: Text(
                          booking.bookingStatus.toUpperCase(),
                          style: AppTheme.caption.copyWith(
                            color: _statusColor(booking.bookingStatus),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text('Ref: ${booking.bookingReference}',
                      style:
                          AppTheme.bodySmall.copyWith(color: AppTheme.grey600)),
                  Text('Date: ${Formatter.date(booking.bookingDate)}',
                      style: AppTheme.bodySmall),
                  Text('People: ${booking.numberOfPeople}',
                      style: AppTheme.bodySmall),
                  if (booking.totalPrice != null)
                    Text('Total: ${Formatter.currency(booking.totalPrice!)}',
                        style: AppTheme.bodySmall
                            .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppTheme.spacing12),

                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (booking.isPending) ...[
                        TextButton.icon(
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Confirm'),
                          style: TextButton.styleFrom(
                              foregroundColor: AppTheme.success),
                          onPressed: () async {
                            final provider = context.read<BookingProvider>();
                            final messenger = ScaffoldMessenger.of(context);
                            final result = await provider
                                .confirmBooking(booking.id);
                            if (mounted) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(result['message'] ?? 'Done'),
                                  backgroundColor: result['success'] == true
                                      ? AppTheme.success
                                      : AppTheme.error,
                                ),
                              );
                            }
                          },
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text('Cancel'),
                          style: TextButton.styleFrom(
                              foregroundColor: AppTheme.error),
                          onPressed: () async {
                            final provider = context.read<BookingProvider>();
                            final messenger = ScaffoldMessenger.of(context);
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Cancel Booking'),
                                content: const Text('Cancel this booking?'),
                                actions: [
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('No')),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Yes',
                                        style:
                                            TextStyle(color: AppTheme.error)),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true && mounted) {
                              final result = await provider
                                  .cancelBooking(booking.id);
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(result['message'] ?? 'Done'),
                                    backgroundColor: result['success'] == true
                                        ? AppTheme.success
                                        : AppTheme.error,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ],
                      if (booking.isConfirmed)
                        TextButton.icon(
                          icon: const Icon(Icons.task_alt, size: 18),
                          label: const Text('Complete'),
                          style: TextButton.styleFrom(
                              foregroundColor: AppTheme.info),
                          onPressed: () async {
                            final provider = context.read<BookingProvider>();
                            final messenger = ScaffoldMessenger.of(context);
                            final result = await provider
                                .completeBooking(booking.id);
                            if (mounted) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(result['message'] ?? 'Done'),
                                  backgroundColor: result['success'] == true
                                      ? AppTheme.success
                                      : AppTheme.error,
                                ),
                              );
                            }
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
