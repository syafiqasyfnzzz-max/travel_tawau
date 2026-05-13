import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/destination_provider.dart';
import 'package:travel_tawau/providers/category_provider.dart';
import 'package:travel_tawau/widgets/destination_card.dart';

/// Search Results Screen with filters
class SearchResultsScreen extends StatefulWidget {
  final String? initialQuery;

  const SearchResultsScreen({super.key, this.initialQuery});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedDifficulty;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery ?? '';
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
      if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
        context
            .read<DestinationProvider>()
            .searchDestinations(widget.initialQuery!);
      }
    });
  }

  void _onScroll() {
    // Pagination handled by cache
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      context.read<DestinationProvider>().searchDestinations(query);
    }
  }

  void _applyFilters() {
    final provider = context.read<DestinationProvider>();
    if (_selectedCategoryId != null) {
      provider.filterByCategory(_selectedCategoryId);
    }
    if (_selectedDifficulty != null) {
      provider.filterByDifficulty(_selectedDifficulty);
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedDifficulty = null;
      _selectedCategoryId = null;
    });
    context.read<DestinationProvider>().clearFilters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.back(context),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: TextField(
              controller: _searchController,
              onSubmitted: (_) => _performSearch(),
              decoration: InputDecoration(
                hintText: 'Search destinations...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _clearFilters();
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.tune),
                      onPressed: _showFilterSheet,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Active filters
          if (_selectedCategoryId != null || _selectedDifficulty != null)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
              child: Row(
                children: [
                  if (_selectedDifficulty != null)
                    Padding(
                      padding: const EdgeInsets.only(right: AppTheme.spacing8),
                      child: Chip(
                        label: Text(_selectedDifficulty!),
                        onDeleted: () {
                          setState(() => _selectedDifficulty = null);
                          context
                              .read<DestinationProvider>()
                              .filterByDifficulty(null);
                        },
                      ),
                    ),
                  if (_selectedCategoryId != null)
                    Consumer<CategoryProvider>(
                      builder: (context, catProv, _) {
                        final cat =
                            catProv.getCategoryById(_selectedCategoryId!);
                        return Chip(
                          label: Text(cat?.categoryName ?? 'Category'),
                          onDeleted: () {
                            setState(() => _selectedCategoryId = null);
                            context
                                .read<DestinationProvider>()
                                .filterByCategory(null);
                          },
                        );
                      },
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Clear All'),
                  ),
                ],
              ),
            ),

          // Results
          Expanded(
            child: Consumer<DestinationProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.destinations.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.destinations.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off,
                            size: 64, color: AppTheme.grey400),
                        const SizedBox(height: AppTheme.spacing16),
                        Text('No destinations found',
                            style:
                                AppTheme.h3.copyWith(color: AppTheme.grey600)),
                        const SizedBox(height: AppTheme.spacing8),
                        Text('Try different keywords or filters',
                            style: AppTheme.bodySmall
                                .copyWith(color: AppTheme.grey500)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacing16),
                  itemCount: provider.destinations.length,
                  itemBuilder: (context, index) {
                    if (index >= provider.destinations.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppTheme.spacing16),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppTheme.spacing12),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppTheme.radiusLarge)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(AppTheme.spacing20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Filters', style: AppTheme.h2),
                  const SizedBox(height: AppTheme.spacing20),
                  Text('Difficulty',
                      style: AppTheme.bodyLarge
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppTheme.spacing8),
                  Wrap(
                    spacing: AppTheme.spacing8,
                    children: ['Easy', 'Medium', 'Hard'].map((d) {
                      return ChoiceChip(
                        label: Text(d),
                        selected: _selectedDifficulty == d,
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedDifficulty = selected ? d : null;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Text('Category',
                      style: AppTheme.bodyLarge
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppTheme.spacing8),
                  Consumer<CategoryProvider>(
                    builder: (context, catProv, _) {
                      return Wrap(
                        spacing: AppTheme.spacing8,
                        runSpacing: AppTheme.spacing4,
                        children: catProv.categories.map((cat) {
                          return ChoiceChip(
                            label: Text(cat.categoryName),
                            selected: _selectedCategoryId == cat.categoryId,
                            onSelected: (selected) {
                              setModalState(() {
                                _selectedCategoryId =
                                    selected ? cat.categoryId : null;
                              });
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: AppTheme.spacing24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              _selectedDifficulty = null;
                              _selectedCategoryId = null;
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacing12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            setState(() {});
                            _applyFilters();
                          },
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
