<?php
/**
 * Destinations endpoint
 * Routes:
 *  - GET /destinations
 *  - GET /destinations/{id}
 */

$db = Database::getInstance();

$id = isset($uriParts[1]) && is_numeric($uriParts[1]) ? (int) $uriParts[1] : null;

function _destinationBaseSelect($userId = null)
{
    $favSelect = "0 AS is_favorite";
    if ($userId) {
        $favSelect = "EXISTS(SELECT 1 FROM favorites f WHERE f.destination_id = d.destination_id AND f.user_id = " . (int)$userId . ") AS is_favorite";
    }

    return "
        SELECT
            d.destination_id,
            d.destination_name,
            d.category_id,
            c.category_name,
            c.category_icon,
            d.difficulty_level,
            d.description,
            d.duration,
            d.distance,
            d.whatsapp_contact,
            d.location_lat,
            d.location_lng,
            d.address,
            d.is_verified,
            d.status,
            d.created_at,
            COALESCE((SELECT AVG(r.rating) FROM reviews r WHERE r.destination_id = d.destination_id AND r.status = 'approved'), 0) AS average_rating,
            COALESCE((SELECT COUNT(*) FROM reviews r WHERE r.destination_id = d.destination_id AND r.status = 'approved'), 0) AS total_reviews,
            0 AS total_views,
            $favSelect
        FROM destinations d
        JOIN categories c ON c.category_id = d.category_id
    ";
}

function _attachImages($db, &$destinationRow)
{
    $images = $db->fetchAll(
        "SELECT image_url
         FROM destination_images
         WHERE destination_id = ?
         ORDER BY is_hero_image DESC, display_order ASC, image_id ASC",
        [$destinationRow['destination_id']]
    );

    $destinationRow['images'] = array_map(function ($row) {
        return asset_url($row['image_url']);
    }, $images);

    return $destinationRow;
}

if ($method === 'GET' && $id === null) {
    $user = JWT::verifyToken();
    $userId = $user ? (int) $user['user_id'] : null;

    $page = isset($_GET['page']) ? max(1, (int) $_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? max(1, (int) $_GET['limit']) : 20;
    $offset = ($page - 1) * $limit;

    $categoryId = isset($_GET['category_id']) && is_numeric($_GET['category_id']) ? (int) $_GET['category_id'] : null;
    $difficulty = isset($_GET['difficulty']) ? trim($_GET['difficulty']) : null;
    $search = isset($_GET['search']) ? trim($_GET['search']) : null;

    $where = [];
    $params = [];

    if ($categoryId !== null) {
        $where[] = "d.category_id = ?";
        $params[] = $categoryId;
    }

    if (!empty($difficulty)) {
        $where[] = "d.difficulty_level = ?";
        $params[] = $difficulty;
    }

    if (!empty($search)) {
        $where[] = "d.destination_name LIKE ?";
        $params[] = "%{$search}%";
    }

    $sql = _destinationBaseSelect($userId);
    if (!empty($where)) {
        $sql .= " WHERE " . implode(' AND ', $where);
    }
    $sql .= " ORDER BY d.created_at DESC LIMIT {$limit} OFFSET {$offset}";

    $destinations = $db->fetchAll($sql, $params);

    foreach ($destinations as &$dest) {
        _attachImages($db, $dest);
    }

    Response::success(['data' => $destinations]);
}

if ($method === 'GET' && $id !== null) {
    $user = JWT::verifyToken();
    $userId = $user ? (int) $user['user_id'] : null;
    
    $sql = _destinationBaseSelect($userId) . " WHERE d.destination_id = ? LIMIT 1";
    $dest = $db->fetchOne($sql, [$id]);

    if (!$dest) {
        Response::notFound('Destination not found');
    }

    _attachImages($db, $dest);
    Response::success(['data' => $dest]);
}

// POST /destinations/{id}/view - Track a destination view
if ($method === 'POST' && $id !== null) {
    $subAction = $uriParts[2] ?? '';
    if ($subAction === 'view') {
        try {
            $db->update(
                "INSERT INTO view_analytics (destination_id, view_date, view_count)
                 VALUES (?, CURDATE(), 1)
                 ON DUPLICATE KEY UPDATE view_count = view_count + 1",
                [$id]
            );
        } catch (Exception $e) {
            // Silent fail — view tracking is non-critical
        }
        Response::success(['message' => 'View tracked']);
    }
}

// POST /destinations - Create destination (Admin only)
if ($method === 'POST' && $id === null) {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();
    if ($user['role'] !== 'admin')
        Response::forbidden('Admin access required');

    // Supports both JSON and multipart/form-data
    $contentType = $_SERVER['CONTENT_TYPE'] ?? '';
    if (stripos($contentType, 'multipart/form-data') !== false) {
        $data = $_POST;
    } else {
        $raw = file_get_contents('php://input');
        $data = $raw ? (json_decode($raw, true) ?? []) : [];
    }

    if (empty($data['destination_name']))
        Response::validationError(['destination_name' => 'Required']);
    if (empty($data['category_id']))
        Response::validationError(['category_id' => 'Required']);
    if (empty($data['description']))
        Response::validationError(['description' => 'Required']);

    $destId = $db->insert(
        "INSERT INTO destinations
            (destination_name, category_id, difficulty_level, description, duration,
             distance, whatsapp_contact, location_lat, location_lng, address, status, is_verified)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active', 0)",
        [
            trim($data['destination_name']),
            (int) $data['category_id'],
            $data['difficulty_level'] ?? 'Easy',
            trim($data['description']),
            $data['duration'] ?? null,
            $data['distance'] ?? null,
            $data['whatsapp_contact'] ?? null,
            isset($data['location_lat']) ? (float) $data['location_lat'] : null,
            isset($data['location_lng']) ? (float) $data['location_lng'] : null,
            $data['address'] ?? null,
        ]
    );

    // Handle uploaded images
    if (!empty($_FILES['images'])) {
        $uploadDir = dirname(__DIR__, 2) . '/uploads/images/';
        if (!is_dir($uploadDir))
            mkdir($uploadDir, 0755, true);

        $files = $_FILES['images'];
        // Normalize single vs multiple file uploads
        if (!is_array($files['name'])) {
            foreach ($files as $k => $v)
                $files[$k] = [$v];
        }

        $order = 1;
        foreach ($files['name'] as $i => $fname) {
            if ($files['error'][$i] !== UPLOAD_ERR_OK)
                continue;
            $ext = strtolower(pathinfo($fname, PATHINFO_EXTENSION));
            $safe = uniqid('dest_', true) . '.' . $ext;
            if (move_uploaded_file($files['tmp_name'][$i], $uploadDir . $safe)) {
                $db->insert(
                    "INSERT INTO destination_images (destination_id, image_url, is_hero_image, display_order)
                     VALUES (?, ?, ?, ?)",
                    [$destId, 'images/' . $safe, ($order === 1 ? 1 : 0), $order]
                );
                $order++;
            }
        }
    }

    $sql = _destinationBaseSelect() . " WHERE d.destination_id = ? LIMIT 1";
    $dest = $db->fetchOne($sql, [$destId]);
    _attachImages($db, $dest);
    Response::success(['message' => 'Destination created successfully', 'data' => $dest], 201);
}

// PUT /destinations/{id} - Update destination (Admin only)
if (($method === 'PUT' || ($method === 'POST' && ($data['_method'] ?? '') === 'PUT')) && $id !== null) {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();
    if ($user['role'] !== 'admin')
        Response::forbidden('Admin access required');

    $contentType = $_SERVER['CONTENT_TYPE'] ?? '';
    if (stripos($contentType, 'multipart/form-data') !== false) {
        $data = $_POST;
    } else {
        $raw = file_get_contents('php://input');
        $data = $raw ? (json_decode($raw, true) ?? []) : [];
    }

    $fields = [];
    $params = [];
    $map = [
        'destination_name' => 'destination_name',
        'category_id' => 'category_id',
        'difficulty_level' => 'difficulty_level',
        'description' => 'description',
        'duration' => 'duration',
        'distance' => 'distance',
        'whatsapp_contact' => 'whatsapp_contact',
        'location_lat' => 'location_lat',
        'location_lng' => 'location_lng',
        'address' => 'address',
        'status' => 'status',
    ];
    foreach ($map as $input => $col) {
        if (array_key_exists($input, $data)) {
            $fields[] = "$col = ?";
            $params[] = $data[$input];
        }
    }

    if (!empty($fields)) {
        $params[] = $id;
        $db->update("UPDATE destinations SET " . implode(', ', $fields) . " WHERE destination_id = ?", $params);
    }
    // Handle deleted images
    if (!empty($data['deleted_images']) && is_array($data['deleted_images'])) {
        $uploadDir = dirname(__DIR__, 2) . '/';
        foreach ($data['deleted_images'] as $urlToDelete) {
            // Ensure we are extracting the relative path properly
            // e.g. "http://192.168.18.24/TravelTawau/backend/uploads/images/dest_xxxx.jpg"
            // the database usually stores "uploads/images/dest_xxxx.jpg"
            $parts = explode('uploads/images/', $urlToDelete);
            if (count($parts) > 1) {
                $relativePath = 'uploads/images/' . $parts[1];
                $db->delete("DELETE FROM destination_images WHERE destination_id = ? AND image_url = ?", [$id, $relativePath]);
                
                $filePath = $uploadDir . $relativePath;
                if (file_exists($filePath)) {
                    unlink($filePath);
                }
            }
        }
    }

    // Handle new images
    if (!empty($_FILES['images'])) {
        $uploadDir = dirname(__DIR__, 2) . '/uploads/images/';
        if (!is_dir($uploadDir))
            mkdir($uploadDir, 0755, true);
        $files = $_FILES['images'];
        if (!is_array($files['name'])) {
            foreach ($files as $k => $v)
                $files[$k] = [$v];
        }
        $order = (int) ($db->fetchOne("SELECT COALESCE(MAX(display_order),0)+1 AS n FROM destination_images WHERE destination_id=?", [$id])['n'] ?? 1);
        foreach ($files['name'] as $i => $fname) {
            if ($files['error'][$i] !== UPLOAD_ERR_OK)
                continue;
            $ext = strtolower(pathinfo($fname, PATHINFO_EXTENSION));
            $safe = uniqid('dest_', true) . '.' . $ext;
            if (move_uploaded_file($files['tmp_name'][$i], $uploadDir . $safe)) {
                $db->insert(
                    "INSERT INTO destination_images (destination_id, image_url, is_hero_image, display_order)
                     VALUES (?, ?, 0, ?)",
                    [$id, 'images/' . $safe, $order++]
                );
            }
        }
    }

    $sql = _destinationBaseSelect() . " WHERE d.destination_id = ? LIMIT 1";
    $dest = $db->fetchOne($sql, [$id]);
    if (!$dest)
        Response::notFound('Destination not found');
    _attachImages($db, $dest);
    Response::success(['message' => 'Destination updated successfully', 'data' => $dest]);
}

// DELETE /destinations/{id} - Delete destination (Admin only)
if ($method === 'DELETE' && $id !== null) {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();
    if ($user['role'] !== 'admin')
        Response::forbidden('Admin access required');

    $dest = $db->fetchOne("SELECT destination_id FROM destinations WHERE destination_id = ?", [$id]);
    if (!$dest)
        Response::notFound('Destination not found');

    // Delete related images, reviews, bookings first
    $db->delete("DELETE FROM destination_images WHERE destination_id = ?", [$id]);
    $db->delete("DELETE FROM favorites WHERE destination_id = ?", [$id]);
    $db->delete("DELETE FROM destinations WHERE destination_id = ?", [$id]);

    Response::success(['message' => 'Destination deleted successfully']);
}

Response::notFound('Endpoint not found');
