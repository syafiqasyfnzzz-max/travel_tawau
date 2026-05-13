<?php
/**
 * Bookings endpoint
 * Routes:
 *  - POST /bookings             - Create booking (auth required)
 *  - GET /bookings              - Get user's bookings (auth) / all bookings (admin)
 *  - GET /bookings/{id}         - Get booking details (auth)
 *  - PUT /bookings/{id}/cancel  - Cancel booking (auth)
 *  - PUT /bookings/{id}/confirm - Confirm booking (admin)
 *  - PUT /bookings/{id}/complete - Complete booking (admin)
 */

$db = Database::getInstance();
$validator = new Validator();

$id = $uriParts[1] ?? '';
$subAction = $uriParts[2] ?? '';

function _getJsonBodyBookings()
{
    $raw = file_get_contents('php://input');
    if (!$raw)
        return [];
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

function _generateBookingRef()
{
    return 'TW' . strtoupper(substr(md5(uniqid(mt_rand(), true)), 0, 8));
}

// GET /bookings - List bookings
if ($method === 'GET' && empty($id)) {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();

    $page = isset($_GET['page']) ? max(1, (int) $_GET['page']) : 1;
    $limit = 20;
    $offset = ($page - 1) * $limit;

    if ($user['role'] === 'admin') {
        $bookings = $db->fetchAll(
            "SELECT b.*, d.destination_name,
                    (SELECT di.image_url FROM destination_images di WHERE di.destination_id = b.destination_id AND di.is_hero_image = 1 LIMIT 1) AS destination_image
             FROM bookings b
             JOIN destinations d ON b.destination_id = d.destination_id
             ORDER BY b.created_at DESC
             LIMIT ? OFFSET ?",
            [$limit, $offset]
        );
    } else {
        $bookings = $db->fetchAll(
            "SELECT b.*, d.destination_name,
                    (SELECT di.image_url FROM destination_images di WHERE di.destination_id = b.destination_id AND di.is_hero_image = 1 LIMIT 1) AS destination_image
             FROM bookings b
             JOIN destinations d ON b.destination_id = d.destination_id
             WHERE b.user_id = ?
             ORDER BY b.created_at DESC
             LIMIT ? OFFSET ?",
            [$user['user_id'], $limit, $offset]
        );
    }

    foreach ($bookings as &$b) {
        $b['destination_image'] = asset_url($b['destination_image'] ?? null);
    }
    Response::success(['data' => $bookings]);
}
if ($method === 'GET' && is_numeric($id) && empty($subAction)) {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();

    $bookingId = (int) $id;

    $booking = $db->fetchOne(
        "SELECT b.*, d.destination_name,
                (SELECT di.image_url FROM destination_images di WHERE di.destination_id = b.destination_id AND di.is_hero_image = 1 LIMIT 1) AS destination_image
         FROM bookings b
         JOIN destinations d ON b.destination_id = d.destination_id
         WHERE b.booking_id = ?",
        [$bookingId]
    );

    if (!$booking)
        Response::notFound('Booking not found');

    // Non-admin users can only view their own bookings
    if ($user['role'] !== 'admin' && (int) $booking['user_id'] !== (int) $user['user_id']) {
        Response::forbidden();
    }

    $booking['destination_image'] = asset_url($booking['destination_image'] ?? null);
    Response::success(['data' => $booking]);
}

// POST /bookings - Create booking
if ($method === 'POST' && empty($id)) {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();

    $data = _getJsonBodyBookings();

    $validator->required($data, 'destination_id', 'destination ID');
    $validator->required($data, 'booking_date', 'booking date');
    $validator->required($data, 'number_of_people', 'number of people');
    $validator->date($data, 'booking_date');

    if ($validator->fails()) {
        Response::validationError($validator->getErrors());
    }

    $destinationId = (int) $data['destination_id'];
    $bookingDate = $data['booking_date'];
    $numberOfPeople = max(1, (int) $data['number_of_people']);
    $specialRequests = isset($data['special_requests']) ? trim($data['special_requests']) : null;
    $totalPrice = isset($data['total_price']) ? (float) $data['total_price'] : null;

    // Check destination exists
    $dest = $db->fetchOne("SELECT destination_id FROM destinations WHERE destination_id = ?", [$destinationId]);
    if (!$dest)
        Response::notFound('Destination not found');

    $bookingRef = _generateBookingRef();

    $bookingId = $db->insert(
        "INSERT INTO bookings (destination_id, user_id, booking_date, number_of_people, total_price, special_requests, booking_reference)
         VALUES (?, ?, ?, ?, ?, ?, ?)",
        [$destinationId, $user['user_id'], $bookingDate, $numberOfPeople, $totalPrice, $specialRequests, $bookingRef]
    );

    // Create notification
    $db->insert(
        "INSERT INTO notifications (user_id, notification_type, title, message, related_id)
         VALUES (?, 'booking', 'Booking Created', ?, ?)",
        [$user['user_id'], "Your booking $bookingRef has been created and is pending confirmation.", $bookingId]
    );

    Response::success([
        'message' => 'Booking created successfully',
        'data' => [
            'booking_id' => (int) $bookingId,
            'booking_reference' => $bookingRef,
        ]
    ], 201);
}

// PUT /bookings/{id}/cancel
if ($method === 'PUT' && is_numeric($id) && $subAction === 'cancel') {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();

    $bookingId = (int) $id;

    $booking = $db->fetchOne("SELECT * FROM bookings WHERE booking_id = ?", [$bookingId]);
    if (!$booking)
        Response::notFound('Booking not found');

    if ($user['role'] !== 'admin' && (int) $booking['user_id'] !== (int) $user['user_id']) {
        Response::forbidden();
    }

    if ($booking['booking_status'] === 'cancelled') {
        Response::error('Booking is already cancelled');
    }

    $db->update(
        "UPDATE bookings SET booking_status = 'cancelled', cancelled_at = NOW() WHERE booking_id = ?",
        [$bookingId]
    );

    Response::success(['message' => 'Booking cancelled']);
}

// PUT /bookings/{id}/confirm (admin)
if ($method === 'PUT' && is_numeric($id) && $subAction === 'confirm') {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();
    if ($user['role'] !== 'admin')
        Response::forbidden();

    $bookingId = (int) $id;

    $booking = $db->fetchOne("SELECT * FROM bookings WHERE booking_id = ?", [$bookingId]);
    if (!$booking)
        Response::notFound('Booking not found');

    if ($booking['booking_status'] !== 'pending') {
        Response::error('Only pending bookings can be confirmed');
    }

    $db->update(
        "UPDATE bookings SET booking_status = 'confirmed', confirmed_at = NOW() WHERE booking_id = ?",
        [$bookingId]
    );

    // Notify user
    $db->insert(
        "INSERT INTO notifications (user_id, notification_type, title, message, related_id)
         VALUES (?, 'booking', 'Booking Confirmed', ?, ?)",
        [(int) $booking['user_id'], "Your booking {$booking['booking_reference']} has been confirmed!", $bookingId]
    );

    Response::success(['message' => 'Booking confirmed']);
}

// PUT /bookings/{id}/complete (admin)
if ($method === 'PUT' && is_numeric($id) && $subAction === 'complete') {
    $user = JWT::verifyToken();
    if (!$user)
        Response::unauthorized();
    if ($user['role'] !== 'admin')
        Response::forbidden();

    $bookingId = (int) $id;

    $booking = $db->fetchOne("SELECT * FROM bookings WHERE booking_id = ?", [$bookingId]);
    if (!$booking)
        Response::notFound('Booking not found');

    if ($booking['booking_status'] !== 'confirmed') {
        Response::error('Only confirmed bookings can be completed');
    }

    $db->update(
        "UPDATE bookings SET booking_status = 'completed' WHERE booking_id = ?",
        [$bookingId]
    );

    Response::success(['message' => 'Booking marked as completed']);
}

Response::notFound('Endpoint not found');
