import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/admin_provider.dart';
import 'package:travel_tawau/screens/admin/manage_listings_screen.dart';
import 'package:travel_tawau/screens/admin/bookings_management_screen.dart';
import 'package:travel_tawau/screens/profile/profile_screen.dart';

/// Admin Shell - analogous to HomeScreen for regular users.
/// Provides a BottomNavigationBar with four tabs:
///   0 Dashboard  1 Listings  2 Bookings  3 Profile
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().loadStats();
    });
  }

  final List<Widget> _tabs = const [
    _DashboardTab(),
    ManageListingsScreen(),
    BookingsManagementScreen(),
    ProfileScreen(showBackButton: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.grey400,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'Listings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            activeIcon: Icon(Icons.book),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dashboard Tab - shows real stats from AdminProvider
// ---------------------------------------------------------------------------
class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Consumer<AdminProvider>(
        builder: (context, admin, _) {
          return RefreshIndicator(
            onRefresh: admin.loadStats,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Admin Dashboard', style: AppTheme.h1),
                          Text(
                            'Tourism Tawau Management',
                            style: AppTheme.bodyMedium
                                .copyWith(color: AppTheme.grey600),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spacing12),
                        decoration: BoxDecoration(
                          color: AppTheme.secondary.withValues(alpha: 0.1),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusCircle),
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings,
                          color: AppTheme.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacing24),

                  // Loading / error states
                  if (admin.isLoading)
                    const Center(
                      child: Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: AppTheme.spacing32),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (admin.error != null)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: AppTheme.spacing32),
                        child: Column(
                          children: [
                            Text(
                              'Could not load stats',
                              style: AppTheme.bodyMedium
                                  .copyWith(color: AppTheme.error),
                            ),
                            const SizedBox(height: AppTheme.spacing8),
                            ElevatedButton(
                              onPressed: admin.loadStats,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    // Row 1 metrics
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.place,
                            value: '${admin.totalDestinations}',
                            label: 'Destinations',
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing12),
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.people,
                            value: '${admin.totalUsers}',
                            label: 'Users',
                            color: AppTheme.success,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing12),
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.pending,
                            value: '${admin.pendingBookings}',
                            label: 'Pending',
                            color: AppTheme.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    // Row 2 metrics
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.book,
                            value: '${admin.totalBookings}',
                            label: 'Bookings',
                            color: AppTheme.secondary,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing12),
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.star,
                            value: '${admin.totalReviews}',
                            label: 'Reviews',
                            color: AppTheme.warning,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing12),
                        Expanded(
                          child: _MetricCard(
                            icon: Icons.attach_money,
                            value: 'RM${admin.totalRevenue.toStringAsFixed(0)}',
                            label: 'Revenue',
                            color: AppTheme.success,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacing32),

                    // Weekly chart
                    _WeeklyChart(weeklyData: admin.weeklyBookings),
                    const SizedBox(height: AppTheme.spacing32),

                    // Quick actions
                    Text('Quick Actions', style: AppTheme.h3),
                    const SizedBox(height: AppTheme.spacing16),
                    _QuickActionCard(
                      icon: Icons.list_alt,
                      title: 'Manage Listings',
                      subtitle: 'Add, edit, or remove destinations',
                      iconColor: AppTheme.primary,
                      onTap: () => Navigator.of(context)
                          .pushNamed('/admin/manage-listings'),
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    _QuickActionCard(
                      icon: Icons.rate_review,
                      title: 'Review Moderation',
                      subtitle: 'Approve or remove user reviews',
                      iconColor: AppTheme.warning,
                      badge: admin.pendingReviews > 0
                          ? admin.pendingReviews
                          : null,
                      onTap: () => Navigator.of(context)
                          .pushNamed('/admin/review-moderation'),
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    _QuickActionCard(
                      icon: Icons.people,
                      title: 'User Management',
                      subtitle: 'View and manage user accounts',
                      iconColor: AppTheme.secondary,
                      onTap: () => Navigator.of(context)
                          .pushNamed('/admin/user-management'),
                    ),
                    const SizedBox(height: AppTheme.spacing12),
                    _QuickActionCard(
                      icon: Icons.analytics,
                      title: 'Analytics',
                      subtitle: 'View detailed reports',
                      iconColor: AppTheme.success,
                      onTap: () =>
                          Navigator.of(context).pushNamed('/admin/analytics'),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Weekly chart widget
// ---------------------------------------------------------------------------
class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.weeklyData});
  final List<int> weeklyData;

  @override
  Widget build(BuildContext context) {
    final data = weeklyData.length == 7 ? weeklyData : [0, 0, 0, 0, 0, 0, 0];
    final maxVal =
        data.isEmpty ? 10.0 : (data.reduce((a, b) => a > b ? a : b) + 2.0);

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing20),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacing8),
                decoration: BoxDecoration(
                  color: AppTheme.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: const Icon(Icons.bar_chart, color: AppTheme.secondary),
              ),
              const SizedBox(width: AppTheme.spacing12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weekly Bookings', style: AppTheme.h3),
                  Text(
                    'Last 7 days',
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.grey600),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing24),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxVal,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ];
                        final idx = value.toInt();
                        if (idx < 0 || idx >= days.length) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          days[idx],
                          style: AppTheme.bodySmall
                              .copyWith(color: AppTheme.grey600),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                barGroups: List.generate(7, (index) {
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: data[index].toDouble(),
                        gradient: AppTheme.primaryGradient,
                        width: 20,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable private widgets
// ---------------------------------------------------------------------------
class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacing12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            value,
            style: AppTheme.h3.copyWith(color: color),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppTheme.spacing4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTheme.bodySmall.copyWith(color: AppTheme.grey600),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final int? badge;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacing12),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.1),
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusMedium),
                    ),
                    child: Icon(icon, color: iconColor, size: 28),
                  ),
                  if (badge != null)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppTheme.error,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusCircle,
                          ),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        child: Text(
                          badge.toString(),
                          style: AppTheme.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppTheme.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.grey600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.grey400),
            ],
          ),
        ),
      ),
    );
  }
}
