<?php
// Database Configuration for Travel Tawau
// XAMPP MySQL Configuration

define('DB_HOST', 'localhost');
define('DB_NAME', 'travel_tawau');
define('DB_USER', 'root');
define('DB_PASS', ''); // Default XAMPP password is empty
define('DB_CHARSET', 'utf8mb4');

// JWT Configuration
define('JWT_SECRET_KEY', 'your-secret-key-here-change-in-production'); // Change this!
define('JWT_ALGORITHM', 'HS256');
define('JWT_EXPIRATION', 86400); // 24 hours in seconds

// Application Configuration
define('APP_NAME', 'Travel Tawau');
define('APP_URL', 'http://localhost/TravelTawau');
define('API_URL', APP_URL . '/backend/api');

// File Upload Configuration
define('UPLOAD_DIR', '../uploads/');
define('MAX_FILE_SIZE', 10485760); // 10MB in bytes
define('ALLOWED_IMAGE_TYPES', ['image/jpeg', 'image/png', 'image/jpg']);

// Email Configuration (for password reset)
define('SMTP_HOST', 'smtp.gmail.com');
define('SMTP_PORT', 587);
define('SMTP_USERNAME', 'your-email@gmail.com');
define('SMTP_PASSWORD', 'your-app-password');
define('MAIL_FROM', 'noreply@traveltawau.com');
define('MAIL_FROM_NAME', 'Travel Tawau');

// Pagination
define('DEFAULT_PAGE_SIZE', 20);
define('MAX_PAGE_SIZE', 100);

// Spam Detection Keywords
define('SPAM_KEYWORDS', [
    'free iphone',
    'click here',
    'www.',
    'http://',
    'https://',
    'buy now',
    'limited offer',
    'prize',
    'winner',
    'congratulations'
]);

// Error Reporting
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Timezone
date_default_timezone_set('Asia/Kuala_Lumpur');

// CORS Configuration
define('ALLOW_CORS', true);

/**
 * Resolve a stored image path to a full absolute URL.
 * Dynamically uses the incoming request host so it works for emulator (10.0.2.2),
 * physical device (LAN IP), and browser (localhost) with no config change.
 * If the path already starts with http(s)://, return as-is.
 */
function asset_url($path)
{
    if (empty($path))
        return null;
    if (strpos($path, 'http://') === 0 || strpos($path, 'https://') === 0)
        return $path;
    $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
    $host = $_SERVER['HTTP_HOST'] ?? 'localhost';
    return $scheme . '://' . $host . '/TravelTawau/backend/uploads/' . ltrim($path, '/');
}
define('ALLOWED_ORIGINS', '*'); // Change to specific domain in production

?>