<?php
/**
 * Categories endpoint
 * Routes:
 *  - GET /categories
 */

$db = Database::getInstance();

if ($method === 'GET') {
    $categories = $db->fetchAll(
        "SELECT category_id, category_name, category_icon, description, created_at
         FROM categories
         ORDER BY category_name ASC"
    );

    Response::success(['data' => $categories]);
}

Response::notFound('Endpoint not found');
