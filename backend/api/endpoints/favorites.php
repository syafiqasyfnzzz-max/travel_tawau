<?php
/**
 * Favorites endpoint
 * Routes:
 *  - GET /favorites              - Get user's favorites (auth)
 *  - POST /favorites             - Add favorite (auth)
 *  - DELETE /favorites/{dest_id} - Remove favorite (auth)
 *  - GET /favorites/check/{dest_id} - Check if favorited (auth)
 */

$db = Database::getInstance();

$id = $uriParts[1] ?? '';
$subId = $uriParts[2] ?? '';

function _getJsonBodyFavorites()
{
    $raw = file_get_contents('php://input');
    if (!$raw)
        return [];
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

// All favorites endpoints require auth
$user = JWT::verifyToken();
if (!$user)
    Response::unauthorized();

// GET /favorites - Get user's favorites
if ($method === 'GET' && empty($id)) {
    $favorites = $db->fetchAll(
        "SELECT d.*, c.category_name, c.category_icon,
                COALESCE((SELECT AVG(r.rating) FROM reviews r WHERE r.destination_id = d.destination_id AND r.status = 'approved'), 0) AS average_rating,
                COALESCE((SELECT COUNT(*) FROM reviews r WHERE r.destination_id = d.destination_id AND r.status = 'approved'), 0) AS total_reviews,
                (SELECT di.image_url FROM destination_images di WHERE di.destination_id = d.destination_id ORDER BY di.is_hero_image DESC, di.display_order ASC LIMIT 1) AS hero_image,
                1 AS is_favorite
         FROM favorites f
         JOIN destinations d ON f.destination_id = d.destination_id
         JOIN categories c ON d.category_id = c.category_id
         WHERE f.user_id = ?
         ORDER BY f.created_at DESC",
        [$user['user_id']]
    );

    // Attach images
    foreach ($favorites as &$dest) {
        $images = $db->fetchAll(
            "SELECT image_url FROM destination_images WHERE destination_id = ? ORDER BY is_hero_image DESC, display_order ASC",
            [$dest['destination_id']]
        );
        $dest['images'] = array_map('asset_url', array_column($images, 'image_url'));
    }

    Response::success(['data' => $favorites]);
}

// GET /favorites/check/{destination_id} - Check if destination is favorited
if ($method === 'GET' && $id === 'check' && is_numeric($subId)) {
    $destinationId = (int) $subId;

    $fav = $db->fetchOne(
        "SELECT favorite_id FROM favorites WHERE user_id = ? AND destination_id = ?",
        [$user['user_id'], $destinationId]
    );

    Response::success(['data' => ['is_favorite' => $fav ? true : false]]);
}

// POST /favorites - Add favorite
if ($method === 'POST' && empty($id)) {
    $data = _getJsonBodyFavorites();

    if (!isset($data['destination_id'])) {
        Response::validationError(['destination_id' => 'Destination ID is required']);
    }

    $destinationId = (int) $data['destination_id'];

    // Check destination exists
    $dest = $db->fetchOne("SELECT destination_id FROM destinations WHERE destination_id = ?", [$destinationId]);
    if (!$dest)
        Response::notFound('Destination not found');

    // Check if already favorited
    $existing = $db->fetchOne(
        "SELECT favorite_id FROM favorites WHERE user_id = ? AND destination_id = ?",
        [$user['user_id'], $destinationId]
    );
    if ($existing) {
        Response::error('Already in favorites', 'DUPLICATE', 409);
    }

    $db->insert(
        "INSERT INTO favorites (user_id, destination_id) VALUES (?, ?)",
        [$user['user_id'], $destinationId]
    );

    Response::success(['message' => 'Added to favorites'], 201);
}

// DELETE /favorites/{destination_id} - Remove favorite
if ($method === 'DELETE' && is_numeric($id)) {
    $destinationId = (int) $id;

    $deleted = $db->delete(
        "DELETE FROM favorites WHERE user_id = ? AND destination_id = ?",
        [$user['user_id'], $destinationId]
    );

    if ($deleted === 0) {
        Response::notFound('Favorite not found');
    }

    Response::success(['message' => 'Removed from favorites']);
}

Response::notFound('Endpoint not found');
