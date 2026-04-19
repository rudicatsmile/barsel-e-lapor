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

// Log request parameters for debugging
error_log("Realisasi APBD Request: " . json_encode($_GET));

$tokenData = JWT::validate();

if (!$tokenData) {
    http_response_code(401);
    echo json_encode([
        'success' => false,
        'message' => 'Unauthorized'
    ]);
    exit;
}

$tahun = isset($_GET['tahun']) ? trim((string) $_GET['tahun']) : '';
$periode = isset($_GET['periode']) ? trim((string) $_GET['periode']) : '';
$page = isset($_GET['page']) ? (int) $_GET['page'] : 1;
$limit = isset($_GET['limit']) ? (int) $_GET['limit'] : 20;
$offset = ($page - 1) * $limit;

if ($tahun === '' || $periode === '') {
    http_response_code(400);
    echo json_encode([
        'success' => false,
        'message' => 'Tahun dan Periode harus diisi'
    ]);
    exit;
}

try {
    $database = new Database();
    $db = $database->getConnection();

    // Log the actual query parameters
    error_log("Query Params - Tahun: '$tahun', Periode: '$periode', Limit: $limit, Offset: $offset");

    $query = "SELECT 
                u.kode as kode_unit,
                u.deskripsi as nama_unit,
                COALESCE(SUM(a.jumlah), 0) as apbd,
                GREATEST(0, (
                    SELECT COALESCE(SUM(CASE WHEN crit = 'D' THEN nilai ELSE 0 END), 0) - 
                           COALESCE(SUM(CASE WHEN crit = 'K' THEN nilai ELSE 0 END), 0)
                    FROM ta_post p
                    WHERE p.kdunit = u.kode AND p.periode = :tahun_post
                )) as realisasi
              FROM ta_unit u
              LEFT JOIN ta_apbd a ON a.kdunit = u.kode
                AND a.periode = :tahun
                AND a.apbd = :periode
              GROUP BY u.kode, u.deskripsi
              ORDER BY u.kode
              LIMIT :limit OFFSET :offset";

    $stmt = $db->prepare($query);
    $stmt->bindValue(':tahun', $tahun);
    $stmt->bindValue(':tahun_post', $tahun);
    $stmt->bindValue(':periode', $periode);
    $stmt->bindValue(':limit', $limit, PDO::PARAM_INT);
    $stmt->bindValue(':offset', $offset, PDO::PARAM_INT);
    $stmt->execute();

    $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Format numbers and add row number
    $no = $offset + 1;
    foreach ($data as &$row) {
        $row['no'] = $no++;
        $row['apbd'] = (float) $row['apbd'];
        $row['apbd_formatted'] = number_format($row['apbd'], 2, ',', '.');

        // Placeholder for realization/unit total
        $row['unit_total'] = (float) $row['realisasi'];
        $row['unit_total_formatted'] = number_format($row['unit_total'], 2, ',', '.');

        // Log if unit is 201
        // if ($row['kode_unit'] == '201') {
        //      error_log("Unit 201 Found. Total: " . $row['apbd']);
        // }
    }

    // Get total count for pagination
    $countQuery = "SELECT COUNT(*) as total FROM ta_unit";
    $stmtCount = $db->prepare($countQuery);
    $stmtCount->execute();
    $total = $stmtCount->fetch(PDO::FETCH_ASSOC)['total'];

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => $data,
        'pagination' => [
            'current_page' => $page,
            'per_page' => $limit,
            'total_items' => (int) $total,
            'total_pages' => ceil($total / $limit)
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