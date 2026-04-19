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
    $page = isset($_GET['page']) ? (int) $_GET['page'] : 1;
    $limit = isset($_GET['limit']) ? (int) $_GET['limit'] : 20;
    $offset = ($page - 1) * $limit;
    $search = isset($_GET['search']) ? $_GET['search'] : '';

    // Prepare search term
    $searchTerm = "%";
    if (!empty($search)) {
        $searchTerm = "%" . $search . "%";
    }

    // Query ta_unit
    $query = "SELECT idt, kode, kodesipd, deskripsi 
              FROM ta_unit 
              WHERE (kode LIKE :search_code OR kodesipd LIKE :search_sipd OR deskripsi LIKE :search_desc) 
              ORDER BY kode 
              LIMIT :limit OFFSET :offset";

    $stmt = $db->prepare($query);
    $stmt->bindParam(":search_code", $searchTerm);
    $stmt->bindParam(":search_sipd", $searchTerm);
    $stmt->bindParam(":search_desc", $searchTerm);
    $stmt->bindParam(":limit", $limit, PDO::PARAM_INT);
    $stmt->bindParam(":offset", $offset, PDO::PARAM_INT);

    $stmt->execute();

    $units = [];
    $no = $offset + 1;
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $units[] = [
            'no' => $no++,
            'id' => $row['idt'],
            'kode' => $row['kode'],
            'kode_sipd' => $row['kodesipd'],
            'deskripsi' => $row['deskripsi']
        ];
    }

    // Get total count for pagination
    $countQuery = "SELECT COUNT(*) as total 
                   FROM ta_unit 
                   WHERE (kode LIKE :search_code OR kodesipd LIKE :search_sipd OR deskripsi LIKE :search_desc)";

    $countStmt = $db->prepare($countQuery);
    $countStmt->bindParam(":search_code", $searchTerm);
    $countStmt->bindParam(":search_sipd", $searchTerm);
    $countStmt->bindParam(":search_desc", $searchTerm);
    $countStmt->execute();
    $totalRow = $countStmt->fetch(PDO::FETCH_ASSOC);
    $total = $totalRow['total'];

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => $units,
        'pagination' => [
            'current_page' => $page,
            'limit' => $limit,
            'total_items' => $total,
            'total_pages' => ceil($total / $limit)
        ]
    ]);

} catch (Exception $e) {
    error_log("Units Admin API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>