import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_tawau/config/app_theme.dart';

class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  List<Map<String, dynamic>> _reviews = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMyReviews();
  }

  Future<void> _loadMyReviews() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      // Try querying by user_id with orderBy
      QuerySnapshot snapshot;
      try {
        snapshot = await _db
            .collection('reviews')
            .where('user_id', isEqualTo: user.uid)
            .orderBy('created_at', descending: true)
            .get();
      } catch (_) {
        // fallback without orderBy if index not ready
        snapshot = await _db
            .collection('reviews')
            .where('user_id', isEqualTo: user.uid)
            .get();
      }

      final reviews = <Map<String, dynamic>>[];
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        String destName = data['destination_name']?.toString() ?? '';

        // If destination_name is missing, fetch it from destinations collection
        if (destName.isEmpty || destName == '-') {
          final destId = data['destination_id_str']?.toString() ?? '';
          if (destId.isNotEmpty) {
            try {
              final destDoc = await _db.collection('destinations').doc(destId).get();
              destName = destDoc.data()?['destination_name'] ?? '-';
            } catch (_) {
              destName = '-';
            }
          }
        }

        reviews.add({'id': doc.id, ...data, 'destination_name': destName});
      }

      setState(() {
        _reviews = reviews;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  String _formatDate(dynamic ts) {
    if (ts == null) return '-';
    try {
      final date = ts is Timestamp ? ts.toDate() : DateTime.parse(ts.toString());
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return '-';
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return AppTheme.success;
      case 'pending':
        return AppTheme.warning;
      case 'rejected':
      case 'spam':
        return AppTheme.error;
      default:
        return AppTheme.grey500;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reviews'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.back(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reviews.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.rate_review_outlined,
                          size: 64, color: AppTheme.grey400),
                      const SizedBox(height: 16),
                      Text(
                        'No reviews yet',
                        style:
                            AppTheme.h3.copyWith(color: AppTheme.grey600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your reviews will appear here',
                        style: AppTheme.bodyMedium
                            .copyWith(color: AppTheme.grey500),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadMyReviews,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppTheme.spacing16),
                    itemCount: _reviews.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppTheme.spacing12),
                    itemBuilder: (context, index) {
                      final review = _reviews[index];
                      final status =
                          review['status']?.toString() ?? 'pending';
                      final rating =
                          (review['rating'] ?? 0.0).toDouble();
                      final destName =
                          review['destination_name']?.toString() ?? '-';
                      final comment =
                          review['comment']?.toString() ?? '';
                      final date = _formatDate(review['created_at']);

                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        child: Padding(
                          padding:
                              const EdgeInsets.all(AppTheme.spacing16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      destName,
                                      style: AppTheme.bodyLarge.copyWith(
                                          fontWeight: FontWeight.w600),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: _statusColor(status)
                                          .withValues(alpha: 0.12),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      status.toUpperCase(),
                                      style: AppTheme.caption.copyWith(
                                        color: _statusColor(status),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              // Star rating
                              Row(
                                children: List.generate(5, (i) {
                                  return Icon(
                                    i < rating.round()
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 16,
                                    color: Colors.amber,
                                  );
                                }),
                              ),
                              if (comment.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  comment,
                                  style: AppTheme.bodySmall
                                      .copyWith(color: AppTheme.grey700),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                date,
                                style: AppTheme.caption
                                    .copyWith(color: AppTheme.grey500),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
