import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/models/category.dart';
import 'package:travel_tawau/providers/destination_provider.dart';
import 'package:travel_tawau/widgets/destination_card.dart';

/// Category View Screen - shows destinations filtered by category
class CategoryViewScreen extends StatefulWidget {
  final Category category;

  const CategoryViewScreen({super.key, required this.category});

  @override
  State<CategoryViewScreen> createState() => _CategoryViewScreenState();
}

class _CategoryViewScreenState extends State<CategoryViewScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<DestinationProvider>();
      provider.filterByCategory(widget.category.categoryId);
    });
  }

  void _onScroll() {
    // Pagination handled by cache
  }

  @override
  void dispose() {
    _scrollController.dispose();
    // Reset filter when leaving
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.categoryName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            context.read<DestinationProvider>().clearFilters();
            AppNav.back(context);
          },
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
                  const Icon(Icons.landscape_outlined,
                      size: 64, color: AppTheme.grey400),
                  const SizedBox(height: AppTheme.spacing16),
                  Text('No destinations in this category',
                      style: AppTheme.h3.copyWith(color: AppTheme.grey600)),
                  const SizedBox(height: AppTheme.spacing8),
                  Text('Check back later for new additions',
                      style:
                          AppTheme.bodySmall.copyWith(color: AppTheme.grey500)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              provider.filterByCategory(widget.category.categoryId);
            },
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppTheme.spacing16),
              itemCount: provider.destinations.length,
              itemBuilder: (context, index) {
                if (index >= provider.destinations.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppTheme.spacing16),
                      child: SizedBox(),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spacing12),
                  child: DestinationCard(
                    destination: provider.destinations[index],
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/destination-details',
                        arguments: provider.destinations[index],
                      );
                    },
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
