import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/destination_provider.dart';

/// Manage Listings Screen - Based on Image 3
class ManageListingsScreen extends StatefulWidget {
  const ManageListingsScreen({super.key});

  @override
  State<ManageListingsScreen> createState() => _ManageListingsScreenState();
}

class _ManageListingsScreenState extends State<ManageListingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DestinationProvider>().loadDestinations(refresh: true);
    });
  }

  Future<void> _deleteDestination(String destinationId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Destination'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final result = await context.read<DestinationProvider>().deleteDestination(
          destinationId,
        );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Operation completed'),
        backgroundColor:
            result['success'] == true ? AppTheme.success : AppTheme.error,
      ),
    );

    if (result['success'] == true) {
      context.read<DestinationProvider>().loadDestinations(refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Manage Listings'),
            Consumer<DestinationProvider>(
              builder: (context, provider, _) {
                return Text(
                  '${provider.destinations.length} destinations',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.grey600),
                );
              },
            ),
          ],
        ),
      ),
      body: Consumer<DestinationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.destinations.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.destinations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_off,
                    size: 64,
                    color: AppTheme.grey400,
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'No destinations yet',
                    style: AppTheme.h3.copyWith(color: AppTheme.grey600),
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    'Tap the + button to add one',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.grey500,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadDestinations(refresh: true),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              itemCount: provider.destinations.length,
              itemBuilder: (context, index) {
                final destination = provider.destinations[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spacing16),
                  child: Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusSmall,
                              ),
                            ),
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            destination.destinationName,
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                destination.categoryName.toLowerCase().contains('hiking')
                                    ? '${destination.categoryName} • ${destination.difficultyLevel}'
                                    : destination.categoryName,
                                style: AppTheme.bodySmall,
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    size: 14,
                                    color: AppTheme.warning,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${destination.averageRating.toStringAsFixed(1)} (${destination.totalReviews})',
                                    style: AppTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.all(AppTheme.spacing12),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).pushNamed(
                                      '/admin/edit-listing',
                                      arguments: destination,
                                    );
                                  },
                                  icon: const Icon(Icons.edit, size: 18),
                                  label: const Text('Edit'),
                                ),
                              ),
                              const SizedBox(width: AppTheme.spacing12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _deleteDestination(
                                    destination.id,
                                    destination.destinationName,
                                  ),
                                  icon: const Icon(Icons.delete, size: 18),
                                  label: const Text('Delete'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed('/admin/add-listing');
        },
        icon: const Icon(Icons.add),
        label: const Text('Add New Destination'),
        backgroundColor: AppTheme.primary,
      ),
    );
  }
}
