// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/destination_provider.dart';
import 'package:travel_tawau/providers/category_provider.dart';
import 'package:travel_tawau/providers/auth_provider.dart';
import 'package:travel_tawau/widgets/destination_card.dart';
import 'package:travel_tawau/screens/discovery/favorites_screen.dart';
import 'package:travel_tawau/screens/booking/my_bookings_screen.dart';
import 'package:travel_tawau/screens/profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final destProvider = context.read<DestinationProvider>();
      context.read<CategoryProvider>().loadCategories();
      destProvider.loadDestinations(refresh: true).then((_) {
        // Load favorites AFTER destinations so isFavorite sync works correctly
        destProvider.loadFavorites();
      });
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Pagination is handled automatically by Firestore cache
  }

  void _handleSearch(String query) {
    if (query.isEmpty) {
      context.read<DestinationProvider>().clearFilters();
    } else {
      context.read<DestinationProvider>().searchDestinations(query);
    }
  }

  void _handleTabTap(int index) {
    if (index == 0) {
      setState(() => _currentIndex = index);
      return;
    }

    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first to access this menu.')),
      );
      Navigator.of(context).pushNamed('/login');
      return;
    }

    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    final screens = [
      _HomeBody(
        searchController: _searchController,
        scrollController: _scrollController,
        user: user,
        onSearch: _handleSearch,
      ),
      const FavoritesScreen(),
      const MyBookingsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.explore_outlined,
                  activeIcon: Icons.explore_rounded,
                  label: 'Explore',
                  isActive: _currentIndex == 0,
                  onTap: () => _handleTabTap(0),
                ),
                _NavItem(
                  icon: Icons.favorite_border_rounded,
                  activeIcon: Icons.favorite_rounded,
                  label: 'Favorites',
                  isActive: _currentIndex == 1,
                  onTap: () => _handleTabTap(1),
                ),
                _NavItem(
                  icon: Icons.calendar_today_outlined,
                  activeIcon: Icons.calendar_today_rounded,
                  label: 'Bookings',
                  isActive: _currentIndex == 2,
                  onTap: () => _handleTabTap(2),
                ),
                _NavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profile',
                  isActive: _currentIndex == 3,
                  onTap: () => _handleTabTap(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Custom nav item
// ---------------------------------------------------------------------------
class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? AppTheme.primary : AppTheme.grey500,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight:
                    isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppTheme.primary : AppTheme.grey500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Home body (Explore tab)
// ---------------------------------------------------------------------------
class _HomeBody extends StatelessWidget {
  final TextEditingController searchController;
  final ScrollController scrollController;
  final dynamic user;
  final ValueChanged<String> onSearch;

  const _HomeBody({
    required this.searchController,
    required this.scrollController,
    required this.user,
    required this.onSearch,
  });

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning ☀️';
    if (hour < 18) return 'Good Afternoon 🌤️';
    return 'Good Evening 🌙';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await context
            .read<DestinationProvider>()
            .loadDestinations(refresh: true);
      },
      child: CustomScrollView(
        controller: scrollController,
        slivers: [
          // ─── Hero App Bar ───────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0A3D62), Color(0xFF006994)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _greeting(),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.fullName?.split(' ').first ?? 'Explorer',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(
                                    Icons.notifications_outlined,
                                    color: Colors.white,
                                    size: 26),
                                onPressed: () => Navigator.of(context)
                                    .pushNamed('/notifications'),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.of(context)
                                    .pushNamed('/profile'),
                                child: CircleAvatar(
                                  radius: 20,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.2),
                                  child: Text(
                                    user?.fullName?.isNotEmpty == true
                                        ? user!.fullName[0].toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Search bar
                      Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: searchController,
                          onChanged: onSearch,
                          decoration: InputDecoration(
                            hintText: 'Search destinations in Tawau...',
                            hintStyle: TextStyle(
                                color: AppTheme.grey500, fontSize: 14),
                            prefixIcon: const Icon(Icons.search_rounded,
                                color: AppTheme.primary, size: 22),
                            suffixIcon: searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear,
                                        color: AppTheme.grey500, size: 18),
                                    onPressed: () {
                                      searchController.clear();
                                      onSearch('');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ─── Categories ──────────────────────────────────────────────
          Consumer<CategoryProvider>(
            builder: (context, categoryProvider, _) {
              if (categoryProvider.categories.isEmpty) {
                return const SliverToBoxAdapter(child: SizedBox.shrink());
              }
              return SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                      child: Text(
                        'Browse Categories',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 90,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: categoryProvider.categories.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Consumer<DestinationProvider>(
                              builder: (context, dp, _) => _CategoryChip(
                                icon: Icons.public_rounded,
                                label: 'All',
                                isSelected: dp.selectedCategoryId == null,
                                onTap: () => dp.filterByCategory(null),
                              ),
                            );
                          }
                          final cat = categoryProvider.categories[index - 1];
                          return Consumer<DestinationProvider>(
                            builder: (context, dp, _) => _CategoryChip(
                              icon: _categoryIcon(cat.categoryName),
                              label: cat.categoryName,
                              isSelected:
                                  dp.selectedCategoryId == cat.categoryId,
                              onTap: () =>
                                  dp.filterByCategory(cat.categoryId),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // ─── Section Header ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Explore Destinations',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushNamed('/search'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'See All',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Destinations Grid ────────────────────────────────────────
          Consumer<DestinationProvider>(
            builder: (context, dp, _) {
              if (dp.isLoading && dp.destinations.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (dp.destinations.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.explore_off_rounded,
                            size: 72,
                            color: AppTheme.grey300),
                        const SizedBox(height: 16),
                        const Text(
                          'No destinations found',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.grey600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Try searching or selecting a different category',
                          style: TextStyle(
                              fontSize: 13, color: AppTheme.grey500),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == dp.destinations.length) {
                        return const SizedBox(height: 24);
                      }
                      final dest = dp.destinations[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: DestinationCard(
                          destination: dest,
                          onTap: () =>
                              Navigator.of(context).pushNamed(
                            '/destination-details',
                            arguments: dest.id,
                          ),
                          onFavoriteToggle: () =>
                              dp.toggleFavorite(dest.id),
                        ),
                      );
                    },
                    childCount: dp.destinations.length + 1,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('hiking') || n.contains('trek')) return Icons.hiking_rounded;
    if (n.contains('beach') || n.contains('sea')) return Icons.beach_access_rounded;
    if (n.contains('camping')) return Icons.forest_rounded;
    if (n.contains('homestay') || n.contains('stay')) return Icons.home_rounded;
    if (n.contains('picnic') || n.contains('park')) return Icons.park_rounded;
    if (n.contains('dive') || n.contains('snorkel')) return Icons.scuba_diving_rounded;
    if (n.contains('food') || n.contains('eat')) return Icons.restaurant_rounded;
    return Icons.place_rounded;
  }
}

// ---------------------------------------------------------------------------
// Category chip
// ---------------------------------------------------------------------------
class _CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? AppTheme.primary.withValues(alpha: 0.35)
                    : Colors.black.withValues(alpha: 0.06),
                blurRadius: isSelected ? 12 : 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : AppTheme.grey600,
                size: 26,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppTheme.grey700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
