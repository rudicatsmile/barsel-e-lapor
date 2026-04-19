<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../models/User.php';
require_once __DIR__ . '/../middleware/jwt.php';

// Handle CORS preflight
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Set headers
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

// Get request data
$rawInput = file_get_contents('php://input');
$input = json_decode($rawInput, true);

// Fallback to $_POST if JSON decode fails (e.g. form-urlencoded request)
if (empty($input)) {
    $input = $_POST;
    // If still empty, try parsing raw input manually
    if (empty($input)) {
        parse_str($rawInput, $input);
    }
}

// Log input for debugging (mask password)
$debugInput = $input;
if (isset($debugInput['password'])) {
    $debugInput['password'] = '********';
}
error_log("Processed Input: " . print_r($debugInput, true));

// Validate required fields
$requiredFields = ['username', 'password'];
$missingFields = [];

foreach ($requiredFields as $field) {
    if (!isset($input[$field]) || empty(trim($input[$field]))) {
        $missingFields[] = $field;
    }
}

if (!empty($missingFields)) {
    http_response_code(400);
    echo json_encode([
        'success' => false,
        'message' => 'Missing required fields',
        'data' => ['missing_fields' => $missingFields]
    ]);
    exit;
}

// Sanitize input
$username = filter_var(trim($input['username']), FILTER_SANITIZE_STRING);
// Do not trim password to match legacy login_.php behavior which takes raw input
$password = $input['password'];
$rememberMe = isset($input['remember_me']) ? (bool) $input['remember_me'] : false;

try {
    // Initialize database
    $database = new Database();
    $db = $database->getConnection();

    // Initialize user model
    $user = new User($db);

    // Find user by username
    $userData = $user->findByUsername($username);
    error_log("Attempting login for username: " . $username);

    if (!$userData) {
        error_log("Login failed: User not found for username: " . $username);
        http_response_code(401);
        echo json_encode([
            'success' => false,
            'message' => 'Invalid username or password'
        ]);
        exit;
    }

    // Verify password
    // Method from login_.php: base64_encode(base64_encode(addslashes($password)))
    // Note: addslashes is used in the legacy login_.php before encoding, so we must replicate it
    // to match the stored "hash" (which is just double base64 encoded string).

    $passwordValid = false;
    $inputPasswordEscaped = addslashes($password);
    $doubleBase64 = base64_encode(base64_encode($inputPasswordEscaped));

    error_log("User found. ID: " . $userData['idt']);
    // error_log("Hash from DB: " . $userData['password']); // Security: Be careful logging hashes
    // error_log("Computed double base64: " . $doubleBase64);

    if ($doubleBase64 === $userData['password']) {
        $passwordValid = true;
        error_log("Password verified using double base64 (legacy method)");
    } elseif (password_verify($password, $userData['password'])) {
        $passwordValid = true;
        error_log("Password verified using password_verify (bcrypt)");
    } elseif (md5($password) === $userData['password']) {
        $passwordValid = true;
        error_log("Password verified using md5");
    } elseif ($password === $userData['password']) {
        $passwordValid = true;
        error_log("Password verified using plain text comparison");
    } else {
        error_log("Password mismatch. Input password: " . $password); // CAUTION: Only for debugging, remove in production!
    }

    if (!$passwordValid) {
        error_log("Login failed: Password mismatch for username: " . $username);
        http_response_code(401);
        echo json_encode([
            'success' => false,
            'message' => 'Invalid username or password'
        ]);
        exit;
    }

    // Check user status (active column)
    // Active = 'Y', Inactive = 'N'
    if (isset($userData['active']) && $userData['active'] !== 'Y') {
        error_log("Login failed: Account is inactive (active='" . $userData['active'] . "') for username: " . $username);
        http_response_code(403);
        echo json_encode([
            'success' => false,
            'message' => 'Account is inactive'
        ]);
        exit;
    }

    // Update last login (optional)
    $user->updateLastLogin($userData['idt']);

    // Generate JWT token
    $tokenPayload = [
        'idt' => $userData['idt'],
        'username' => $userData['username'],
        'nama' => $userData['nama'],
        'admtype' => $userData['admtype'],
        'kdunit' => $userData['kdunit'],
        'remember_me' => $rememberMe
    ];
    $accessTtl = $JWT_ACCESS_EXPIRATION ?? 3600;
    $refreshTtl = $JWT_REFRESH_EXPIRATION ?? (30 * 24 * 3600);
    if (!$rememberMe) {
        $refreshTtl = min($refreshTtl, 7 * 24 * 3600);
    }

    $accessToken = JWT::encodeAccess($tokenPayload, $accessTtl);
    $refreshToken = JWT::encodeRefresh([
        'idt' => $userData['idt'],
        'username' => $userData['username'],
        'admtype' => $userData['admtype'],
        'kdunit' => $userData['kdunit'],
        'remember_me' => $rememberMe
    ], $refreshTtl);

    // Get user profile for response data
    $profile = $user->getUserProfile($userData['idt']);
    if (!$profile) {
        $profile = [];
    }

    // Return success response
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'message' => 'Login successful',
        'data' => [
            'token' => $accessToken,
            'access_token' => $accessToken,
            'refresh_token' => $refreshToken,
            'token_type' => 'Bearer',
            'expires_in' => $accessTtl,
            'user' => [
                'idt' => $userData['idt'],
                'username' => $userData['username'],
                'nama' => $userData['nama'],
                'admtype' => $userData['admtype'],
                'kdunit' => $userData['kdunit'],
                'active' => $userData['active']
            ],
            'remember_me' => $rememberMe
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
