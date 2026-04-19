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

    $periods = [
        [
            'value' => '0',
            'label' => 'APBD Murni'
        ],
        [
            'value' => '1',
            'label' => 'APBD Perubahan'
        ]
    ];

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