import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/providers/analytics_provider.dart';

/// Analytics Screen - live data from /admin/analytics?period=...
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedPeriod = 'This Week';

  static const _periods = ['Today', 'This Week', 'This Month', 'This Year'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>().loadAnalytics(_selectedPeriod);
    });
  }

  void _onPeriodChanged(String period) {
    setState(() => _selectedPeriod = period);
    context.read<AnalyticsProvider>().loadAnalytics(period);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.adminBack(context),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: _onPeriodChanged,
            itemBuilder: (_) => _periods
                .map((p) => PopupMenuItem(value: p, child: Text(p)))
                .toList(),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppTheme.spacing16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_selectedPeriod, style: AppTheme.bodySmall),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Consumer<AnalyticsProvider>(
        builder: (context, analytics, _) {
          if (analytics.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (analytics.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Failed to load analytics',
                      style:
                          AppTheme.bodyMedium.copyWith(color: AppTheme.error)),
                  const SizedBox(height: AppTheme.spacing8),
                  ElevatedButton(
                    onPressed: () => analytics.loadAnalytics(_selectedPeriod),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => analytics.loadAnalytics(_selectedPeriod),
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              children: [
                // Summary cards
                Row(
                  children: [
                    _StatCard('Total Views', '${analytics.totalViews}',
                        Icons.visibility, AppTheme.primary),
                    const SizedBox(width: AppTheme.spacing12),
                    _StatCard('Bookings', '${analytics.totalBookings}',
                        Icons.calendar_today, AppTheme.success),
                  ],
                ),
                const SizedBox(height: AppTheme.spacing12),
                Row(
                  children: [
                    _StatCard(
                        'Revenue',
                        'RM ${analytics.totalRevenue.toStringAsFixed(0)}',
                        Icons.attach_money,
                        AppTheme.accent),
                    const SizedBox(width: AppTheme.spacing12),
                    _StatCard('Reviews', '${analytics.totalReviews}',
                        Icons.star, Colors.amber),
                  ],
                ),
                const SizedBox(height: AppTheme.spacing24),

                // Views Over Time (Line chart)
                const _SectionTitle('Views Over Time'),
                const SizedBox(height: AppTheme.spacing12),
                _ViewsChart(points: analytics.viewsOverTime),
                const SizedBox(height: AppTheme.spacing24),

                // Booking Status (Pie chart)
                const _SectionTitle('Booking Status'),
                const SizedBox(height: AppTheme.spacing12),
                _BookingPieChart(points: analytics.bookingStatus),
                const SizedBox(height: AppTheme.spacing24),

                // Top Destinations (Bar chart)
                const _SectionTitle('Top Destinations by Views'),
                const SizedBox(height: AppTheme.spacing12),
                _TopDestinationsChart(points: analytics.topDestinations),
                const SizedBox(height: AppTheme.spacing24),

                // Rating Distribution (Bar chart)
                const _SectionTitle('Rating Distribution'),
                const SizedBox(height: AppTheme.spacing12),
                _RatingChart(points: analytics.ratingDistribution),
                const SizedBox(height: AppTheme.spacing24),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Views Over Time  Line chart
// ---------------------------------------------------------------------------
class _ViewsChart extends StatelessWidget {
  const _ViewsChart({required this.points});
  final List<ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const _EmptyChart('No view data for this period');
    }

    final maxY =
        points.map((p) => p.value).reduce((a, b) => a > b ? a : b) * 1.2;

    final spots = List.generate(
        points.length, (i) => FlSpot(i.toDouble(), points[i].value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY < 1 ? 5 : maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: AppTheme.grey200, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: (points.length / 4).ceilToDouble(),
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= points.length) {
                        return const SizedBox.shrink();
                      }
                      // Show only short label (day part of date)
                      final raw = points[idx].label;
                      final label = raw.length >= 5 ? raw.substring(5) : raw;
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(label, style: AppTheme.caption),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    getTitlesWidget: (value, meta) => Text(
                      value.toInt().toString(),
                      style: AppTheme.caption,
                    ),
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppTheme.primary,
                  barWidth: 3,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.primary.withValues(alpha: 0.1),
                  ),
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
// Booking Status  Pie chart
// ---------------------------------------------------------------------------
const _statusColors = {
  'confirmed': AppTheme.success,
  'pending': AppTheme.warning,
  'completed': AppTheme.info,
  'cancelled': AppTheme.error,
};

class _BookingPieChart extends StatelessWidget {
  const _BookingPieChart({required this.points});
  final List<ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const _EmptyChart('No booking data for this period');
    }

    final total = points.fold<double>(0, (s, p) => s + p.value);

    final sections = points.asMap().entries.map((e) {
      final i = e.key;
      final p = e.value;
      final pct = total > 0 ? (p.value / total * 100) : 0;
      final color = _statusColors[p.label.toLowerCase()] ??
          Colors.primaries[i % Colors.primaries.length];
      return PieChartSectionData(
        value: p.value,
        title: '${pct.toStringAsFixed(0)}%',
        color: color,
        radius: 60,
        titleStyle: const TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: SizedBox(
          height: 200,
          child: Row(
            children: [
              Expanded(
                child: PieChart(
                  PieChartData(
                    sections: sections,
                    sectionsSpace: 2,
                    centerSpaceRadius: 30,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacing16),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: points.asMap().entries.map((e) {
                  final color = _statusColors[e.value.label.toLowerCase()] ??
                      Colors.primaries[e.key % Colors.primaries.length];
                  final label = e.value.label[0].toUpperCase() +
                      e.value.label.substring(1);
                  return _LegendItem(
                      '$label (${e.value.value.toInt()})', color);
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top Destinations  Bar chart
// ---------------------------------------------------------------------------
class _TopDestinationsChart extends StatelessWidget {
  const _TopDestinationsChart({required this.points});
  final List<ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const _EmptyChart('No destination data');
    }

    final top = points.take(5).toList();
    final maxY = top.map((p) => p.value).reduce((a, b) => a > b ? a : b) * 1.2;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY < 1 ? 5 : maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: AppTheme.grey200, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= top.length) {
                        return const SizedBox.shrink();
                      }
                      // Shorten to first word
                      final name = top[idx].label.split(' ').first;
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(name, style: AppTheme.caption),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) => Text(
                      value.toInt().toString(),
                      style: AppTheme.caption,
                    ),
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(top.length, (i) {
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: top[i].value,
                      color: AppTheme.primary,
                      width: 20,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rating Distribution  Bar chart (ratings 1-5)
// ---------------------------------------------------------------------------
class _RatingChart extends StatelessWidget {
  const _RatingChart({required this.points});
  final List<ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const _EmptyChart('No review data for this period');
    }

    // Build a full 1-5 map so missing ratings show 0
    final ratingMap = <int, double>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final p in points) {
      final r = double.tryParse(p.label)?.toInt();
      if (r != null && r >= 1 && r <= 5) ratingMap[r] = p.value;
    }
    final maxY = ratingMap.values.reduce((a, b) => a > b ? a : b) * 1.2;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY < 1 ? 5 : maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: AppTheme.grey200, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final stars = value.toInt() + 1;
                      return Text('$stars', style: AppTheme.caption);
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) => Text(
                      value.toInt().toString(),
                      style: AppTheme.caption,
                    ),
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(5, (i) {
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: ratingMap[i + 1]!,
                      color: Colors.amber,
                      width: 20,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared helper widgets
// ---------------------------------------------------------------------------
class _EmptyChart extends StatelessWidget {
  const _EmptyChart(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing32),
        child: Center(
          child: Text(message,
              style: AppTheme.bodySmall.copyWith(color: AppTheme.grey500)),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(this.title, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: AppTheme.spacing8),
              Text(value,
                  style: AppTheme.h3.copyWith(fontWeight: FontWeight.bold)),
              Text(title,
                  style: AppTheme.caption.copyWith(color: AppTheme.grey500)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600));
  }
}

class _LegendItem extends StatelessWidget {
  final String text;
  final Color color;
  const _LegendItem(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(text, style: AppTheme.bodySmall),
        ],
      ),
    );
  }
}
