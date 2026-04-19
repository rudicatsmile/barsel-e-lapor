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

    // Query ta_payment_jenis
    $query = "SELECT P1.idt, P1.kode, P1.deskripsi as jenis, P2.deskripsi as kelompok 
              FROM ta_payment_jenis P1
              LEFT JOIN ta_payment_kelompok P2 ON P2.kode=P1.kelompok 
              WHERE (P1.kode LIKE :search_code OR P1.deskripsi LIKE :search_desc) 
              ORDER BY P1.kode 
              LIMIT :limit OFFSET :offset";

    $stmt = $db->prepare($query);
    $stmt->bindParam(":search_code", $searchTerm);
    $stmt->bindParam(":search_desc", $searchTerm);
    $stmt->bindParam(":limit", $limit, PDO::PARAM_INT);
    $stmt->bindParam(":offset", $offset, PDO::PARAM_INT);

    $stmt->execute();

    $data = [];
    $no = $offset + 1;
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $data[] = [
            'no' => $no++,
            'id' => $row['idt'],
            'kode' => $row['kode'],
            'jenis' => $row['jenis'],
            'kelompok' => $row['kelompok']
        ];
    }

    // Get total count for pagination
    $countQuery = "SELECT COUNT(*) as total 
                   FROM ta_payment_jenis P1
                   WHERE (P1.kode LIKE :search_code OR P1.deskripsi LIKE :search_desc)";

    $countStmt = $db->prepare($countQuery);
    $countStmt->bindParam(":search_code", $searchTerm);
    $countStmt->bindParam(":search_desc", $searchTerm);
    $countStmt->execute();
    $totalRow = $countStmt->fetch(PDO::FETCH_ASSOC);
    $total = $totalRow['total'];

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => $data,
        'pagination' => [
            'current_page' => $page,
            'limit' => $limit,
            'total_items' => $total,
            'total_pages' => ceil($total / $limit)
        ]
    ]);

} catch (Exception $e) {
    error_log("Jenis SPP/SPM API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>