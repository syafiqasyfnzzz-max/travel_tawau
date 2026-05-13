import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:travel_tawau/firebase_options.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/config/app_config.dart';
import 'package:travel_tawau/services/api_client.dart';
import 'package:travel_tawau/services/storage_service.dart';
import 'package:travel_tawau/providers/auth_provider.dart';
import 'package:travel_tawau/providers/destination_provider.dart';
import 'package:travel_tawau/providers/category_provider.dart';
import 'package:travel_tawau/providers/review_provider.dart';
import 'package:travel_tawau/providers/booking_provider.dart';
import 'package:travel_tawau/providers/admin_provider.dart';
import 'package:travel_tawau/providers/analytics_provider.dart';

// Auth screens
import 'package:travel_tawau/screens/auth/login_screen.dart';
import 'package:travel_tawau/screens/auth/register_screen.dart';
import 'package:travel_tawau/screens/auth/forgot_password_screen.dart';
import 'package:travel_tawau/screens/auth/reset_password_screen.dart';
import 'package:travel_tawau/screens/auth/onboarding_screen.dart';

// Home & destination screens
import 'package:travel_tawau/screens/home/home_screen.dart';
import 'package:travel_tawau/screens/destination/destination_details_screen.dart';

// User screens
import 'package:travel_tawau/screens/profile/profile_screen.dart';
import 'package:travel_tawau/screens/profile/edit_profile_screen.dart';
import 'package:travel_tawau/screens/profile/settings_screen.dart';
import 'package:travel_tawau/screens/profile/notifications_screen.dart';
import 'package:travel_tawau/screens/profile/my_reviews_screen.dart';

// Booking screens
import 'package:travel_tawau/screens/booking/booking_form_screen.dart';
import 'package:travel_tawau/screens/booking/booking_confirmation_screen.dart';
import 'package:travel_tawau/screens/booking/my_bookings_screen.dart';
import 'package:travel_tawau/screens/booking/booking_details_screen.dart';

// Discovery screens
import 'package:travel_tawau/screens/discovery/search_results_screen.dart';
import 'package:travel_tawau/screens/discovery/category_view_screen.dart';
import 'package:travel_tawau/screens/discovery/favorites_screen.dart';
import 'package:travel_tawau/screens/discovery/all_reviews_screen.dart';

// Admin screens
import 'package:travel_tawau/screens/admin/admin_dashboard_screen.dart';
import 'package:travel_tawau/screens/admin/manage_listings_screen.dart';
import 'package:travel_tawau/screens/admin/review_moderation_screen.dart';
import 'package:travel_tawau/screens/admin/add_listing_screen.dart';
import 'package:travel_tawau/screens/admin/edit_listing_screen.dart';
import 'package:travel_tawau/screens/admin/analytics_screen.dart';
import 'package:travel_tawau/screens/admin/user_management_screen.dart';
import 'package:travel_tawau/screens/admin/bookings_management_screen.dart';

// Utility screens
import 'package:travel_tawau/screens/utility/map_screen.dart';
import 'package:travel_tawau/screens/utility/image_viewer_screen.dart';

// Models
import 'package:travel_tawau/models/destination.dart';
import 'package:travel_tawau/models/category.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase already initialized by google-services.json plugin — safe to ignore
    debugPrint('Firebase init: $e');
  }

  // Initialize services
  final storageService = StorageService();
  await storageService.init();

  final apiClient = ApiClient();
  apiClient.init();

  runApp(const TravelTawauApp());
}

class TravelTawauApp extends StatelessWidget {
  const TravelTawauApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DestinationProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(builder: (_) => const SplashScreen());

            // Auth routes
            case '/login':
              return MaterialPageRoute(builder: (_) => const LoginScreen());
            case '/register':
              return MaterialPageRoute(builder: (_) => const RegisterScreen());
            case '/forgot-password':
              return MaterialPageRoute(
                  builder: (_) => const ForgotPasswordScreen());
            case '/reset-password':
              final token = settings.arguments as String? ?? '';
              return MaterialPageRoute(
                  builder: (_) => ResetPasswordScreen(token: token));
            case '/onboarding':
              return MaterialPageRoute(builder: (_) => const OnboardingScreen());

            // Home
            case '/home':
              return MaterialPageRoute(builder: (_) => const HomeScreen());

            // Destination
            case '/destination-details':
              final destinationId = settings.arguments as String;
              return MaterialPageRoute(
                builder: (_) =>
                    DestinationDetailsScreen(destinationId: destinationId),
              );

            // User routes
            case '/profile':
              return MaterialPageRoute(builder: (_) => const ProfileScreen());
            case '/edit-profile':
              return MaterialPageRoute(
                  builder: (_) => const EditProfileScreen());
            case '/settings':
              return MaterialPageRoute(builder: (_) => const SettingsScreen());
            case '/notifications':
              return MaterialPageRoute(
                  builder: (_) => const NotificationsScreen());

            // Booking routes
            case '/booking-form':
              final dest = settings.arguments as Destination;
              return MaterialPageRoute(
                  builder: (_) => BookingFormScreen(destination: dest));
            case '/booking-confirmation':
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (_) => BookingConfirmationScreen(
                  destination: args['destination'] as Destination,
                  date: args['date'] as DateTime,
                  people: args['people'] as int,
                  total: args['total'] as double,
                  reference: args['reference'] as String,
                ),
              );
            case '/my-reviews':
              return MaterialPageRoute(
                  builder: (_) => const MyReviewsScreen());
            case '/my-bookings':
              return MaterialPageRoute(
                  builder: (_) => const MyBookingsScreen());
            case '/booking-details':
              final bookingId = settings.arguments as String;
              return MaterialPageRoute(
                  builder: (_) => BookingDetailsScreen(bookingId: bookingId));

            // Discovery routes
            case '/search':
              final query = settings.arguments as String?;
              return MaterialPageRoute(
                  builder: (_) => SearchResultsScreen(initialQuery: query));
            case '/category-view':
              final category = settings.arguments as Category;
              return MaterialPageRoute(
                  builder: (_) => CategoryViewScreen(category: category));
            case '/favorites':
              return MaterialPageRoute(builder: (_) => const FavoritesScreen());
            case '/all-reviews':
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (_) => AllReviewsScreen(
                  destinationId: args['destination_id'],
                  destinationName: args['destination_name'] ?? '',
                ),
              );

            // Admin routes
            case '/admin/dashboard':
              return MaterialPageRoute(
                  builder: (_) => const AdminDashboardScreen());
            case '/admin/manage-listings':
              return MaterialPageRoute(
                  builder: (_) => const ManageListingsScreen());
            case '/admin/review-moderation':
              return MaterialPageRoute(
                  builder: (_) => const ReviewModerationScreen());
            case '/admin/add-listing':
              return MaterialPageRoute(
                  builder: (_) => const AddListingScreen());
            case '/admin/edit-listing':
              final dest = settings.arguments as Destination;
              return MaterialPageRoute(
                  builder: (_) => EditListingScreen(destination: dest));
            case '/admin/analytics':
              return MaterialPageRoute(builder: (_) => const AnalyticsScreen());
            case '/admin/user-management':
              return MaterialPageRoute(
                  builder: (_) => const UserManagementScreen());
            case '/admin/bookings-management':
              return MaterialPageRoute(
                  builder: (_) => const BookingsManagementScreen());

            // Utility routes
            case '/map':
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (_) => MapScreen(
                  latitude: args['latitude'],
                  longitude: args['longitude'],
                  title: args['title'] ?? 'Location',
                ),
              );
            case '/image-viewer':
              final args = settings.arguments as Map<String, dynamic>;
              return MaterialPageRoute(
                builder: (_) => ImageViewerScreen(
                  images: List<String>.from(args['images']),
                  initialIndex: args['initialIndex'] ?? 0,
                  title: args['title'],
                ),
              );

            default:
              return MaterialPageRoute(builder: (_) => const LoginScreen());
          }
        },
      ),
    );
  }
}

/// Splash Screen - Logo popup + hello text animation + traveler walking
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;

  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _textFade;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoScale = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.easeOutBack,
      ),
    );

    _logoFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.easeIn,
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _textController,
        curve: Curves.easeOut,
      ),
    );

    _textFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _textController,
        curve: Curves.easeIn,
      ),
    );

    _startSplash();
  }

  Future<void> _startSplash() async {
    _logoController.forward();
    _textController.forward();

    await Future.delayed(const Duration(seconds: 10));

    if (!mounted) return;

    await _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final authProvider = context.read<AuthProvider>();
    final storageService = StorageService();

    await authProvider.checkAuthStatus();

    if (!mounted) return;

    if (authProvider.isAuthenticated) {
      if (authProvider.isAdmin) {
        Navigator.of(context).pushReplacementNamed('/admin/dashboard');
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } else {
      final isFirstTime =
      kIsWeb ? false : (storageService.getBool('is_first_time') ?? true);

      if (isFirstTime) {
        await storageService.setBool('is_first_time', false);

        if (!mounted) return;

        Navigator.of(context).pushReplacementNamed('/onboarding');
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth >= 600;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.premiumGradient,
        ),
        child: Stack(
          children: [
            // Decorative circle - top right
            Positioned(
              top: isTablet ? -180 : -100,
              right: isTablet ? -180 : -100,
              child: Container(
                width: isTablet ? 600 : 300,
                height: isTablet ? 600 : 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: isTablet ? 0.08 : 0.10),
                ),
              ),
            ),

             // Decorative circle - bottom left
            Positioned(
              bottom: isTablet ? -120 : -50,
              left: isTablet ? -120 : -50,
              child: Container(
                width: isTablet ? 380 : 200,
                height: isTablet ? 380 : 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),

            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo popup animation
                    // Logo popup animation
                    FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: SizedBox(
                          width: isTablet ? 420 : 220,
                          height: isTablet ? 280 : 150,
                          child: Transform.scale(
                            scale: isTablet ? 2.6 : 1.9,
                            child: Lottie.asset(
                              'assets/animations/logo_animation.json',
                              fit: BoxFit.contain,
                              repeat: true,
                              animate: true,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: isTablet ? 20 : 10),

                    // Hello text animation
                    Container(
                      width: isTablet ? screenWidth * 0.75 : double.infinity,
                      padding: EdgeInsets.all(isTablet ? 24 : 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.public,
                                color: AppTheme.primary,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'TRAVEL PASSPORT',
                                style: GoogleFonts.montserrat(
                                  color: AppTheme.primary,
                                  fontSize: isTablet ? 15 : 12,
                                  letterSpacing: 2.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: isTablet ? 20 : 10),

                          Container(
                            height: 1,
                            width: double.infinity,
                            color: AppTheme.primary.withValues(alpha: 0.25),
                          ),

                          const SizedBox(height: 16),

                          Text(
                            'Hello & Welcome to\nTravelTawau! ✨',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                              color: AppTheme.primary,
                              fontSize: isTablet ? 30 : 21,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(
                            'Discover the hidden gems of Batu Payung and Tinagat areas in Tawau, Sabah where nature meets adventure and beauty awaits at every corner.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                              color: Colors.black87,
                              fontSize: isTablet ? 16 : 12.5,
                              height: 1.55,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'From the calming shores of Tinagat Beach to the iconic rock formation of Batu Payung, your journey starts here.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.montserrat(
                              color: Colors.black87,
                              fontSize: isTablet ? 16 : 12.5,
                              height: 1.55,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              'Amazing places • Local experiences • Unforgettable moments 🌴📍',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.montserrat(
                                color: AppTheme.primary,
                                fontSize: isTablet ? 14 : 11.5,
                                height: 1.4,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Traveler walking animation
                    SizedBox(
                      width: isTablet ? 190 : 125,
                      height: isTablet ? 190 : 125,
                      child: Lottie.asset(
                        'assets/animations/traveler_walk.json',
                        fit: BoxFit.contain,
                        repeat: true,
                        animate: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

