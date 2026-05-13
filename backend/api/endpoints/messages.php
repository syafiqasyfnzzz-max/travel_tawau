<?php
/**
 * Messages endpoint
 * Routes:
 *  - GET /messages              - Get user's messages (auth)
 *  - POST /messages             - Send message (auth)
 *  - GET /messages/{id}         - Get message thread (auth)
 *  - PUT /messages/{id}/read    - Mark as read (auth)
 */

$db = Database::getInstance();
$validator = new Validator();

$id = $uriParts[1] ?? '';
$subAction = $uriParts[2] ?? '';

function _getJsonBodyMessages()
{
    $raw = file_get_contents('php://input');
    if (!$raw)
        return [];
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

// All messages endpoints require auth
$user = JWT::verifyToken();
if (!$user)
    Response::unauthorized();

// GET /messages - Get conversations
if ($method === 'GET' && empty($id)) {
    $messages = $db->fetchAll(
        "SELECT m.*,
                s.full_name AS sender_name, s.profile_picture AS sender_picture,
                r.full_name AS receiver_name, r.profile_picture AS receiver_picture,
                d.destination_name
         FROM messages m
         JOIN users s ON m.sender_id = s.user_id
         JOIN users r ON m.receiver_id = r.user_id
         LEFT JOIN destinations d ON m.destination_id = d.destination_id
         WHERE m.sender_id = ? OR m.receiver_id = ?
         ORDER BY m.created_at DESC",
        [$user['user_id'], $user['user_id']]
    );

    Response::success(['data' => $messages]);
}

// GET /messages/{id} - Get message thread
if ($method === 'GET' && is_numeric($id)) {
    $messageId = (int) $id;

    $message = $db->fetchOne(
        "SELECT m.*,
                s.full_name AS sender_name, s.profile_picture AS sender_picture,
                r.full_name AS receiver_name, r.profile_picture AS receiver_picture
         FROM messages m
         JOIN users s ON m.sender_id = s.user_id
         JOIN users r ON m.receiver_id = r.user_id
         WHERE m.message_id = ?",
        [$messageId]
    );

    if (!$message)
        Response::notFound('Message not found');

    // Verify user is sender or receiver
    if (
        (int) $message['sender_id'] !== (int) $user['user_id'] &&
        (int) $message['receiver_id'] !== (int) $user['user_id'] &&
        $user['role'] !== 'admin'
    ) {
        Response::forbidden();
    }

    // Get replies
    $replies = $db->fetchAll(
        "SELECT m.*, u.full_name AS sender_name, u.profile_picture AS sender_picture
         FROM messages m
         JOIN users u ON m.sender_id = u.user_id
         WHERE m.parent_message_id = ?
         ORDER BY m.created_at ASC",
        [$messageId]
    );

    $message['replies'] = $replies;

    Response::success(['data' => $message]);
}

// POST /messages - Send message
if ($method === 'POST' && empty($id)) {
    $data = _getJsonBodyMessages();

    $validator->required($data, 'receiver_id', 'receiver ID');
    $validator->required($data, 'message_text', 'message');

    if ($validator->fails()) {
        Response::validationError($validator->getErrors());
    }

    $receiverId = (int) $data['receiver_id'];
    $messageText = trim($data['message_text']);
    $subject = isset($data['subject']) ? trim($data['subject']) : null;
    $destinationId = isset($data['destination_id']) ? (int) $data['destination_id'] : null;
    $parentId = isset($data['parent_message_id']) ? (int) $data['parent_message_id'] : null;

    // Verify receiver exists
    $receiver = $db->fetchOne("SELECT user_id FROM users WHERE user_id = ?", [$receiverId]);
    if (!$receiver)
        Response::notFound('Receiver not found');

    $msgId = $db->insert(
        "INSERT INTO messages (sender_id, receiver_id, destination_id, subject, message_text, parent_message_id)
         VALUES (?, ?, ?, ?, ?, ?)",
        [$user['user_id'], $receiverId, $destinationId, $subject, $messageText, $parentId]
    );

    // Notify receiver
    $senderName = $db->fetchOne("SELECT full_name FROM users WHERE user_id = ?", [$user['user_id']]);
    $db->insert(
        "INSERT INTO notifications (user_id, notification_type, title, message, related_id)
         VALUES (?, 'message', 'New Message', ?, ?)",
        [$receiverId, "New message from " . ($senderName['full_name'] ?? 'Unknown'), $msgId]
    );

    Response::success([
        'message' => 'Message sent',
        'data' => ['message_id' => (int) $msgId]
    ], 201);
}

// PUT /messages/{id}/read - Mark as read
if ($method === 'PUT' && is_numeric($id) && $subAction === 'read') {
    $messageId = (int) $id;

    $message = $db->fetchOne(
        "SELECT message_id, receiver_id FROM messages WHERE message_id = ?",
        [$messageId]
    );

    if (!$message)
        Response::notFound('Message not found');

    if ((int) $message['receiver_id'] !== (int) $user['user_id']) {
        Response::forbidden();
    }

    $db->update(
        "UPDATE messages SET is_read = 1, read_at = NOW() WHERE message_id = ?",
        [$messageId]
    );

    Response::success(['message' => 'Message marked as read']);
}

Response::notFound('Endpoint not found');
