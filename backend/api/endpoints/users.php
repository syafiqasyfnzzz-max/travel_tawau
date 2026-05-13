<?php
/**
 * Users endpoint
 * Routes:
 *  - GET /users          - List all users (admin)
 *  - GET /users/{id}     - Get user profile (auth)
 *  - PUT /users/{id}     - Update user (auth/admin)
 *  - PUT /users/profile  - Update own profile (auth)
 */

$db = Database::getInstance();
$validator = new Validator();

$id = $uriParts[1] ?? '';
$subAction = $uriParts[2] ?? '';

function _getJsonBodyUsers()
{
    $raw = file_get_contents('php://input');
    if (!$raw)
        return [];
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

// All users endpoints require auth
$user = JWT::verifyToken();
if (!$user)
    Response::unauthorized();

// GET /users - List all users (admin only)
if ($method === 'GET' && empty($id)) {
    if ($user['role'] !== 'admin')
        Response::forbidden();

    $users = $db->fetchAll(
        "SELECT user_id, email, full_name, phone_number, role, profile_picture, created_at, last_login, is_active
         FROM users
         ORDER BY created_at DESC"
    );

    Response::success(['data' => $users]);
}

// GET /users/profile - Get own profile
if ($method === 'GET' && $id === 'profile') {
    $profile = $db->fetchOne(
        "SELECT user_id, email, full_name, phone_number, role, profile_picture, created_at, last_login, is_active
         FROM users
         WHERE user_id = ?",
        [$user['user_id']]
    );

    if (!$profile)
        Response::notFound('User not found');

    // Get stats
    $bookingCount = $db->fetchOne(
        "SELECT COUNT(*) AS count FROM bookings WHERE user_id = ?",
        [$user['user_id']]
    );
    $reviewCount = $db->fetchOne(
        "SELECT COUNT(*) AS count FROM reviews WHERE user_id = ?",
        [$user['user_id']]
    );
    $favoriteCount = $db->fetchOne(
        "SELECT COUNT(*) AS count FROM favorites WHERE user_id = ?",
        [$user['user_id']]
    );

    $profile['stats'] = [
        'total_bookings' => (int) ($bookingCount['count'] ?? 0),
        'total_reviews' => (int) ($reviewCount['count'] ?? 0),
        'total_favorites' => (int) ($favoriteCount['count'] ?? 0),
    ];

    Response::success(['data' => $profile]);
}

// GET /users/{id} - Get user by ID
if ($method === 'GET' && is_numeric($id)) {
    $userId = (int) $id;

    // Non-admins can only get their own profile
    if ($user['role'] !== 'admin' && $user['user_id'] !== $userId) {
        Response::forbidden();
    }

    $profile = $db->fetchOne(
        "SELECT user_id, email, full_name, phone_number, role, profile_picture, created_at, last_login, is_active
         FROM users
         WHERE user_id = ?",
        [$userId]
    );

    if (!$profile)
        Response::notFound('User not found');

    Response::success(['data' => $profile]);
}

// PUT /users/profile - Update own profile
if ($method === 'PUT' && $id === 'profile') {
    // Handle multipart or JSON
    $contentType = $_SERVER['CONTENT_TYPE'] ?? '';

    if (strpos($contentType, 'multipart') !== false) {
        $data = $_POST;
    } else {
        $data = _getJsonBodyUsers();
    }

    $updates = [];
    $params = [];

    if (isset($data['full_name']) && !empty(trim($data['full_name']))) {
        $updates[] = "full_name = ?";
        $params[] = trim($data['full_name']);
    }
    if (isset($data['phone_number'])) {
        $updates[] = "phone_number = ?";
        $params[] = trim($data['phone_number']);
    }
    if (isset($data['email'])) {
        // Check duplicate
        $existing = $db->fetchOne(
            "SELECT user_id FROM users WHERE email = ? AND user_id != ?",
            [strtolower(trim($data['email'])), $user['user_id']]
        );
        if ($existing)
            Response::error('Email already in use', 'DUPLICATE', 409);
        $updates[] = "email = ?";
        $params[] = strtolower(trim($data['email']));
    }

    // Handle profile picture upload
    if (isset($_FILES['profile_picture']) && $_FILES['profile_picture']['error'] === UPLOAD_ERR_OK) {
        $uploadDir = '../../uploads/profiles/';
        if (!is_dir($uploadDir))
            mkdir($uploadDir, 0777, true);

        $ext = pathinfo($_FILES['profile_picture']['name'], PATHINFO_EXTENSION);
        $filename = 'profile_' . $user['user_id'] . '_' . time() . '.' . $ext;
        $filepath = $uploadDir . $filename;

        if (move_uploaded_file($_FILES['profile_picture']['tmp_name'], $filepath)) {
            $updates[] = "profile_picture = ?";
            $params[] = '/TravelTawau/uploads/profiles/' . $filename;
        }
    }

    if (empty($updates)) {
        Response::error('No fields to update');
    }

    $params[] = $user['user_id'];
    $db->update(
        "UPDATE users SET " . implode(', ', $updates) . " WHERE user_id = ?",
        $params
    );

    // Fetch updated profile
    $updated = $db->fetchOne(
        "SELECT user_id, email, full_name, phone_number, role, profile_picture, created_at, last_login, is_active
         FROM users WHERE user_id = ?",
        [$user['user_id']]
    );

    Response::success([
        'message' => 'Profile updated',
        'data' => $updated,
    ]);
}

// PUT /users/{id} - Admin update user (toggle active, change role)
if ($method === 'PUT' && is_numeric($id)) {
    if ($user['role'] !== 'admin')
        Response::forbidden();

    $userId = (int) $id;
    $data = _getJsonBodyUsers();

    $updates = [];
    $params = [];

    if (isset($data['is_active'])) {
        $updates[] = "is_active = ?";
        $params[] = $data['is_active'] ? 1 : 0;
    }
    if (isset($data['role']) && in_array($data['role'], ['tourist', 'admin'])) {
        $updates[] = "role = ?";
        $params[] = $data['role'];
    }

    if (empty($updates)) {
        Response::error('No fields to update');
    }

    $params[] = $userId;
    $db->update(
        "UPDATE users SET " . implode(', ', $updates) . " WHERE user_id = ?",
        $params
    );

    Response::success(['message' => 'User updated']);
}

Response::notFound('Endpoint not found');
