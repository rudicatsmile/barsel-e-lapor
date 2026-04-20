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

$tahun = isset($_GET['tahun']) ? trim((string) $_GET['tahun']) : '';
$periode = isset($_GET['periode']) ? trim((string) $_GET['periode']) : '';
$page = isset($_GET['page']) ? (int) $_GET['page'] : 1;
$limit = isset($_GET['limit']) ? (int) $_GET['limit'] : 40;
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

    $query_old = "SELECT 
                u.kode as kode_unit,
                u.deskripsi as nama_unit,
                COALESCE(SUM(a.jumlah), 0) as apbd,
                GREATEST(0, COALESCE(b.realisasi, 0)) as realisasi
              FROM ta_unit u
              LEFT JOIN ta_apbd a ON a.kdunit = u.kode
                AND a.periode = :tahun
                AND a.apbd = :periode
              LEFT JOIN (
                SELECT 
                  MID(referensi, LOCATE('.', referensi) + 1, 3) as kdunit,
                  MID(referensi, LOCATE('.', referensi, LOCATE('.', referensi) + 1) + 1, 4) as periode,
                  SUM(nilaibelanja) as realisasi
                FROM ta_payment_upload_belanja
                WHERE referensi IS NOT NULL
                  AND nilaibelanja IS NOT NULL
                  AND LENGTH(referensi) >= 13
                  AND MID(referensi, LOCATE('.', referensi) + 1, 3) REGEXP '^[0-9]{3}$'
                  AND MID(referensi, LOCATE('.', referensi, LOCATE('.', referensi) + 1) + 1, 4) REGEXP '^[0-9]{4}$'
                  AND MID(referensi, LOCATE('.', referensi, LOCATE('.', referensi) + 1) + 1, 4) = :tahun_belanja
                GROUP BY kdunit, periode
              ) b ON b.kdunit = u.kode
              GROUP BY u.kode, u.deskripsi
              ORDER BY u.kode
              LIMIT :limit OFFSET :offset";

    $query = "SELECT 
                u.kode as kode_unit,
                u.deskripsi as nama_unit,
                COALESCE(SUM(a.jumlah), 0) as apbd,
                GREATEST(0, COALESCE(b.realisasi, 0)) as realisasi
              FROM ta_unit u
              LEFT JOIN ta_apbd a ON a.kdunit = u.kode
                AND a.periode = :tahun
                AND a.apbd = :periode
              LEFT JOIN (
                SELECT 
                    SUBSTRING_INDEX(SUBSTRING_INDEX(referensi, '.', 5), '.', -4) AS kdunit,
                    SUBSTRING_INDEX(SUBSTRING_INDEX(referensi, '.', 6), '.', -1) AS periode,
                  SUM(nilaibelanja) as realisasi
                FROM ta_payment_upload_belanja
                WHERE referensi IS NOT NULL
                  AND nilaibelanja IS NOT NULL
                  AND LENGTH(referensi) >= 13
                  AND MID(referensi,17,4) = :tahun_belanja
                GROUP BY kdunit, periode
              ) b ON b.kdunit = u.kode
              GROUP BY u.kode, u.deskripsi
              ORDER BY u.kode
              LIMIT :limit OFFSET :offset";

    $stmt = $db->prepare($query);
    $stmt->bindValue(':tahun', $tahun);
    $stmt->bindValue(':periode', $periode);
    $stmt->bindValue(':tahun_belanja', $tahun);
    $stmt->bindValue(':limit', $limit, PDO::PARAM_INT);
    $stmt->bindValue(':offset', $offset, PDO::PARAM_INT);
    $stmt->execute();

    $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $no = $offset + 1;
    foreach ($data as &$row) {
        $row['no'] = $no++;
        $row['apbd'] = (float) $row['apbd'];
        $row['apbd_formatted'] = number_format($row['apbd'], 2, ',', '.');

        $row['unit_total'] = (float) $row['realisasi'];
        $row['unit_total_formatted'] = number_format($row['unit_total'], 2, ',', '.');
    }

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
    error_log("Realisasi Belanja API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
