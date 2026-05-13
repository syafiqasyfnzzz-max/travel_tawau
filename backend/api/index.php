<?php
/**
 * Travel Tawau API Entry Point
 * Routes API requests to appropriate handlers
 */

// Enable error reporting for development
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Include configuration and utilities
require_once '../config/config.php';
require_once '../config/Database.php';
require_once '../utils/JWT.php';
require_once '../utils/Response.php';
require_once '../utils/Validator.php';

// CORS Headers
if (ALLOW_CORS) {
    header('Access-Control-Allow-Origin: ' . ALLOWED_ORIGINS);
    header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization');
    header('Access-Control-Allow-Credentials: true');

    // Handle preflight request
    if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
        http_response_code(200);
        exit;
    }
}

// Set content type
header('Content-Type: application/json');

// Get request method and URI
$method = $_SERVER['REQUEST_METHOD'];
$uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$uri = trim($uri, '/');

// Remove base path from URI
// Derive base path dynamically from the current script location.
// Example: /TravelTawau/backend/api/index.php -> TravelTawau/backend/api
$scriptDir = trim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '')), '/');
if (!empty($scriptDir) && $scriptDir !== '.') {
    if (strpos($uri, $scriptDir) === 0) {
        $uri = substr($uri, strlen($scriptDir));
        $uri = trim($uri, '/');
    }
}

// Split URI into parts
$uriParts = explode('/', $uri);

// Support requests like /backend/api/index.php/<endpoint>
if (!empty($uriParts) && $uriParts[0] === 'index.php') {
    array_shift($uriParts);
}

// Get endpoint category
$endpoint = $uriParts[0] ?? '';

// Route to appropriate handler
try {
    switch ($endpoint) {
        case 'auth':
            require_once 'endpoints/auth.php';
            break;

        case 'users':
            require_once 'endpoints/users.php';
            break;

        case 'destinations':
            require_once 'endpoints/destinations.php';
            break;

        case 'categories':
            require_once 'endpoints/categories.php';
            break;

        case 'reviews':
            require_once 'endpoints/reviews.php';
            break;

        case 'bookings':
            require_once 'endpoints/bookings.php';
            break;

        case 'favorites':
            require_once 'endpoints/favorites.php';
            break;

        case 'messages':
            require_once 'endpoints/messages.php';
            break;

        case 'notifications':
            require_once 'endpoints/notifications.php';
            break;

        case 'search':
            require_once 'endpoints/search.php';
            break;

        case 'admin':
            require_once 'endpoints/admin.php';
            break;

        case '':
            // API info endpoint
            Response::success([
                'message' => 'Travel Tawau API',
                'version' => '1.0.0',
                'endpoints' => [
                    'auth',
                    'users',
                    'destinations',
                    'categories',
                    'reviews',
                    'bookings',
                    'favorites',
                    'messages',
                    'notifications',
                    'search',
                    'admin'
                ]
            ]);
            break;

        default:
            Response::notFound('Endpoint not found');
    }

} catch (Exception $e) {
    error_log('API Error: ' . $e->getMessage());
    Response::serverError($e->getMessage());
}

?>