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

$kdunit = isset($_GET['kdunit']) ? trim((string) $_GET['kdunit']) : '';
$tahun = isset($_GET['tahun']) ? trim((string) $_GET['tahun']) : '';
$periode = isset($_GET['periode']) ? trim((string) $_GET['periode']) : '';

if ($kdunit === '' || $tahun === '' || $periode === '') {
    http_response_code(400);
    echo json_encode([
        'success' => false,
        'message' => 'Parameter kdunit, tahun, dan periode harus diisi'
    ]);
    exit;
}

try {
    $database = new Database();
    $db = $database->getConnection();

    // Query sesuai instruksi: Group by LEFT(kdrekening, 6)
    // Filter NULL values pada kdrekening atau jumlah
    $query = "SELECT LEFT(kdrekening, 6) as kdrekening, SUM(jumlah) as jumlah 
              FROM ta_apbd 
              WHERE kdunit = :kdunit 
                AND periode = :tahun 
                AND apbd = :periode
                AND kdrekening IS NOT NULL 
                AND jumlah IS NOT NULL
              GROUP BY LEFT(kdrekening, 6) 
              ORDER BY LEFT(kdrekening, 6)";

    $stmt = $db->prepare($query);
    $stmt->bindValue(':kdunit', $kdunit);
    $stmt->bindValue(':tahun', $tahun);
    $stmt->bindValue(':periode', $periode);
    $stmt->execute();

    $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Format output
    foreach ($data as &$row) {
        $row['jumlah'] = (float) $row['jumlah'];
        $row['jumlah_formatted'] = number_format($row['jumlah'], 2, ',', '.');
    }

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => $data
    ]);

} catch (Exception $e) {
    error_log("Realisasi APBD Detail API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>