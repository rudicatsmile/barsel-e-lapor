<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../models/User.php';
require_once __DIR__ . '/../middleware/jwt.php';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

$rawInput = file_get_contents('php://input');
$input = json_decode($rawInput, true);
if (empty($input)) {
    $input = $_POST;
    if (empty($input)) {
        parse_str($rawInput, $input);
    }
}

$refreshToken = $input['refresh_token'] ?? null;
if (!$refreshToken || !is_string($refreshToken) || trim($refreshToken) === '') {
    http_response_code(400);
    echo json_encode([
        'success' => false,
        'message' => 'Missing refresh_token'
    ]);
    exit;
}

try {
    $payload = JWT::validateRefreshToken($refreshToken);
    if (!$payload) {
        http_response_code(401);
        echo json_encode([
            'success' => false,
            'message' => 'Invalid or expired refresh token'
        ]);
        exit;
    }

    $idt = $payload['idt'] ?? null;
    if (!$idt) {
        http_response_code(401);
        echo json_encode([
            'success' => false,
            'message' => 'Invalid refresh token payload'
        ]);
        exit;
    }

    $database = new Database();
    $db = $database->getConnection();
    $user = new User($db);
    $userData = $user->getUserProfile($idt);

    if (!$userData || (isset($userData['active']) && $userData['active'] !== 'Y')) {
        http_response_code(401);
        echo json_encode([
            'success' => false,
            'message' => 'User not found or inactive'
        ]);
        exit;
    }

    $rememberMe = (bool) ($payload['remember_me'] ?? false);

    $accessTtl = $JWT_ACCESS_EXPIRATION ?? 3600;
    $refreshTtl = $JWT_REFRESH_EXPIRATION ?? (30 * 24 * 3600);
    if (!$rememberMe) {
        $refreshTtl = min($refreshTtl, 7 * 24 * 3600);
    }

    $accessPayload = [
        'idt' => $userData['idt'],
        'username' => $userData['username'],
        'nama' => $userData['nama'],
        'admtype' => $userData['admtype'],
        'kdunit' => $userData['kdunit'],
        'remember_me' => $rememberMe
    ];

    $accessToken = JWT::encodeAccess($accessPayload, $accessTtl);
    $newRefreshToken = JWT::encodeRefresh([
        'idt' => $userData['idt'],
        'username' => $userData['username'],
        'admtype' => $userData['admtype'],
        'kdunit' => $userData['kdunit'],
        'remember_me' => $rememberMe
    ], $refreshTtl);

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'message' => 'Token refreshed',
        'data' => [
            'access_token' => $accessToken,
            'refresh_token' => $newRefreshToken,
            'token_type' => 'Bearer',
            'expires_in' => $accessTtl
        ]
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>
