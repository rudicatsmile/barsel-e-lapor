<?php
// Database configuration
$DB_HOST = 'localhost';
$DB_NAME = 'bb_perbendaharaan_digiped';
$DB_USER = 'root';
$DB_PASS = '';
$DB_PORT = '3306';

// JWT configuration
$JWT_SECRET = 'your-secret-key-here';
$JWT_ACCESS_EXPIRATION = 3600; // 1 hour
$JWT_REFRESH_SECRET = 'your-refresh-secret-key-here';
$JWT_REFRESH_EXPIRATION = 30 * 24 * 3600; // 30 days

// API configuration
$API_VERSION = 'v1';
$API_BASE_URL = '/mobile/backend_83/api';

// CORS configuration
$CORS_ORIGIN = '*';
$CORS_METHODS = 'GET, POST, PUT, DELETE, OPTIONS';
$CORS_HEADERS = 'Content-Type, Authorization, X-Requested-With';

// Error reporting
error_reporting(E_ALL);
ini_set('display_errors', 1);
ini_set('log_errors', 1);
ini_set('error_log', __DIR__ . '/../logs/api_error.log');

// Set timezone
date_default_timezone_set('Asia/Jakarta');

// Helper functions
function sendJsonResponse($data, $statusCode = 200)
{
    http_response_code($statusCode);
    header('Content-Type: application/json');
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With');

    echo json_encode($data);
    exit;
}

function validateRequiredFields($data, $requiredFields)
{
    $missing = [];
    foreach ($requiredFields as $field) {
        if (!isset($data[$field]) || empty(trim($data[$field]))) {
            $missing[] = $field;
        }
    }

    if (!empty($missing)) {
        sendJsonResponse([
            'success' => false,
            'message' => 'Missing required fields',
            'data' => ['missing_fields' => $missing]
        ], 400);
    }
}

function sanitizeInput($data)
{
    if (is_array($data)) {
        return array_map('sanitizeInput', $data);
    }
    return htmlspecialchars(strip_tags(trim($data)));
}

function generateRandomString($length = 32)
{
    return bin2hex(random_bytes($length / 2));
}

function hashPassword($password)
{
    return password_hash($password, PASSWORD_BCRYPT);
}

function verifyPassword($password, $hash)
{
    return password_verify($password, $hash);
}
?>
