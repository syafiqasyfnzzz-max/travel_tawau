import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/booking_provider.dart';
import 'package:travel_tawau/utils/formatter.dart';

/// My Bookings Screen
class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingProvider>().loadMyBookings();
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
        title: const Text('My Bookings'),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.canPop(context)
              ? Navigator.pop(context)
              : Navigator.pushReplacementNamed(context, '/home'),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.grey500,
          indicatorColor: AppTheme.primary,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'Confirmed'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: Consumer<BookingProvider>(
        builder: (context, bookingProvider, _) {
          if (bookingProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildBookingList(bookingProvider.bookings),
              _buildBookingList(bookingProvider.getBookingsByStatus('pending')),
              _buildBookingList(
                  bookingProvider.getBookingsByStatus('confirmed')),
              _buildBookingList(
                  bookingProvider.getBookingsByStatus('completed')),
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
            Text('No Bookings',
                style: AppTheme.h3.copyWith(color: AppTheme.grey600)),
            const SizedBox(height: AppTheme.spacing8),
            Text('Start exploring to make your first booking!',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.grey500)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<BookingProvider>().loadMyBookings(),
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return Card(
            margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
            child: InkWell(
              onTap: () => Navigator.pushNamed(
                context,
                '/booking-details',
                arguments: booking.id,
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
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
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacing12,
                            vertical: AppTheme.spacing4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor(booking.bookingStatus)
                                .withValues(alpha: 0.1),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusCircle),
                            border: Border.all(
                                color: _statusColor(booking.bookingStatus)),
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
                    const SizedBox(height: AppTheme.spacing12),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 16, color: AppTheme.grey500),
                        const SizedBox(width: AppTheme.spacing8),
                        Text(
                          Formatter.date(booking.bookingDate),
                          style: AppTheme.bodySmall,
                        ),
                        const SizedBox(width: AppTheme.spacing16),
                        const Icon(Icons.people,
                            size: 16, color: AppTheme.grey500),
                        const SizedBox(width: AppTheme.spacing8),
                        Text(
                          '${booking.numberOfPeople} people',
                          style: AppTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacing8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '#${booking.bookingReference}',
                          style: AppTheme.caption,
                        ),
                        if (booking.totalPrice != null)
                          Text(
                            Formatter.currency(booking.totalPrice!),
                            style: AppTheme.bodyMedium.copyWith(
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
          );
        },
      ),
    );
  }
}
