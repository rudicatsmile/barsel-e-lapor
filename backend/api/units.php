<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/jwt.php';

// Handle CORS preflight
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Set headers
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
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

    // Get parameters
    $search = isset($_GET['search']) ? $_GET['search'] : '';
    $limit = isset($_GET['limit']) ? (int) $_GET['limit'] : 20;

    // Prepare search term
    $searchTerm = "%";
    if (!empty($search)) {
        $searchTerm = "%" . $search . "%";
    }

    // Query ta_unit
    // Columns: kode, deskripsi
    $query = "SELECT kode, deskripsi 
              FROM ta_unit 
              WHERE (kode LIKE :search_code OR deskripsi LIKE :search_desc) 
              ORDER BY kode 
              LIMIT :limit";

    $stmt = $db->prepare($query);
    $stmt->bindParam(":search_code", $searchTerm);
    $stmt->bindParam(":search_desc", $searchTerm);
    $stmt->bindParam(":limit", $limit, PDO::PARAM_INT);

    $stmt->execute();

    $units = [];
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $units[] = [
            'kode' => $row['kode'],
            'deskripsi' => $row['deskripsi']
        ];
    }

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => $units
    ]);

} catch (Exception $e) {
    error_log("Units API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>