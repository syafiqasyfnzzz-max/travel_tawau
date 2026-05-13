<?php
/**
 * Admin endpoint
 * Routes:
 *  - GET /admin/stats         - Dashboard statistics
 *  - GET /admin/analytics     - Detailed analytics
 */

$db = Database::getInstance();

$action = $uriParts[1] ?? '';

// All admin endpoints require auth + admin role
$user = JWT::verifyToken();
if (!$user)
    Response::unauthorized();
if ($user['role'] !== 'admin')
    Response::forbidden();

// GET /admin/stats - Dashboard stats
if ($method === 'GET' && ($action === 'stats' || $action === '')) {
    $totalDestinations = $db->fetchOne("SELECT COUNT(*) AS count FROM destinations");
    $totalUsers = $db->fetchOne("SELECT COUNT(*) AS count FROM users WHERE role = 'tourist'");
    $totalBookings = $db->fetchOne("SELECT COUNT(*) AS count FROM bookings");
    $totalReviews = $db->fetchOne("SELECT COUNT(*) AS count FROM reviews");
    $pendingBookings = $db->fetchOne("SELECT COUNT(*) AS count FROM bookings WHERE booking_status = 'pending'");
    $pendingReviews = $db->fetchOne("SELECT COUNT(*) AS count FROM reviews WHERE status = 'pending'");
    $totalRevenue = $db->fetchOne("SELECT COALESCE(SUM(total_price), 0) AS total FROM bookings WHERE booking_status IN ('confirmed', 'completed')");

    // Weekly bookings chart data
    $weeklyBookings = $db->fetchAll(
        "SELECT DATE(created_at) AS date, COUNT(*) AS count
         FROM bookings
         WHERE created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
         GROUP BY DATE(created_at)
         ORDER BY date ASC"
    );

    // Recent bookings
    $recentBookings = $db->fetchAll(
        "SELECT b.*, d.destination_name, u.full_name
         FROM bookings b
         JOIN destinations d ON b.destination_id = d.destination_id
         JOIN users u ON b.user_id = u.user_id
         ORDER BY b.created_at DESC
         LIMIT 5"
    );

    Response::success([
        'data' => [
            'total_destinations' => (int) ($totalDestinations['count'] ?? 0),
            'total_users' => (int) ($totalUsers['count'] ?? 0),
            'total_bookings' => (int) ($totalBookings['count'] ?? 0),
            'total_reviews' => (int) ($totalReviews['count'] ?? 0),
            'pending_bookings' => (int) ($pendingBookings['count'] ?? 0),
            'pending_reviews' => (int) ($pendingReviews['count'] ?? 0),
            'total_revenue' => (float) ($totalRevenue['total'] ?? 0),
            'weekly_bookings' => $weeklyBookings,
            'recent_bookings' => $recentBookings,
        ]
    ]);
}

// GET /admin/analytics - Detailed analytics
if ($method === 'GET' && $action === 'analytics') {
    $period = isset($_GET['period']) ? $_GET['period'] : 'week';

    switch ($period) {
        case 'today':
            $dateCondition = "DATE(created_at) = CURDATE()";
            break;
        case 'month':
            $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)";
            break;
        case 'year':
            $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)";
            break;
        case 'week':
        default:
            $dateCondition = "created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)";
            break;
    }

    // Summary totals for the selected period
    $totalViews = $db->fetchOne("SELECT COUNT(*) AS count FROM view_analytics WHERE {$dateCondition}");
    $totalBookings = $db->fetchOne("SELECT COUNT(*) AS count FROM bookings WHERE {$dateCondition}");
    $totalRevenue = $db->fetchOne("SELECT COALESCE(SUM(total_price),0) AS total FROM bookings WHERE booking_status IN ('confirmed','completed') AND {$dateCondition}");
    $totalReviews = $db->fetchOne("SELECT COUNT(*) AS count FROM reviews WHERE {$dateCondition}");

    // Views over time
    $views = $db->fetchAll(
        "SELECT DATE(created_at) AS date, COUNT(*) AS count
         FROM view_analytics
         WHERE {$dateCondition}
         GROUP BY DATE(created_at)
         ORDER BY date ASC"
    );

    // Booking status breakdown (period-filtered)
    $bookingStatus = $db->fetchAll(
        "SELECT booking_status, COUNT(*) AS count
         FROM bookings
         WHERE {$dateCondition}
         GROUP BY booking_status"
    );

    // Top destinations by views
    $topDestinations = $db->fetchAll(
        "SELECT d.destination_name, COUNT(v.view_id) AS view_count
         FROM destinations d
         LEFT JOIN view_analytics v ON d.destination_id = v.destination_id
         GROUP BY d.destination_id
         ORDER BY view_count DESC
         LIMIT 10"
    );

    // Rating distribution
    $ratingDist = $db->fetchAll(
        "SELECT rating, COUNT(*) AS count
         FROM reviews
         WHERE status = 'approved'
         GROUP BY rating
         ORDER BY rating ASC"
    );

    Response::success([
        'data' => [
            'total_views' => (int) ($totalViews['count'] ?? 0),
            'total_bookings' => (int) ($totalBookings['count'] ?? 0),
            'total_revenue' => (float) ($totalRevenue['total'] ?? 0),
            'total_reviews' => (int) ($totalReviews['count'] ?? 0),
            'views_over_time' => $views,
            'booking_status' => $bookingStatus,
            'top_destinations' => $topDestinations,
            'rating_distribution' => $ratingDist,
        ]
    ]);
}

Response::notFound('Endpoint not found');
