<?php
/**
 * Search endpoint
 * Routes:
 *  - GET /search?q=query&category=id&difficulty=level - Search destinations
 */

$db = Database::getInstance();

$query = isset($_GET['q']) ? trim($_GET['q']) : '';
$categoryId = isset($_GET['category']) ? (int) $_GET['category'] : null;
$difficulty = isset($_GET['difficulty']) ? trim($_GET['difficulty']) : null;
$page = isset($_GET['page']) ? max(1, (int) $_GET['page']) : 1;
$limit = 20;
$offset = ($page - 1) * $limit;

if ($method !== 'GET') {
    Response::error('Method not allowed', 'METHOD_NOT_ALLOWED', 405);
}

$where = [];
$params = [];

if (!empty($query)) {
    $where[] = "(d.destination_name LIKE ? OR d.description LIKE ? OR d.address LIKE ?)";
    $searchTerm = "%{$query}%";
    $params[] = $searchTerm;
    $params[] = $searchTerm;
    $params[] = $searchTerm;
}

if ($categoryId) {
    $where[] = "d.category_id = ?";
    $params[] = $categoryId;
}

if ($difficulty && in_array($difficulty, ['Easy', 'Medium', 'Hard'])) {
    $where[] = "d.difficulty_level = ?";
    $params[] = $difficulty;
}

$whereClause = !empty($where) ? 'WHERE ' . implode(' AND ', $where) : '';

$sql = "SELECT d.*, c.category_name, c.category_icon,
               COALESCE(AVG(r.rating), 0) AS average_rating,
               COUNT(DISTINCT r.review_id) AS total_reviews,
               (SELECT di.image_url FROM destination_images di
                WHERE di.destination_id = d.destination_id
                ORDER BY di.is_hero_image DESC, di.display_order ASC LIMIT 1) AS hero_image
        FROM destinations d
        JOIN categories c ON d.category_id = c.category_id
        LEFT JOIN reviews r ON d.destination_id = r.destination_id AND r.status = 'approved'
        {$whereClause}
        GROUP BY d.destination_id
        ORDER BY average_rating DESC, d.created_at DESC
        LIMIT ? OFFSET ?";

$params[] = $limit;
$params[] = $offset;

$results = $db->fetchAll($sql, $params);

// Attach images
foreach ($results as &$dest) {
    $dest['hero_image'] = asset_url($dest['hero_image'] ?? null);
    $images = $db->fetchAll(
        "SELECT image_url FROM destination_images WHERE destination_id = ? ORDER BY is_hero_image DESC, display_order ASC",
        [$dest['destination_id']]
    );
    $dest['images'] = array_map('asset_url', array_column($images, 'image_url'));
}

// Count total
$countSql = "SELECT COUNT(DISTINCT d.destination_id) AS total
             FROM destinations d
             JOIN categories c ON d.category_id = c.category_id
             LEFT JOIN reviews r ON d.destination_id = r.destination_id AND r.status = 'approved'
             {$whereClause}";
$countParams = array_slice($params, 0, count($params) - 2); // Remove limit/offset
$total = $db->fetchOne($countSql, $countParams);

Response::success([
    'data' => $results,
    'pagination' => [
        'current_page' => $page,
        'per_page' => $limit,
        'total' => (int) ($total['total'] ?? 0),
        'total_pages' => ceil(($total['total'] ?? 0) / $limit),
    ]
]);
