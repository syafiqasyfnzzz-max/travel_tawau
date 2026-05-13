import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/models/destination.dart';
import 'package:travel_tawau/providers/booking_provider.dart';
import 'package:travel_tawau/utils/formatter.dart';
import 'package:travel_tawau/widgets/custom_button.dart';

/// Booking Form Screen
class BookingFormScreen extends StatefulWidget {
  final Destination destination;

  const BookingFormScreen({super.key, required this.destination});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  DateTimeRange? _selectedDateRange;
  DateTime _selectedSingleDate = DateTime.now().add(const Duration(days: 1));
  int _quantity = 1;
  final _specialRequestsController = TextEditingController();

  bool get _isRangePicker => 
      widget.destination.categoryName.toLowerCase().contains('homestay') || 
      widget.destination.categoryName.toLowerCase().contains('camping');

  @override
  void initState() {
    super.initState();
    if (_isRangePicker) {
      _selectedDateRange = DateTimeRange(
        start: DateTime.now().add(const Duration(days: 1)),
        end: DateTime.now().add(const Duration(days: 2)),
      );
      _quantity = _selectedDateRange!.duration.inDays;
    }
  }

  @override
  void dispose() {
    _specialRequestsController.dispose();
    super.dispose();
  }

  double get _pricePerUnit => widget.destination.price ?? 0.0;
  double get _totalPrice => _pricePerUnit * _quantity;

  String _getQuantityLabel() {
    final unit = widget.destination.priceUnit?.toLowerCase() ?? '';
    if (unit.contains('night')) return 'Number of Nights';
    if (unit.contains('car')) return 'Number of Cars';
    return 'Number of People';
  }

  String _getUnitLabel() {
    final unit = widget.destination.priceUnit?.toLowerCase() ?? '';
    if (unit.contains('night')) return 'nights';
    if (unit.contains('car')) return 'cars';
    return 'people';
  }

  Future<void> _selectDate() async {
    if (_isRangePicker) {
      final picked = await showDateRangePicker(
        context: context,
        initialDateRange: _selectedDateRange,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(primary: AppTheme.primary),
            ),
            child: child!,
          );
        },
      );
      if (picked != null) {
        setState(() {
          _selectedDateRange = picked;
          _quantity = picked.duration.inDays;
          if (_quantity == 0) _quantity = 1; // Minimum 1 night
        });
      }
    } else {
      final picked = await showDatePicker(
        context: context,
        initialDate: _selectedSingleDate,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(primary: AppTheme.primary),
            ),
            child: child!,
          );
        },
      );
      if (picked != null) {
        setState(() => _selectedSingleDate = picked);
      }
    }
  }

  Future<void> _handleBooking() async {
    final bookingProvider = context.read<BookingProvider>();
    final result = await bookingProvider.createBooking(
      destinationId: widget.destination.id,
      destinationName: widget.destination.destinationName,
      destinationImage: widget.destination.images.isNotEmpty ? widget.destination.images.first : null,
      bookingDate: _isRangePicker ? _selectedDateRange!.start : _selectedSingleDate,
      numberOfPeople: _quantity,
      totalPrice: _totalPrice,
      specialRequests: _specialRequestsController.text.isNotEmpty
          ? _specialRequestsController.text
          : 'Stay: ${DateFormat('dd MMM').format(_isRangePicker ? _selectedDateRange!.start : _selectedSingleDate)} - ${DateFormat('dd MMM yyyy').format(_isRangePicker ? _selectedDateRange!.end : _selectedSingleDate)}',
    );

    if (!mounted) return;

    if (result['success'] == true) {
      Navigator.of(context).pushReplacementNamed(
        '/booking-confirmation',
        arguments: {
          'destination': widget.destination,
          'date': _isRangePicker ? _selectedDateRange!.start : _selectedSingleDate,
          'people': _quantity,
          'total': _totalPrice,
          'reference': result['message']?.toString().contains('BK') == true
              ? result['message'].toString().split('Reference: ').last
              : result['id']?.toString() ?? 'TT-XXXX',
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Booking failed'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Destination'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.back(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Destination Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusMedium),
                        color: AppTheme.grey200,
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusMedium),
                        child: const Icon(Icons.landscape,
                            color: AppTheme.grey500, size: 40),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacing16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.destination.destinationName,
                            style: AppTheme.bodyLarge
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.destination.categoryName,
                            style: AppTheme.bodySmall
                                .copyWith(color: AppTheme.grey600),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  color: AppTheme.warning, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${Formatter.rating(widget.destination.averageRating)} (${widget.destination.totalReviews} reviews)',
                                style: AppTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Date Selection
            Text(_isRangePicker ? 'Select Dates (Check-in & Check-out)' : 'Select Date',
                style:
                    AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppTheme.spacing8),
            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              child: Container(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.grey300),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: AppTheme.primary),
                    const SizedBox(width: AppTheme.spacing12),
                    Expanded(
                      child: Text(
                        _isRangePicker 
                            ? '${DateFormat('MMM dd').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}'
                            : DateFormat('EEEE, MMM dd, yyyy').format(_selectedSingleDate),
                        style: AppTheme.bodyMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppTheme.grey500),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Quantity Selection (Only for non-range pickers, for range pickers it's auto-calculated)
            if (!_isRangePicker) ...[
              Text(_getQuantityLabel(),
                  style:
                      AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: AppTheme.spacing8),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.grey300),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.people, color: AppTheme.primary),
                    const SizedBox(width: AppTheme.spacing12),
                    Text('$_quantity ${_getUnitLabel()}', style: AppTheme.bodyMedium),
                    const Spacer(),
                    IconButton(
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                      color: AppTheme.primary,
                    ),
                    Text('$_quantity',
                        style: AppTheme.h3.copyWith(color: AppTheme.primary)),
                    IconButton(
                      onPressed: _quantity < 20
                          ? () => setState(() => _quantity++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppTheme.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacing24),
            ] else ...[
              // Info for Range Picker
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing12),
                decoration: BoxDecoration(
                  color: AppTheme.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppTheme.info, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Duration: $_quantity nights selected',
                      style: AppTheme.bodyMedium.copyWith(color: AppTheme.info, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacing24),
            ],

            // Special Requests
            Text('Special Requests (Optional)',
                style:
                    AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppTheme.spacing8),
            TextFormField(
              controller: _specialRequestsController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Any special requirements or notes...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: AppTheme.spacing32),

            // Price Summary
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Price ${widget.destination.priceUnit ?? "per person"}', style: AppTheme.bodyMedium),
                      Text(Formatter.currency(_pricePerUnit),
                          style: AppTheme.bodyMedium),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('x $_quantity ${_getUnitLabel()}',
                          style: AppTheme.bodyMedium),
                      Text(Formatter.currency(_totalPrice),
                          style: AppTheme.bodyMedium),
                    ],
                  ),
                  const Divider(height: AppTheme.spacing24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total',
                          style: AppTheme.bodyLarge
                              .copyWith(fontWeight: FontWeight.bold)),
                      Text(
                        Formatter.currency(_totalPrice),
                        style: AppTheme.h3.copyWith(color: AppTheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),

            // Book Button
            Consumer<BookingProvider>(
              builder: (context, bookingProvider, _) {
                return CustomButton(
                  text: 'Confirm Booking - ${Formatter.currency(_totalPrice)}',
                  onPressed: _handleBooking,
                  isLoading: bookingProvider.isLoading,
                  width: double.infinity,
                );
              },
            ),
            const SizedBox(height: AppTheme.spacing24),
          ],
        ),
      ),
    );
  }
}
