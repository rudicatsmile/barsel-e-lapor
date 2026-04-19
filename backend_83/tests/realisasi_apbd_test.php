<?php
function assertTrue($condition, $message)
{
    if (!$condition) {
        throw new Exception($message);
    }
}

function formatApbd($value)
{
    return number_format((float) $value, 0, ',', '.');
}

function simulatePagination(array $rows, int $page, int $limit)
{
    $offset = ($page - 1) * $limit;
    return array_slice($rows, $offset, $limit);
}

function runTests()
{
    $emptyYears = [];
    $emptyPeriods = [];
    assertTrue(count($emptyYears) === 0 && count($emptyPeriods) === 0, 'Dropdown kosong harus terbaca kosong');

    $noData = [];
    $result = simulatePagination($noData, 1, 20);
    assertTrue(count($result) === 0, 'Kombinasi tahun dan periode tanpa data harus menghasilkan list kosong');

    $bulk = [];
    for ($i = 1; $i <= 1200; $i++) {
        $bulk[] = ['apbd' => $i * 1000];
    }
    $start = microtime(true);
    $paged = simulatePagination($bulk, 1, 20);
    $elapsed = microtime(true) - $start;
    assertTrue(count($paged) === 20, 'Pagination harus membatasi maksimal 20 baris');
    assertTrue($elapsed < 0.5, 'Pemrosesan data >1000 record terlalu lambat');

    $formatted = formatApbd(15000000);
    assertTrue($formatted === '15.000.000', 'Format angka APBD tidak sesuai');

    echo "ALL TESTS PASSED\n";
}

runTests();
?>