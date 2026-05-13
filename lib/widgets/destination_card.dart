import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:travel_tawau/widgets/app_network_image.dart';
import 'package:travel_tawau/models/destination.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/config/app_config.dart';
import 'package:travel_tawau/widgets/difficulty_badge.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

/// Full-image destination card — premium Airbnb style
class DestinationCard extends StatelessWidget {
  final Destination destination;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteToggle;

  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          child: Stack(
            children: [
              // Full-size background image
              AppNetworkImage(
                imageUrl: destination.heroImage,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),

              // Gradient overlay (bottom-heavy)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.35, 1.0],
                      colors: [
                        Colors.black.withValues(alpha: 0.05),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.75),
                      ],
                    ),
                  ),
                ),
              ),

              // Top badges — only show difficulty for Hiking Trails
              if (destination.categoryName.toLowerCase().contains('hiking'))
                Positioned(
                  top: 12,
                  left: 12,
                  child: DifficultyBadge(difficulty: destination.difficultyLevel),
                ),
              if (onFavoriteToggle != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        destination.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: destination.isFavorite
                            ? const Color(0xFFFF4D8F)
                            : Colors.white,
                        size: 20,
                      ),
                      onPressed: onFavoriteToggle,
                    ),
                  ),
                ),

              // Verified badge
              if (destination.isVerified)
                Positioned(
                  top: 12,
                  right: onFavoriteToggle != null ? 56 : 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_rounded,
                            size: 12, color: Colors.white),
                        SizedBox(width: 3),
                        Text('Verified',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),

              // Bottom info overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Category & Price pills
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              destination.categoryName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (destination.price != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.success.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'RM${destination.price} ${destination.priceUnit ?? ""}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Destination name
                      Text(
                        destination.destinationName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 8,
                            )
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),

                      // Rating + stats row
                      Row(
                        children: [
                          RatingBarIndicator(
                            rating: destination.averageRating,
                            itemBuilder: (context, index) => const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFFD700)),
                            itemCount: 5,
                            itemSize: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${destination.averageRating.toStringAsFixed(1)} (${destination.totalReviews})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          if (destination.duration != null)
                            Row(
                              children: [
                                const Icon(Icons.schedule_rounded,
                                    color: Colors.white70, size: 14),
                                const SizedBox(width: 3),
                                Text(
                                  destination.duration!,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
