import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/destination_provider.dart';
import 'package:travel_tawau/widgets/destination_card.dart';

/// Favorites Screen - shows user's favorite destinations
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DestinationProvider>().loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.canPop(context)
              ? Navigator.pop(context)
              : Navigator.pushReplacementNamed(context, '/home'),
        ),
      ),
      body: Consumer<DestinationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.favoriteDestinations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border,
                      size: 80, color: AppTheme.grey400),
                  const SizedBox(height: AppTheme.spacing16),
                  Text('No favorites yet',
                      style: AppTheme.h3.copyWith(color: AppTheme.grey600)),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                      'Tap the heart icon on any destination\nto add it to your favorites',
                      textAlign: TextAlign.center,
                      style:
                          AppTheme.bodySmall.copyWith(color: AppTheme.grey500)),
                  const SizedBox(height: AppTheme.spacing24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.explore),
                    label: const Text('Explore Destinations'),
                    onPressed: () {},
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadFavorites(),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              itemCount: provider.favoriteDestinations.length,
              itemBuilder: (context, index) {
                final destination = provider.favoriteDestinations[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spacing12),
                  child: Dismissible(
                    key: Key('fav_${destination.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: AppTheme.spacing20),
                      decoration: BoxDecoration(
                        color: AppTheme.error,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) async {
                      return await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Remove Favorite'),
                          content: Text(
                              'Remove ${destination.destinationName} from favorites?'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel')),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Remove',
                                  style: TextStyle(color: AppTheme.error)),
                            ),
                          ],
                        ),
                      );
                    },
                    onDismissed: (_) {
                      provider.toggleFavorite(destination.id);
                    },
                    child: DestinationCard(
                      destination: destination,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/destination-details',
                          arguments: destination.id,
                        );
                      },
                    ),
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
