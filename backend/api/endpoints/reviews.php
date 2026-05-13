<?php
/**
 * Reviews endpoint
 * Routes:
 *  - GET /reviews/{destination_id}  - Get reviews for a destination
 *  - POST /reviews                 - Create a review (auth required)
 *  - GET /reviews/pending          - Get pending reviews (admin)
 *  - PUT /reviews/{id}/approve     - Approve review (admin)
 *  - PUT /reviews/{id}/spam        - Mark as spam (admin)
 *  - DELETE /reviews/{id}          - Delete review (admin)
 */

$db = Database::getInstance();
$validator = new Validator();

$id = $uriParts[1] ?? '';
$subAction = $uriParts[2] ?? '';

function _getJsonBodyReviews()
{
    $raw = file_get_contents('php://input');
    if (!$raw)
        return [];
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

// GET /reviews/pending - Admin: get pending reviews
if ($method === 'GET' && $id === 'pending') {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();
    if ($user['role'] !== 'admin')
        Response::forbidden();

    $reviews = $db->fetchAll(
        "SELECT r.*, u.full_name AS user_name, d.destination_name
         FROM reviews r
         JOIN users u ON r.user_id = u.user_id
         JOIN destinations d ON r.destination_id = d.destination_id
         WHERE r.status = 'pending'
         ORDER BY r.created_at DESC"
    );

    // Attach images
    foreach ($reviews as &$review) {
        $images = $db->fetchAll(
            "SELECT image_url FROM review_images WHERE review_id = ?",
            [$review['review_id']]
        );
        $review['images'] = array_column($images, 'image_url');
    }

    Response::success(['data' => $reviews]);
}

// GET /reviews/{destination_id} - Get reviews for a destination
if ($method === 'GET' && is_numeric($id) && empty($subAction)) {
    $reviews = $db->fetchAll(
        "SELECT r.*, u.full_name AS user_name, u.profile_picture
         FROM reviews r
         JOIN users u ON r.user_id = u.user_id
         WHERE r.destination_id = ? AND r.status = 'approved'
         ORDER BY r.created_at DESC",
        [(int) $id]
    );

    // Attach images
    foreach ($reviews as &$review) {
        $images = $db->fetchAll(
            "SELECT image_url FROM review_images WHERE review_id = ?",
            [$review['review_id']]
        );
        $review['images'] = array_column($images, 'image_url');
    }

    Response::success(['data' => $reviews]);
}

// POST /reviews - Create a review
if ($method === 'POST' && empty($id)) {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();

    $data = _getJsonBodyReviews();

    $validator->required($data, 'destination_id', 'destination ID');
    $validator->required($data, 'rating', 'rating');
    $validator->rating($data, 'rating');

    if ($validator->fails()) {
        Response::validationError($validator->getErrors());
    }

    $destinationId = (int) $data['destination_id'];
    $rating = (int) $data['rating'];
    $reviewText = isset($data['review_text']) ? trim($data['review_text']) : null;

    // Check if destination exists
    $dest = $db->fetchOne("SELECT destination_id FROM destinations WHERE destination_id = ?", [$destinationId]);
    if (!$dest)
        Response::notFound('Destination not found');

    // Check for duplicate review
    $existing = $db->fetchOne(
        "SELECT review_id FROM reviews WHERE destination_id = ? AND user_id = ?",
        [$destinationId, $user['user_id']]
    );
    if ($existing) {
        Response::error('You have already reviewed this destination', 'DUPLICATE', 409);
    }

    // Auto spam detection
    $isSpam = false;
    $spamReason = null;
    if ($reviewText) {
        $spamCheck = Validator::isSpam($reviewText);
        $isSpam = $spamCheck;
        if ($isSpam) {
            $spamReason = 'Automated spam detection';
        }
    }

    $status = $isSpam ? 'spam' : 'pending';

    $reviewId = $db->insert(
        "INSERT INTO reviews (destination_id, user_id, rating, review_text, status, is_spam, spam_reason)
         VALUES (?, ?, ?, ?, ?, ?, ?)",
        [$destinationId, $user['user_id'], $rating, $reviewText, $status, $isSpam ? 1 : 0, $spamReason]
    );

    // Handle image uploads
    if (isset($_FILES['images'])) {
        $uploadDir = '../../uploads/reviews/';
        if (!is_dir($uploadDir)) {
            mkdir($uploadDir, 0777, true);
        }

        $files = $_FILES['images'];
        $count = is_array($files['name']) ? count($files['name']) : 1;

        for ($i = 0; $i < $count; $i++) {
            $tmpName = is_array($files['tmp_name']) ? $files['tmp_name'][$i] : $files['tmp_name'];
            $origName = is_array($files['name']) ? $files['name'][$i] : $files['name'];

            $ext = pathinfo($origName, PATHINFO_EXTENSION);
            $filename = uniqid('review_') . '.' . $ext;
            $filepath = $uploadDir . $filename;

            if (move_uploaded_file($tmpName, $filepath)) {
                $imageUrl = '/TravelTawau/uploads/reviews/' . $filename;
                $db->insert(
                    "INSERT INTO review_images (review_id, image_url) VALUES (?, ?)",
                    [$reviewId, $imageUrl]
                );
            }
        }
    }

    Response::success([
        'message' => $isSpam ? 'Review flagged for moderation' : 'Review submitted for approval',
        'data' => ['review_id' => (int) $reviewId]
    ], 201);
}

// PUT /reviews/{id}/approve - Approve review (admin)
if ($method === 'PUT' && is_numeric($id) && $subAction === 'approve') {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();
    if ($user['role'] !== 'admin')
        Response::forbidden();

    $reviewId = (int) $id;

    $review = $db->fetchOne("SELECT review_id FROM reviews WHERE review_id = ?", [$reviewId]);
    if (!$review)
        Response::notFound('Review not found');

    $db->update(
        "UPDATE reviews SET status = 'approved', moderated_by = ?, moderated_at = NOW() WHERE review_id = ?",
        [$user['user_id'], $reviewId]
    );

    Response::success(['message' => 'Review approved']);
}

// PUT /reviews/{id}/spam - Mark as spam (admin)
if ($method === 'PUT' && is_numeric($id) && $subAction === 'spam') {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();
    if ($user['role'] !== 'admin')
        Response::forbidden();

    $data = _getJsonBodyReviews();
    $reason = isset($data['reason']) ? trim($data['reason']) : 'Marked by admin';

    $reviewId = (int) $id;

    $review = $db->fetchOne("SELECT review_id FROM reviews WHERE review_id = ?", [$reviewId]);
    if (!$review)
        Response::notFound('Review not found');

    $db->update(
        "UPDATE reviews SET status = 'spam', is_spam = 1, spam_reason = ?, moderated_by = ?, moderated_at = NOW()
         WHERE review_id = ?",
        [$reason, $user['user_id'], $reviewId]
    );

    Response::success(['message' => 'Review marked as spam']);
}

// DELETE /reviews/{id} - Delete review (admin)
if ($method === 'DELETE' && is_numeric($id)) {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();
    if ($user['role'] !== 'admin')
        Response::forbidden();

    $reviewId = (int) $id;

    $review = $db->fetchOne("SELECT review_id FROM reviews WHERE review_id = ?", [$reviewId]);
    if (!$review)
        Response::notFound('Review not found');

    $db->delete("DELETE FROM review_images WHERE review_id = ?", [$reviewId]);
    $db->delete("DELETE FROM reviews WHERE review_id = ?", [$reviewId]);

    Response::success(['message' => 'Review deleted']);
}

Response::notFound('Endpoint not found');
