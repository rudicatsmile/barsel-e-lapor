<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/jwt.php';
require_once __DIR__ . '/../models/User.php';

// Handle CORS preflight
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Set headers
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

// Validate JWT token
$tokenData = JWT::validate();

if (!$tokenData) {
    http_response_code(401);
    echo json_encode([
        'success' => false,
        'message' => 'Unauthorized'
    ]);
    exit;
}

try {
    // Initialize database
    $database = new Database();
    $db = $database->getConnection();

    // Initialize user model
    $user = new User($db);

    // Get user profile
    // Note: User model uses 'idt' as primary key based on User.php
    $userProfile = $user->getUserProfile($tokenData['idt']);

    if (!$userProfile) {
        http_response_code(404);
        echo json_encode([
            'success' => false,
            'message' => 'User not found'
        ]);
        exit;
    }

    // Fetch SKPD/Unit data
    // Assuming 'kdunit' in user table maps to 'kode' in ta_unit table
    $kdunit = $userProfile['kdunit'];
    $skpdData = null;

    if ($kdunit) {
        $query = "SELECT kode, kodesipd, deskripsi, nm_kepala, nip_kepala, jbt_kepala, pkt_kepala, nm_bendahara, nip_bendahara, jbt_bendahara, pkt_bendahara, nm_ppk, nip_ppk, jbt_ppk, pkt_ppk, notelpona, notelponb, alamat FROM ta_unit WHERE kode = :kdunit LIMIT 1";
        $stmt = $db->prepare($query);
        $stmt->bindParam(":kdunit", $kdunit);
        $stmt->execute();

        if ($stmt->rowCount() > 0) {
            $skpdData = $stmt->fetch(PDO::FETCH_ASSOC);
        }
    }

    // Prepare response data
    $response = [
        'success' => true,
        'data' => [
            'user' => [
                'id' => $userProfile['idt'],
                'username' => $userProfile['username'],
                'nama' => $userProfile['nama'],
                'kdunit' => $userProfile['kdunit'],
                'role' => $userProfile['admtype'] // Assuming admtype is role
            ],
            'skpd' => $skpdData
        ]
    ];

    http_response_code(200);
    echo json_encode($response);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>