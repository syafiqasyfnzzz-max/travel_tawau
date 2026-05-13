import 'package:flutter/material.dart';
import 'package:travel_tawau/models/review.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/utils/formatter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:travel_tawau/config/app_config.dart';
import 'package:travel_tawau/widgets/app_network_image.dart';

class ReviewCard extends StatelessWidget {
  final Review review;
  final bool showActions;
  final VoidCallback? onApprove;
  final VoidCallback? onDelete;

  const ReviewCard({
    super.key,
    required this.review,
    this.showActions = false,
    this.onApprove,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primary,
                  backgroundImage: review.userProfilePicture != null
                      ? (kIsWeb
                          ? NetworkImage(AppConfig.imageUrl(review.userProfilePicture))
                          : CachedNetworkImageProvider(
                              AppConfig.imageUrl(review.userProfilePicture),
                            ) as ImageProvider)
                      : null,
                  child: review.userProfilePicture == null
                      ? Text(
                          review.userName[0].toUpperCase(),
                          style: AppTheme.bodyLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: AppTheme.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.userName,
                        style: AppTheme.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        Formatter.relativeTime(review.createdAt),
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.grey600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (review.isSpam)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing8,
                      vertical: AppTheme.spacing4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                      border: Border.all(color: AppTheme.error),
                    ),
                    child: Text(
                      'SPAM',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppTheme.spacing12),
            RatingBarIndicator(
              rating: review.rating.toDouble(),
              itemBuilder: (context, index) =>
                  const Icon(Icons.star, color: AppTheme.warning),
              itemCount: 5,
              itemSize: 20,
            ),
            if (review.reviewText != null && review.reviewText!.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spacing12),
              Text(
                review.reviewText!,
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.grey700),
              ),
            ],
            if (review.images.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spacing12),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: review.images.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: AppTheme.spacing8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusSmall,
                        ),
                        child: AppNetworkImage(
                          imageUrl: review.images[index],
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            if (showActions) ...[
              const SizedBox(height: AppTheme.spacing16),
              Row(
                children: [
                  if (onApprove != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onApprove,
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: const Text('Approve'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.success,
                        ),
                      ),
                    ),
                  if (onApprove != null && onDelete != null)
                    const SizedBox(width: AppTheme.spacing12),
                  if (onDelete != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete, size: 18),
                        label: const Text('Delete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
