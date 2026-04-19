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

    $stmtYear = $db->prepare("SELECT * FROM tb_tahun ORDER BY tahun DESC");
    $stmtYear->execute();
    $yearRows = $stmtYear->fetchAll(PDO::FETCH_ASSOC);

    $years = [];
    foreach ($yearRows as $row) {
        $tahunValue = isset($row['tahun']) ? $row['tahun'] : null;
        if ($tahunValue === null) {
            continue;
        }
        $years[] = [
            'value' => (string) $tahunValue,
            'label' => 'Tahun ' . (string) $tahunValue
        ];
    }

    $stmtPeriod = $db->prepare("SELECT * FROM tb_period");
    $stmtPeriod->execute();
    $periodRows = $stmtPeriod->fetchAll(PDO::FETCH_ASSOC);

    $periods = [];
    foreach ($periodRows as $row) {
        $value = '';
        if (isset($row['kode']) && $row['kode'] !== '') {
            $value = (string) $row['kode'];
        } elseif (isset($row['id']) && $row['id'] !== '') {
            $value = (string) $row['id'];
        } elseif (isset($row['periode']) && $row['periode'] !== '') {
            $value = (string) $row['periode'];
        } elseif (isset($row['period']) && $row['period'] !== '') {
            $value = (string) $row['period'];
        } elseif (!empty($row)) {
            $firstValue = reset($row);
            $value = (string) $firstValue;
        }

        if ($value === '') {
            continue;
        }

        $label = '';
        if (isset($row['deskripsi']) && trim((string) $row['deskripsi']) !== '') {
            $label = trim((string) $row['deskripsi']);
        } elseif (isset($row['nama']) && trim((string) $row['nama']) !== '') {
            $label = trim((string) $row['nama']);
        } elseif (isset($row['periode']) && trim((string) $row['periode']) !== '') {
            $label = 'Periode ' . trim((string) $row['periode']);
        } elseif (isset($row['period']) && trim((string) $row['period']) !== '') {
            $label = 'Periode ' . trim((string) $row['period']);
        } else {
            $label = 'Periode ' . $value;
        }

        $periods[] = [
            'value' => $value,
            'label' => $label
        ];
    }

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [
            'years' => $years,
            'periods' => $periods
        ]
    ]);
} catch (Exception $e) {
    error_log("Realisasi APBD Filters API Error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Internal server error',
        'error' => $e->getMessage()
    ]);
}
?>