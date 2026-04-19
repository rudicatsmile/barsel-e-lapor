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
    $periode = isset($_GET['year']) ? $_GET['year'] : date('Y'); // Default to current year

    // Determine kdunit
    $kdunit = $userProfile['kdunit'];
    // Allow admin to override kdunit (assuming admtype 1 is admin)
    if (isset($_GET['kdunit']) && $userProfile['admtype'] <= 1) {
        $kdunit = $_GET['kdunit'];
    }

    // Logic from sipd_program_data.php:
    // if ($Kdun=='000'){$Kdun="%";}
    if ($kdunit == '000' || empty($kdunit)) {
        $kdunit = "%";
    }

    // Prepare search term
    $searchTerm = "%";
    if (!empty($search)) {
        $searchTerm = "%" . $search . "%";
    }

    // Query ta_apbd
    // Columns: idt, kdprogram, kdsubunit, nmprogram, nmsubunit
    $query = "SELECT MIN(idt) as idt, kdprogram, kdsubunit, nmprogram, nmsubunit 
              FROM ta_apbd 
              WHERE kdunit LIKE :kdunit 
              AND periode = :periode 
              AND (kdprogram LIKE :search_code OR nmprogram LIKE :search_name) 
              GROUP BY kdprogram, kdsubunit, nmprogram, nmsubunit 
              ORDER BY kdprogram 
              LIMIT :limit OFFSET :offset";

    $stmt = $db->prepare($query);
    $stmt->bindParam(":kdunit", $kdunit);
    $stmt->bindParam(":periode", $periode);
    $stmt->bindParam(":search_code", $searchTerm);
    $stmt->bindParam(":search_name", $searchTerm);
    $stmt->bindParam(":limit", $limit, PDO::PARAM_INT);
    $stmt->bindParam(":offset", $offset, PDO::PARAM_INT);

    $stmt->execute();

    $programs = [];
    $no = $offset + 1;

    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $programs[] = [
            'no' => $no++,
            'id' => $row['idt'],
            'kode' => $row['kdprogram'],
            'unit_sipd' => $row['kdsubunit'],
            'program' => $row['nmprogram'],
            'sub_program' => ucwords(strtolower((string)$row['nmsubunit']))
        ];
    }

    // Get total count for pagination
    $countQuery = "SELECT COUNT(DISTINCT kdprogram, kdsubunit, nmprogram, nmsubunit) as total 
                   FROM ta_apbd 
                   WHERE kdunit LIKE :kdunit 
                   AND periode = :periode 
                   AND (kdprogram LIKE :search_code OR nmprogram LIKE :search_name)";

    $countStmt = $db->prepare($countQuery);
    $countStmt->bindParam(":kdunit", $kdunit);
    $countStmt->bindParam(":periode", $periode);
    $countStmt->bindParam(":search_code", $searchTerm);
    $countStmt->bindParam(":search_name", $searchTerm);
    $countStmt->execute();
    $totalRow = $countStmt->fetch(PDO::FETCH_ASSOC);
    $total = $totalRow['total'];

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => $programs,
        'pagination' => [
            'current_page' => $page,
            'limit' => $limit,
            'total_items' => $total,
            'total_pages' => ceil($total / $limit)
        ]
    ]);

} catch (Exception $e) {
    error_log("Program API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>