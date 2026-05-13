<?php
/**
 * Notifications endpoint
 * Routes:
 *  - GET /notifications              - Get user's notifications (auth)
 *  - PUT /notifications/{id}/read    - Mark as read (auth)
 *  - PUT /notifications/read-all     - Mark all as read (auth)
 *  - DELETE /notifications/{id}      - Delete notification (auth)
 */

$db = Database::getInstance();

$id = $uriParts[1] ?? '';
$subAction = $uriParts[2] ?? '';

// All notifications endpoints require auth
$user = JWT::verifyToken();
if (!$user)
    Response::unauthorized();

// GET /notifications - Get user's notifications
if ($method === 'GET' && empty($id)) {
    $page = isset($_GET['page']) ? max(1, (int) $_GET['page']) : 1;
    $limit = 20;
    $offset = ($page - 1) * $limit;

    $notifications = $db->fetchAll(
        "SELECT * FROM notifications
         WHERE user_id = ?
         ORDER BY created_at DESC
         LIMIT ? OFFSET ?",
        [$user['user_id'], $limit, $offset]
    );

    $unreadCount = $db->fetchOne(
        "SELECT COUNT(*) AS count FROM notifications WHERE user_id = ? AND is_read = 0",
        [$user['user_id']]
    );

    Response::success([
        'data' => $notifications,
        'unread_count' => (int) ($unreadCount['count'] ?? 0),
    ]);
}

// PUT /notifications/read-all - Mark all as read
if ($method === 'PUT' && $id === 'read-all') {
    $db->update(
        "UPDATE notifications SET is_read = 1 WHERE user_id = ? AND is_read = 0",
        [$user['user_id']]
    );

    Response::success(['message' => 'All notifications marked as read']);
}

// PUT /notifications/{id}/read - Mark single as read
if ($method === 'PUT' && is_numeric($id) && $subAction === 'read') {
    $notifId = (int) $id;

    $notif = $db->fetchOne(
        "SELECT notification_id FROM notifications WHERE notification_id = ? AND user_id = ?",
        [$notifId, $user['user_id']]
    );
    if (!$notif)
        Response::notFound('Notification not found');

    $db->update(
        "UPDATE notifications SET is_read = 1 WHERE notification_id = ?",
        [$notifId]
    );

    Response::success(['message' => 'Notification marked as read']);
}

// DELETE /notifications/{id} - Delete notification
if ($method === 'DELETE' && is_numeric($id)) {
    $notifId = (int) $id;

    $notif = $db->fetchOne(
        "SELECT notification_id FROM notifications WHERE notification_id = ? AND user_id = ?",
        [$notifId, $user['user_id']]
    );
    if (!$notif)
        Response::notFound('Notification not found');

    $db->delete("DELETE FROM notifications WHERE notification_id = ?", [$notifId]);

    Response::success(['message' => 'Notification deleted']);
}

Response::notFound('Endpoint not found');
