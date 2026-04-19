<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/jwt.php';

// Handle CORS preflight
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Authenticate request
$user_data = JWT::validate();
if (!$user_data) {
    http_response_code(401);
    echo json_encode(['success' => false, 'message' => 'Unauthorized']);
    exit();
}
$user_id = $user_data['id'] ?? 0;

// Get query parameters
$page = isset($_GET['page']) ? (int)$_GET['page'] : 1;
$limit = isset($_GET['limit']) ? (int)$_GET['limit'] : 10;
$search = isset($_GET['search']) ? $_GET['search'] : '';
$kode_jenis = isset($_GET['kode_jenis']) ? $_GET['kode_jenis'] : 'S01'; // Default 'S01'

$offset = ($page - 1) * $limit;

try {
    $database = new Database();
    $db = $database->getConnection();

    // Base query conditions
    $conditions = "WHERE kode LIKE :kode_jenis_prefix";
    $params = [':kode_jenis_prefix' => $kode_jenis . '%'];

    // Add search condition if provided
    if (!empty($search)) {
        $conditions .= " AND (kode LIKE :search OR deskripsi LIKE :search_desc)";
        $params[':search'] = "%$search%";
        $params[':search_desc'] = "%$search%";
    }

    // Count total items
    $count_query = "SELECT COUNT(*) as total FROM ta_payment_jenis_rinci $conditions";
    $stmt = $db->prepare($count_query);
    foreach ($params as $key => $value) {
        $stmt->bindValue($key, $value);
    }
    $stmt->execute();
    $total_items = $stmt->fetch(PDO::FETCH_ASSOC)['total'];

    // Fetch data
    $query = "SELECT idt as id, kode, deskripsi 
              FROM ta_payment_jenis_rinci 
              $conditions 
              ORDER BY kode 
              LIMIT :limit OFFSET :offset";
    
    $stmt = $db->prepare($query);
    foreach ($params as $key => $value) {
        $stmt->bindValue($key, $value);
    }
    $stmt->bindValue(':limit', $limit, PDO::PARAM_INT);
    $stmt->bindValue(':offset', $offset, PDO::PARAM_INT);
    $stmt->execute();
    $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Calculate pagination
    $total_pages = ceil($total_items / $limit);

    echo json_encode([
        'success' => true,
        'data' => $data,
        'pagination' => [
            'current_page' => $page,
            'total_pages' => $total_pages,
            'total_items' => $total_items,
            'items_per_page' => $limit
        ]
    ]);

} catch (PDOException $e) {
    error_log("Syarat Kelengkapan API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>