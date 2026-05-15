// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/auth_provider.dart';
import 'package:travel_tawau/config/app_config.dart';
import 'package:travel_tawau/providers/booking_provider.dart';
import 'package:travel_tawau/providers/destination_provider.dart';
import 'package:travel_tawau/providers/admin_provider.dart';
import 'package:travel_tawau/providers/review_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cached_network_image/cached_network_image.dart';

/// User Profile Screen — premium design
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.showBackButton = true});
  final bool showBackButton;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user == null || !user.isAdmin) {
        context.read<BookingProvider>().loadMyBookings();
        context.read<DestinationProvider>().loadFavorites();
        context.read<ReviewProvider>().loadUserReviews(); // for review count stat
      } else {
        context.read<AdminProvider>().loadStats();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ─── Premium Header ────────────────────────────────────────
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0A3D62), Color(0xFF006994)],
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Column(
                    children: [
                      // Top bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (widget.showBackButton)
                            GestureDetector(
                              onTap: () => AppNav.back(context),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.arrow_back_ios_rounded,
                                    color: Colors.white, size: 18),
                              ),
                            )
                          else
                            const SizedBox(width: 40),
                          const Text(
                            'My Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                Navigator.pushNamed(context, '/settings'),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.settings_outlined,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Avatar
                      Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 16,
                                )
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 48,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              backgroundImage: user?.profilePicture != null
                                  ? (kIsWeb
                                      ? NetworkImage(AppConfig.imageUrl(user!.profilePicture))
                                      : CachedNetworkImageProvider(
                                          AppConfig.imageUrl(user!.profilePicture)) as ImageProvider)
                                  : null,
                              child: user?.profilePicture == null
                                  ? Text(
                                      user?.fullName.isNotEmpty == true
                                          ? user!.fullName[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: GestureDetector(
                              onTap: () => Navigator.pushNamed(
                                  context, '/edit-profile'),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.edit_rounded,
                                    size: 14, color: Color(0xFF006994)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user?.fullName ?? 'Explorer',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.email_outlined,
                              color: Colors.white70, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            user?.email ?? '',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Role badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              user?.isAdmin == true
                                  ? Icons.admin_panel_settings_rounded
                                  : Icons.person_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              user?.isAdmin == true ? 'Admin' : 'Tourist',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ─── Stats Row ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: user?.isAdmin == true
                  ? Consumer<AdminProvider>(
                      builder: (context, adminProvider, _) => _buildStats([
                        _StatData(Icons.place_rounded,
                            adminProvider.totalDestinations.toString(),
                            'Destinations'),
                        _StatData(Icons.people_rounded,
                            adminProvider.totalUsers.toString(), 'Users'),
                        _StatData(Icons.book_rounded,
                            adminProvider.totalBookings.toString(), 'Bookings'),
                      ]),
                    )
                  : Consumer3<BookingProvider, DestinationProvider, ReviewProvider>(
                      builder: (context, bookingProvider, destProvider, reviewProvider, _) =>
                          _buildStats([
                        _StatData(Icons.calendar_today_rounded,
                            bookingProvider.bookings.length.toString(),
                            'Bookings'),
                        _StatData(Icons.favorite_rounded,
                            destProvider.favoriteDestinations.length.toString(),
                            'Favorites'),
                        _StatData(Icons.star_rounded,
                            reviewProvider.userReviews
                                .where((r) => r.status == 'approved')
                                .length
                                .toString(),
                            'Reviews'),
                      ]),
                    ),
            ),

            const SizedBox(height: 20),

            // ─── Menu Sections ─────────────────────────────────────────
            if (user?.isAdmin == true) ...[
              _buildMenuSection(context, 'Admin Panel', [
                _MenuData(Icons.list_alt_rounded, 'Manage Listings',
                    '/admin/manage-listings'),
                _MenuData(Icons.rate_review_rounded, 'Review Moderation',
                    '/admin/review-moderation'),
                _MenuData(Icons.people_rounded, 'User Management',
                    '/admin/user-management'),
                _MenuData(Icons.analytics_rounded, 'Analytics',
                    '/admin/analytics'),
              ]),
            ] else ...[
              _buildMenuSection(context, 'My Activity', [
                _MenuData(Icons.calendar_month_rounded, 'My Bookings',
                    '/my-bookings'),
                _MenuData(Icons.favorite_rounded, 'My Favorites', '/favorites'),
                _MenuData(Icons.rate_review_rounded, 'My Reviews', '/my-reviews'),
              ]),
            ],

            _buildMenuSection(context, 'General', [
              _MenuData(Icons.notifications_rounded, 'Notifications',
                  '/notifications'),
              _MenuData(Icons.settings_rounded, 'Settings', '/settings'),
              _MenuData(Icons.help_rounded, 'Help & Support', null,
                  onTap: () => showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          title: const Text('Help & Support'),
                          content: const Text(
                            'For assistance, contact us:\n\nsupport@traveltawau.com\n\nWe respond within 24 hours.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      )),
              _MenuData(Icons.info_rounded, 'About TravelTawau', null,
                  onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'TravelTawau',
                        applicationVersion: '1.0.0',
                        applicationIcon: const Icon(Icons.travel_explore,
                            size: 48, color: AppTheme.primary),
                        children: const [
                          Text(
                            'Discover the beauty of Tawau — explore destinations, book tours, and share experiences.',
                          ),
                        ],
                      )),
            ]),

            const SizedBox(height: 16),

            // ─── Logout Button ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final authProvider = context.read<AuthProvider>();
                    final navigator = Navigator.of(context);
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        title: const Text('Logout'),
                        content:
                            const Text('Are you sure you want to logout?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Logout',
                                style:
                                    TextStyle(color: AppTheme.error)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && mounted) {
                      await authProvider.logout();
                      if (mounted) {
                        navigator.pushNamedAndRemoveUntil(
                            '/login', (_) => false);
                      }
                    }
                  },
                  icon: const Icon(Icons.logout_rounded,
                      color: AppTheme.error, size: 20),
                  label: const Text(
                    'Logout',
                    style: TextStyle(
                        color: AppTheme.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 15),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.error, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(List<_StatData> stats) {
    return Row(
      children: stats
          .map((s) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(s.icon,
                              color: AppTheme.primary, size: 20),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.count,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        Text(
                          s.label,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.grey600,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildMenuSection(
      BuildContext context, String title, List<_MenuData> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.grey600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: items.asMap().entries.map((entry) {
                final i = entry.key;
                final item = entry.value;
                return Column(
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.icon,
                            color: AppTheme.primary, size: 18),
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded,
                          color: AppTheme.grey400, size: 20),
                      onTap: item.onTap ??
                          (item.route != null
                              ? () =>
                                  Navigator.pushNamed(context, item.route!)
                              : null),
                    ),
                    if (i < items.length - 1)
                      Divider(
                        height: 1,
                        indent: 56,
                        color: AppTheme.grey200,
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatData {
  final IconData icon;
  final String count;
  final String label;
  const _StatData(this.icon, this.count, this.label);
}

class _MenuData {
  final IconData icon;
  final String title;
  final String? route;
  final VoidCallback? onTap;
  const _MenuData(this.icon, this.title, this.route, {this.onTap});
}
