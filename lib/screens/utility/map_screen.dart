import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:travel_tawau/config/app_theme.dart';

/// Map Screen - opens location in Google Maps browser
class MapScreen extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String title;

  const MapScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.title,
  });

  Future<void> _openInGoogleMaps() async {
    final url = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.back(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on,
                  size: 50,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: AppTheme.spacing24),
              Text(title, style: AppTheme.h2, textAlign: TextAlign.center),
              const SizedBox(height: AppTheme.spacing12),
              Text(
                'Lat: $latitude\nLng: $longitude',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.grey600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacing32),
              ElevatedButton.icon(
                onPressed: _openInGoogleMaps,
                icon: const Icon(Icons.map),
                label: const Text('Buka di Google Maps'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacing24,
                    vertical: AppTheme.spacing12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
