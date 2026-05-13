import 'package:flutter/material.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:carousel_slider/carousel_slider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final CarouselSliderController _carouselController = CarouselSliderController();
  int _current = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      'title': 'Discover\nCrystal Waters',
      'subtitle': 'Explore the hidden gems and beautiful islands in Tawau, Sabah.',
      'image': 'assets/images/onboarding_1.png',
    },
    {
      'title': 'Seamless\nBooking Experience',
      'subtitle': 'Secure your next adventure with just a few taps. Fast and reliable.',
      'image': 'assets/images/onboarding_2.png',
    },
    {
      'title': 'Unforgettable\nMemories',
      'subtitle': 'Join a community of travelers and share your incredible journey.',
      'image': 'assets/images/onboarding_3.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Images
          CarouselSlider(
            carouselController: _carouselController,
            options: CarouselOptions(
              height: MediaQuery.of(context).size.height,
              viewportFraction: 1.0,
              enableInfiniteScroll: false,
              autoPlay: false,
              onPageChanged: (index, reason) {
                setState(() {
                  _current = index;
                });
              },
            ),
            items: _onboardingData.map((data) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    data['image']!,
                    fit: BoxFit.cover,
                  ),
                  // Dark Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.1),
                          Colors.black.withValues(alpha: 0.8),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text Content
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: Column(
                    key: ValueKey(_current),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _onboardingData[_current]['title']!,
                        style: AppTheme.h1.copyWith(
                          color: Colors.white,
                          fontSize: 40,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing16),
                      Text(
                        _onboardingData[_current]['subtitle']!,
                        style: AppTheme.bodyLarge.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacing48),

                // Bottom Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Indicators
                    Row(
                      children: _onboardingData.asMap().entries.map((entry) {
                        return Container(
                          width: _current == entry.key ? 32.0 : 8.0,
                          height: 8.0,
                          margin: const EdgeInsets.symmetric(horizontal: 4.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: _current == entry.key
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.3),
                          ),
                        );
                      }).toList(),
                    ),

                    // Navigation Buttons
                    Row(
                      children: [
                        if (_current < _onboardingData.length - 1)
                          TextButton(
                            onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
                            child: Text(
                              'Skip',
                              style: AppTheme.bodyMedium.copyWith(color: Colors.white),
                            ),
                          ),
                        const SizedBox(width: AppTheme.spacing16),
                        GestureDetector(
                          onTap: () {
                            if (_current == _onboardingData.length - 1) {
                              Navigator.of(context).pushReplacementNamed('/login');
                            } else {
                              _carouselController.nextPage();
                            }
                          },
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _current == _onboardingData.length - 1
                                  ? Icons.check
                                  : Icons.arrow_forward_ios,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacing48),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
