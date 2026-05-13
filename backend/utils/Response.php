<?php
/**
 * API Response Helper Class
 * Standardizes API responses
 */

class Response
{

    /**
     * Send success response
     * @param array $data
     * @param int $statusCode
     */
    public static function success($data = [], $statusCode = 200)
    {
        http_response_code($statusCode);
        header('Content-Type: application/json');

        $response = array_merge(['success' => true], $data);

        echo json_encode($response, JSON_PRETTY_PRINT);
        exit;
    }

    /**
     * Send error response
     * @param string $message
     * @param string $code
     * @param int $statusCode
     */
    public static function error($message, $code = 'ERROR', $statusCode = 400)
    {
        http_response_code($statusCode);
        header('Content-Type: application/json');

        echo json_encode([
            'success' => false,
            'error' => [
                'code' => $code,
                'message' => $message
            ]
        ], JSON_PRETTY_PRINT);
        exit;
    }

    /**
     * Send unauthorized response
     * @param string $message
     */
    public static function unauthorized($message = 'Unauthorized access')
    {
        self::error($message, 'UNAUTHORIZED', 401);
    }

    /**
     * Send forbidden response
     * @param string $message
     */
    public static function forbidden($message = 'Access forbidden')
    {
        self::error($message, 'FORBIDDEN', 403);
    }

    /**
     * Send not found response
     * @param string $message
     */
    public static function notFound($message = 'Resource not found')
    {
        self::error($message, 'NOT_FOUND', 404);
    }

    /**
     * Send validation error response
     * @param array $errors
     */
    public static function validationError($errors)
    {
        http_response_code(422);
        header('Content-Type: application/json');

        echo json_encode([
            'success' => false,
            'error' => [
                'code' => 'VALIDATION_ERROR',
                'message' => 'Validation failed',
                'errors' => $errors
            ]
        ], JSON_PRETTY_PRINT);
        exit;
    }

    /**
     * Send server error response
     * @param string $message
     */
    public static function serverError($message = 'Internal server error')
    {
        self::error($message, 'SERVER_ERROR', 500);
    }

    /**
     * Send paginated response
     * @param array $data
     * @param int $total
     * @param int $page
     * @param int $limit
     */
    public static function paginated($data, $total, $page, $limit)
    {
        self::success([
            'data' => $data,
            'pagination' => [
                'current_page' => (int) $page,
                'per_page' => (int) $limit,
                'total_items' => (int) $total,
                'total_pages' => ceil($total / $limit)
            ]
        ]);
    }
}

?>