import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/review_provider.dart';
import 'package:travel_tawau/widgets/review_card.dart';

/// Review Moderation Screen - Based on Image 1
class ReviewModerationScreen extends StatefulWidget {
  const ReviewModerationScreen({super.key});

  @override
  State<ReviewModerationScreen> createState() => _ReviewModerationScreenState();
}

class _ReviewModerationScreenState extends State<ReviewModerationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewProvider>().loadPendingReviews();
    });
  }

  Future<void> _approveReview(String reviewId) async {
    final result = await context.read<ReviewProvider>().approveReview(reviewId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Review approved'),
        backgroundColor: result['success'] == true
            ? AppTheme.success
            : AppTheme.error,
      ),
    );
  }

  Future<void> _deleteReview(String reviewId, {bool isSpam = false}) async {
    Map<String, dynamic> result;

    if (isSpam) {
      result = await context.read<ReviewProvider>().markAsSpam(
        reviewId,
        'Spam content detected',
      );
    } else {
      result = await context.read<ReviewProvider>().deleteReview(reviewId);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Review removed'),
        backgroundColor: result['success'] == true
            ? AppTheme.success
            : AppTheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Review Moderation'),
            Consumer<ReviewProvider>(
              builder: (context, provider, _) {
                return Text(
                  '${provider.pendingReviews.length} pending reviews',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.grey600),
                );
              },
            ),
          ],
        ),
      ),
      body: Consumer<ReviewProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.pendingReviews.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.pendingReviews.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 64,
                    color: AppTheme.success,
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'All caught up!',
                    style: AppTheme.h3.copyWith(color: AppTheme.grey600),
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    'No pending reviews to moderate',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.grey500,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadPendingReviews(),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              itemCount: provider.pendingReviews.length,
              itemBuilder: (context, index) {
                final review = provider.pendingReviews[index];
                return ReviewCard(
                  review: review,
                  showActions: true,
                  onApprove: review.isSpam
                      ? null
                      : () => _approveReview(review.id),
                  onDelete: () => _deleteReview(
                    review.id,
                    isSpam:
                        review.isSpam ||
                        review.reviewText?.toLowerCase().contains('spam') ==
                            true,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
