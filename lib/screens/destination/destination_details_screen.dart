import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/destination_provider.dart';
import 'package:travel_tawau/providers/review_provider.dart';
import 'package:travel_tawau/providers/auth_provider.dart';
import 'package:travel_tawau/widgets/difficulty_badge.dart';
import 'package:travel_tawau/widgets/review_card.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:travel_tawau/config/app_config.dart';
import 'package:travel_tawau/widgets/app_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Destination Details Screen - Based on Image 6
class DestinationDetailsScreen extends StatefulWidget {
  final String destinationId;

  const DestinationDetailsScreen({super.key, required this.destinationId});

  @override
  State<DestinationDetailsScreen> createState() =>
      _DestinationDetailsScreenState();
}

class _DestinationDetailsScreenState extends State<DestinationDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DestinationProvider>().loadDestinationById(
            widget.destinationId,
          );
      context.read<ReviewProvider>().loadReviews(widget.destinationId);
    });
  }

  Future<void> _openWhatsApp(String phoneNumber) async {
    final waUrl = Uri.parse('https://wa.me/$phoneNumber');
    if (await canLaunchUrl(waUrl)) {
      await launchUrl(waUrl, mode: LaunchMode.externalApplication);
    } else {
      // WhatsApp not installed — open in browser as fallback
      final browserUrl = Uri.parse(
          'https://wa.me/$phoneNumber?text=Hello%2C%20I%27m%20interested%20in%20booking');
      await launchUrl(browserUrl, mode: LaunchMode.platformDefault);
    }
  }

  Future<void> _openMap(String? mapsUrl) async {
    if (mapsUrl == null || mapsUrl.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Google Maps link is not available for this destination.'),
        ),
      );
      return;
    }

    final Uri url = Uri.parse(mapsUrl.trim());

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open Google Maps.'),
        ),
      );
    }
  }

  void _shareDestination(String name) {
    Share.share('Check out $name on TravelTawau!');
  }

  void _showReviewDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          _WriteReviewSheet(destinationId: widget.destinationId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<DestinationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedDestination == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final destination = provider.selectedDestination;
          if (destination == null) {
            return const Center(child: Text('Destination not found'));
          }

          return CustomScrollView(
            slivers: [
              // Image Gallery
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusCircle,
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: AppTheme.grey900,
                    ),
                  ),
                  onPressed: () => AppNav.back(context),
                ),
                actions: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusCircle,
                        ),
                      ),
                      child: const Icon(Icons.share, color: AppTheme.grey900),
                    ),
                    onPressed: () =>
                        _shareDestination(destination.destinationName),
                  ),
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusCircle,
                        ),
                      ),
                      child: Icon(
                        destination.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: destination.isFavorite
                            ? AppTheme.error
                            : AppTheme.grey900,
                      ),
                    ),
                    onPressed: () {
                      provider.toggleFavorite(destination.id);
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: destination.images.isNotEmpty
                      ? CarouselSlider(
                          options: CarouselOptions(
                            height: 300,
                            viewportFraction: 1.0,
                            enableInfiniteScroll: false,
                          ),
                          items: destination.images.map((img) {
                            return AppNetworkImage(
                              imageUrl: img,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            );
                          }).toList(),
                        )
                      : Container(
                          color: AppTheme.grey200,
                          child: const Icon(Icons.image, size: 64),
                        ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppTheme.radiusXLarge),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacing24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name & Category
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppTheme.spacing12),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusMedium,
                                ),
                              ),
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    destination.categoryName,
                                    style: AppTheme.bodySmall.copyWith(
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    destination.destinationName,
                                    style: AppTheme.h2,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacing16),

                        // Status Badges
                        Row(
                          children: [
                            if (destination.isVerified)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spacing12,
                                  vertical: AppTheme.spacing4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.success.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusSmall,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.verified,
                                      size: 16,
                                      color: AppTheme.success,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Verified',
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.success,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(width: AppTheme.spacing8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spacing12,
                                vertical: AppTheme.spacing4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusSmall,
                                ),
                              ),
                              child: Text(
                                destination.status,
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing8),
                            if (destination.categoryName.toLowerCase().contains('hiking'))
                              DifficultyBadge(
                                difficulty: destination.difficultyLevel,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacing24),

                        // Info Cards
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (destination.price != null) ...[
                                _InfoCard(
                                  icon: Icons.payments_outlined,
                                  label: 'Price',
                                  value: 'RM${destination.price} ${destination.priceUnit ?? ""}',
                                  color: AppTheme.success,
                                ),
                                const SizedBox(width: AppTheme.spacing12),
                              ],
                              if (destination.distance != null) ...[
                                _InfoCard(
                                  icon: Icons.straighten,
                                  label: 'Distance',
                                  value: destination.distance!,
                                  color: AppTheme.primary,
                                ),
                                const SizedBox(width: AppTheme.spacing12),
                              ],
                              if (destination.duration != null)
                                _InfoCard(
                                  icon: Icons.schedule,
                                  label: 'Duration',
                                  value: destination.duration!,
                                  color: AppTheme.secondary,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacing24),

                        // Explore on Map
                        OutlinedButton.icon(
                          onPressed: () => _openMap(destination.mapsUrl),
                          icon: const Icon(Icons.map_rounded),
                          label: const Text('Explore on Map'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primary,
                            side: const BorderSide(color: AppTheme.primary),
                            minimumSize: const Size(double.infinity, 56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacing24),

                        // About Section
                        Text('About This Place', style: AppTheme.h3),
                        const SizedBox(height: AppTheme.spacing12),
                        Text(
                          destination.description,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.grey700,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacing24),

                        // WhatsApp Contact
                        if (destination.whatsappContact != null) ...[
                          ElevatedButton.icon(
                            onPressed: () =>
                                _openWhatsApp(destination.whatsappContact!),
                            icon: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                FontAwesomeIcons.whatsapp,
                                color: Color(0xFF25D366),
                                size: 18,
                              ),
                            ),
                            label: const Text('Contact via WhatsApp'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                              ),
                              elevation: 4,
                              shadowColor: const Color(0xFF25D366).withValues(alpha: 0.4),
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacing16),
                        ],

                        // Book Button
                        ElevatedButton.icon(
                          onPressed: () {
                            final authProvider = context.read<AuthProvider>();
                            if (!authProvider.isAuthenticated) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please login first to make a booking.')),
                              );
                              Navigator.of(context).pushNamed('/login');
                              return;
                            }

                            Navigator.of(context).pushNamed(
                              '/booking-form',
                              arguments: destination,
                            );
                          },
                          icon: const Icon(Icons.calendar_today),
                          label: const Text('Book Now'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 56),
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                            ),
                            elevation: 8,
                            shadowColor: AppTheme.primary.withValues(alpha: 0.4),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacing24),

                        // Reviews Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Reviews & Ratings', style: AppTheme.h3),
                            TextButton(
                              onPressed: _showReviewDialog,
                              child: const Text('Write Review'),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacing12),

                        // Rating Summary
                        Row(
                          children: [
                            Text(
                              destination.averageRating.toStringAsFixed(1),
                              style: AppTheme.h1.copyWith(
                                color: AppTheme.warning,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RatingBarIndicator(
                                  rating: destination.averageRating,
                                  itemBuilder: (context, index) => const Icon(
                                    Icons.star,
                                    color: AppTheme.warning,
                                  ),
                                  itemCount: 5,
                                  itemSize: 20,
                                ),
                                Text(
                                  '${destination.totalReviews} reviews',
                                  style: AppTheme.bodySmall.copyWith(
                                    color: AppTheme.grey600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacing24),

                        // Reviews List
                        Consumer<ReviewProvider>(
                          builder: (context, reviewProvider, _) {
                            if (reviewProvider.reviews.isEmpty) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(AppTheme.spacing24),
                                  child: Text('No reviews yet'),
                                ),
                              );
                            }

                            return Column(
                              children: reviewProvider.reviews
                                  .map((review) => ReviewCard(review: review))
                                  .toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: AppTheme.spacing8),
          Text(label, style: AppTheme.bodySmall.copyWith(color: color)),
          Text(
            value,
            style: AppTheme.bodyLarge.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _WriteReviewSheet extends StatefulWidget {
  final String destinationId;

  const _WriteReviewSheet({required this.destinationId});

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  final _reviewController = TextEditingController();
  double _rating = 0;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a rating')));
      return;
    }

    final result = await context.read<ReviewProvider>().createReview(
          destinationId: widget.destinationId,
          rating: _rating,
          reviewText: _reviewController.text.trim(),
        );

    if (!mounted) return;

    AppNav.back(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Review submitted'),
        backgroundColor:
            result['success'] == true ? AppTheme.success : AppTheme.error,
      ),
    );

    if (result['success'] == true) {
      context.read<ReviewProvider>().loadReviews(widget.destinationId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusXLarge),
        ),
      ),
      padding: EdgeInsets.only(
        top: AppTheme.spacing24,
        left: AppTheme.spacing24,
        right: AppTheme.spacing24,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppTheme.spacing24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Share Your Experience', style: AppTheme.h3),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => AppNav.back(context),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            'Help others discover amazing places!',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.grey600),
          ),
          const SizedBox(height: AppTheme.spacing24),
          Text('Rate your experience', style: AppTheme.bodyMedium),
          const SizedBox(height: AppTheme.spacing12),
          RatingBar.builder(
            initialRating: 0,
            minRating: 1,
            allowHalfRating: false,
            itemCount: 5,
            itemSize: 40,
            itemBuilder: (context, _) =>
                const Icon(Icons.star, color: AppTheme.warning),
            onRatingUpdate: (rating) {
              setState(() {
                _rating = rating;
              });
            },
          ),
          const SizedBox(height: AppTheme.spacing24),
          TextField(
            controller: _reviewController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Write your review',
              hintText:
                  'Tell us about your experience... What did you love? Any tips for future visitors?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppTheme.spacing24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitReview,
              child: const Text('Submit Review'),
            ),
          ),
        ],
      ),
    );
  }
}
