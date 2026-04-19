<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../config/database.php';
require_once __DIR__ . '/../middleware/jwt.php';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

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
    $database = new Database();
    $db = $database->getConnection();

    $page = isset($_GET['page']) ? (int) $_GET['page'] : 1;
    $limit = isset($_GET['limit']) ? (int) $_GET['limit'] : 20;
    $tahun = isset($_GET['tahun']) ? trim((string) $_GET['tahun']) : '';
    $periode = isset($_GET['periode']) ? trim((string) $_GET['periode']) : '';

    if ($page < 1) {
        $page = 1;
    }
    if ($limit < 1) {
        $limit = 20;
    }
    if ($limit > 20) {
        $limit = 20;
    }

    if ($tahun === '' || $periode === '') {
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => 'Filter tahun dan periode wajib diisi'
        ]);
        exit;
    }

    $offset = ($page - 1) * $limit;

    $countQuery = "SELECT COUNT(*) as total FROM ta_unit";
    $countStmt = $db->prepare($countQuery);
    $countStmt->execute();
    $totalRow = $countStmt->fetch(PDO::FETCH_ASSOC);
    $total = isset($totalRow['total']) ? (int) $totalRow['total'] : 0;

    $query = "SELECT 
                u.kode as kode_unit,
                u.deskripsi as nama_unit,
                COALESCE(SUM(a.jumlah), 0) as apbd_total
              FROM ta_unit u
              LEFT JOIN ta_apbd a ON a.kdunit = u.kode
                AND a.periode = :tahun
                AND a.apbd = :periode
              GROUP BY u.kode, u.deskripsi
              ORDER BY u.kode
              LIMIT :limit OFFSET :offset";

    $stmt = $db->prepare($query);
    $stmt->bindParam(':tahun', $tahun);
    $stmt->bindParam(':periode', $periode);
    $stmt->bindParam(':limit', $limit, PDO::PARAM_INT);
    $stmt->bindParam(':offset', $offset, PDO::PARAM_INT);
    $stmt->execute();

    $items = [];
    $no = $offset + 1;
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $apbdValue = isset($row['apbd_total']) ? (float) $row['apbd_total'] : 0;
        $items[] = [
            'no' => $no++,
            'kode_unit' => (string) $row['kode_unit'],
            'nama_unit' => (string) $row['nama_unit'],
            'apbd' => $apbdValue,
            'apbd_formatted' => number_format($apbdValue, 0, ',', '.'),
            'unit_total' => $apbdValue,
            'unit_total_formatted' => number_format($apbdValue, 0, ',', '.')
        ];
    }

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => $items,
        'pagination' => [
            'current_page' => $page,
            'limit' => $limit,
            'total_items' => $total,
            'total_pages' => $limit > 0 ? ceil($total / $limit) : 0
        ]
    ]);
} catch (Exception $e) {
    error_log("Realisasi APBD API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>