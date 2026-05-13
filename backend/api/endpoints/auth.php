<?php
/**
 * Auth endpoint
 * Routes:
 *  - POST /auth/login
 *  - POST /auth/register
 *  - POST /auth/forgot-password (stub)
 *  - POST /auth/reset-password  (stub)
 */

$db = Database::getInstance();
$validator = new Validator();

$action = $uriParts[1] ?? '';

function _getJsonBody()
{
    $raw = file_get_contents('php://input');
    if (!$raw)
        return [];
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

if ($method === 'POST' && $action === 'login') {
    $data = _getJsonBody();

    $validator = new Validator();
    $validator->required($data, 'email', 'email');
    $validator->required($data, 'password', 'password');
    $validator->required($data, 'role', 'role');
    $validator->email($data, 'email');

    if ($validator->fails()) {
        Response::validationError($validator->getErrors());
    }

    $email = strtolower(trim($data['email']));
    $password = (string) $data['password'];
    $role = (string) $data['role'];

    $user = $db->fetchOne(
        "SELECT user_id, email, password, full_name, phone_number, role, profile_picture, created_at, updated_at, is_active
         FROM users
         WHERE email = ?
         LIMIT 1",
        [$email]
    );

    if (!$user) {
        Response::unauthorized('Invalid email or password');
    }

    if (!(bool) $user['is_active']) {
        Response::forbidden('Account is disabled');
    }

    if ($user['role'] !== $role) {
        Response::forbidden('Role does not match this account');
    }

    if (!password_verify($password, $user['password'])) {
        Response::unauthorized('Invalid email or password');
    }

    // Update last login
    try {
        $db->update("UPDATE users SET last_login = NOW() WHERE user_id = ?", [$user['user_id']]);
    } catch (Exception $e) {
        // ignore
    }

    $token = JWT::encode([
        'user_id' => (int) $user['user_id'],
        'role' => $user['role'],
        'email' => $user['email'],
    ]);

    unset($user['password']);

    Response::success([
        'data' => [
            'token' => $token,
            'user' => $user,
        ],
        'message' => 'Login successful'
    ]);
}

if ($method === 'POST' && $action === 'register') {
    $data = _getJsonBody();

    $validator = new Validator();
    $validator->required($data, 'email', 'email');
    $validator->required($data, 'password', 'password');
    $validator->required($data, 'full_name', 'full name');
    $validator->email($data, 'email');
    $validator->min($data, 'password', 6, 'password');

    if ($validator->fails()) {
        Response::validationError($validator->getErrors());
    }

    $email = strtolower(trim($data['email']));
    $passwordHash = password_hash((string) $data['password'], PASSWORD_BCRYPT);
    $fullName = trim((string) $data['full_name']);
    $phone = isset($data['phone_number']) ? trim((string) $data['phone_number']) : null;
    $role = isset($data['role']) ? (string) $data['role'] : 'tourist';

    if (!in_array($role, ['tourist', 'admin'], true)) {
        Response::validationError(['role' => 'Role must be tourist or admin']);
    }

    $existing = $db->fetchOne("SELECT user_id FROM users WHERE email = ? LIMIT 1", [$email]);
    if ($existing) {
        Response::error('Email already exists', 'DUPLICATE', 409);
    }

    $userId = $db->insert(
        "INSERT INTO users (email, password, full_name, phone_number, role) VALUES (?, ?, ?, ?, ?)",
        [$email, $passwordHash, $fullName, $phone, $role]
    );

    Response::success([
        'message' => 'Registration successful',
        'data' => ['user_id' => (int) $userId]
    ], 201);
}

if ($method === 'POST' && ($action === 'forgot-password' || $action === 'reset-password')) {
    // Not implemented yet (email + tokens)
    Response::success(['message' => 'Not implemented yet']);
}

Response::notFound('Endpoint not found');
