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

    // Initialize user model
    $user = new User($db);
    $userProfile = $user->getUserProfile($tokenData['idt']);

    if (!$userProfile) {
        http_response_code(404);
        echo json_encode([
            'success' => false,
            'message' => 'User not found'
        ]);
        exit;
    }

    // Get parameters
    $page = isset($_GET['page']) ? (int) $_GET['page'] : 1;
    $limit = isset($_GET['limit']) ? (int) $_GET['limit'] : 20;
    $offset = ($page - 1) * $limit;
    $search = isset($_GET['search']) ? $_GET['search'] : '';
    $periode = isset($_GET['year']) ? $_GET['year'] : date('Y');

    // Determine kdunit
    $kdunit = $userProfile['kdunit'];
    if (isset($_GET['kdunit']) && $userProfile['admtype'] <= 1) {
        $kdunit = $_GET['kdunit'];
    }

    // Determine kdprogram
    $kdprogram = isset($_GET['kdprogram']) ? $_GET['kdprogram'] : '';
    // Logic from sipd_kegiatan_data.php: if ($Kdpr=='0.00.00'){$Kdpr="";}
    if ($kdprogram == '0.00.00') {
        $kdprogram = '';
    }

    // Prepare search term
    $searchTerm = "%";
    if (!empty($search)) {
        $searchTerm = "%" . $search . "%";
    }

    // Prepare kdprogram filter
    $kdprogramLike = "%";
    if (!empty($kdprogram)) {
        $kdprogramLike = $kdprogram . "%";
    }

    // Query ta_apbd
    $query = "SELECT MIN(idt) as idt, kdkegiatan, nmkegiatan, nmsubunit, nmprogram 
              FROM ta_apbd 
              WHERE kdunit = :kdunit 
              AND kdkegiatan LIKE :kdprogram 
              AND periode = :periode 
              AND (kdkegiatan LIKE :search_code OR nmkegiatan LIKE :search_name) 
              GROUP BY kdkegiatan, nmkegiatan, nmsubunit, nmprogram 
              ORDER BY kdkegiatan 
              LIMIT :limit OFFSET :offset";

    $stmt = $db->prepare($query);
    $stmt->bindParam(":kdunit", $kdunit);
    $stmt->bindParam(":kdprogram", $kdprogramLike);
    $stmt->bindParam(":periode", $periode);
    $stmt->bindParam(":search_code", $searchTerm);
    $stmt->bindParam(":search_name", $searchTerm);
    $stmt->bindParam(":limit", $limit, PDO::PARAM_INT);
    $stmt->bindParam(":offset", $offset, PDO::PARAM_INT);

    $stmt->execute();

    $kegiatanList = [];
    $no = $offset + 1;

    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $kegiatanList[] = [
            'no' => $no++,
            'id' => $row['idt'],
            'kode' => $row['kdkegiatan'],
            'kegiatan' => strtoupper((string)$row['nmkegiatan']),
            'sub_unit' => ucwords(strtolower((string)$row['nmsubunit'])),
            'program' => ucwords(strtolower((string)$row['nmprogram'])) // Only used if kdprogram is empty in logic, but we send it anyway
        ];
    }

    // Get total count for pagination
    $countQuery = "SELECT COUNT(DISTINCT kdkegiatan, nmkegiatan, nmsubunit, nmprogram) as total 
                   FROM ta_apbd 
                   WHERE kdunit = :kdunit 
                   AND kdkegiatan LIKE :kdprogram 
                   AND periode = :periode 
                   AND (kdkegiatan LIKE :search_code OR nmkegiatan LIKE :search_name)";

    $countStmt = $db->prepare($countQuery);
    $countStmt->bindParam(":kdunit", $kdunit);
    $countStmt->bindParam(":kdprogram", $kdprogramLike);
    $countStmt->bindParam(":periode", $periode);
    $countStmt->bindParam(":search_code", $searchTerm);
    $countStmt->bindParam(":search_name", $searchTerm);
    $countStmt->execute();
    $totalRow = $countStmt->fetch(PDO::FETCH_ASSOC);
    $total = $totalRow['total'];

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => $kegiatanList,
        'pagination' => [
            'current_page' => $page,
            'limit' => $limit,
            'total_items' => $total,
            'total_pages' => ceil($total / $limit)
        ]
    ]);

} catch (Exception $e) {
    error_log("Kegiatan API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>