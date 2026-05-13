import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/review_provider.dart';
import 'package:travel_tawau/widgets/review_card.dart';

/// All Reviews Screen - shows all reviews for a destination
class AllReviewsScreen extends StatefulWidget {
  final String destinationId;
  final String destinationName;

  const AllReviewsScreen({
    super.key,
    required this.destinationId,
    required this.destinationName,
  });

  @override
  State<AllReviewsScreen> createState() => _AllReviewsScreenState();
}

class _AllReviewsScreenState extends State<AllReviewsScreen> {
  String _sortBy = 'newest';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewProvider>().loadReviews(widget.destinationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reviews - ${widget.destinationName}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.back(context),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'newest',
                child: Row(
                  children: [
                    if (_sortBy == 'newest') const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Newest First'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'oldest',
                child: Row(
                  children: [
                    if (_sortBy == 'oldest') const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Oldest First'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'highest',
                child: Row(
                  children: [
                    if (_sortBy == 'highest') const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Highest Rating'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'lowest',
                child: Row(
                  children: [
                    if (_sortBy == 'lowest') const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Lowest Rating'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<ReviewProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.reviews.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.rate_review_outlined,
                      size: 64, color: AppTheme.grey400),
                  const SizedBox(height: AppTheme.spacing16),
                  Text('No reviews yet',
                      style: AppTheme.h3.copyWith(color: AppTheme.grey600)),
                  const SizedBox(height: AppTheme.spacing8),
                  Text('Be the first to review this destination!',
                      style:
                          AppTheme.bodySmall.copyWith(color: AppTheme.grey500)),
                ],
              ),
            );
          }

          // Sort reviews
          final reviews = List.of(provider.reviews);
          switch (_sortBy) {
            case 'oldest':
              reviews.sort((a, b) => a.createdAt.compareTo(b.createdAt));
              break;
            case 'highest':
              reviews.sort((a, b) => b.rating.compareTo(a.rating));
              break;
            case 'lowest':
              reviews.sort((a, b) => a.rating.compareTo(b.rating));
              break;
            case 'newest':
            default:
              reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
              break;
          }

          // Calculate stats
          final avgRating =
              reviews.fold<double>(0, (sum, r) => sum + r.rating) /
                  reviews.length;
          final ratingCounts = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
          for (final r in reviews) {
            final ratingInt = r.rating.round();
            ratingCounts[ratingInt] = (ratingCounts[ratingInt] ?? 0) + 1;
          }

          return ListView(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            children: [
              // Rating summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacing16),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Text(
                            avgRating.toStringAsFixed(1),
                            style: AppTheme.h1.copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: List.generate(5, (i) {
                              return Icon(
                                i < avgRating.round()
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.amber,
                                size: 16,
                              );
                            }),
                          ),
                          const SizedBox(height: AppTheme.spacing4),
                          Text('${reviews.length} reviews',
                              style: AppTheme.bodySmall
                                  .copyWith(color: AppTheme.grey500)),
                        ],
                      ),
                      const SizedBox(width: AppTheme.spacing20),
                      Expanded(
                        child: Column(
                          children: List.generate(5, (i) {
                            final star = 5 - i;
                            final count = ratingCounts[star] ?? 0;
                            final pct = reviews.isNotEmpty
                                ? count / reviews.length
                                : 0.0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: Row(
                                children: [
                                  Text('$star', style: AppTheme.bodySmall),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.star,
                                      size: 12, color: Colors.amber),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value: pct,
                                      backgroundColor: AppTheme.grey200,
                                      color: Colors.amber,
                                      minHeight: 6,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 24,
                                    child: Text('$count',
                                        style: AppTheme.caption,
                                        textAlign: TextAlign.end),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacing16),

              // Review list
              ...reviews.map((review) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spacing12),
                    child: ReviewCard(review: review),
                  )),
            ],
          );
        },
      ),
    );
  }
}
