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

  // Relasi kdrekening (popup) -> ta_rekngaji.kdrekening untuk menampilkan nmrekening.
  $query = "SELECT 
                a.kdrekening as kdrekening,
                COALESCE(r.nmrekening, '') as nmrekening,
                CASE WHEN r.kdrekening IS NULL THEN 0 ELSE 1 END as is_valid,
                a.pagu as jumlah,
                COALESCE(b.realisasi, 0) as realisasi,
                CASE 
                  WHEN a.pagu > 0 THEN (COALESCE(b.realisasi, 0) / a.pagu) * 100
                  ELSE 0
                END as prosentase_realisasi
              FROM (
                SELECT 
                  LEFT(kdrekening, 6) as kdrekening,
                  SUM(jumlah) as pagu
                FROM ta_apbd
                WHERE kdunit = :kdunit
                  AND periode = :tahun
                  AND apbd = :periode
                  AND kdrekening IS NOT NULL
                  AND jumlah IS NOT NULL
                GROUP BY LEFT(kdrekening, 6)
              ) a
              LEFT JOIN ta_rekngaji r ON r.kdrekening = a.kdrekening
              LEFT JOIN (
                SELECT
                  LEFT(p2.kdbelanja, 6) as kdrekening,
                  SUM(p2.nilaibelanja) as realisasi
                FROM ta_payment_upload p1
                INNER JOIN ta_payment_upload_belanja p2
                  ON p2.referensi = p1.referensi
                WHERE p1.kdunit = :kdunit_belanja
                  AND p1.periode = :tahun_belanja
                  AND p2.kdbelanja IS NOT NULL
                  AND p2.nilaibelanja IS NOT NULL
                GROUP BY LEFT(p2.kdbelanja, 6)
              ) b ON b.kdrekening = a.kdrekening
              ORDER BY a.kdrekening";

  $stmt = $db->prepare($query);
  $stmt->bindValue(':kdunit', $kdunit);
  $stmt->bindValue(':tahun', $tahun);
  $stmt->bindValue(':periode', $periode);
  $stmt->bindValue(':kdunit_belanja', $kdunit);
  $stmt->bindValue(':tahun_belanja', $tahun);
  $stmt->execute();

  $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

  foreach ($data as &$row) {
    $row['is_valid'] = (int) $row['is_valid'];
    $row['nmrekening'] = (string) ($row['nmrekening'] ?? '');
    $row['jumlah'] = (float) $row['jumlah'];
    $row['realisasi'] = (float) $row['realisasi'];
    $row['prosentase_realisasi'] = (float) $row['prosentase_realisasi'];

    $row['jumlah_formatted'] = number_format($row['jumlah'], 2, ',', '.');
    $row['realisasi_formatted'] = number_format($row['realisasi'], 2, ',', '.');
    $row['prosentase_realisasi_formatted'] = number_format($row['prosentase_realisasi'], 2, '.', '');
  }

  http_response_code(200);
  echo json_encode([
    'success' => true,
    'data' => $data
  ]);
} catch (Exception $e) {
  error_log("Realisasi Belanja Detail API Error: " . $e->getMessage());
  http_response_code(500);
  echo json_encode([
    'success' => false,
    'message' => 'Internal server error',
    'error' => $e->getMessage()
  ]);
}
?>