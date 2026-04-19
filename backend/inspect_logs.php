<?php
require_once __DIR__ . '/config/database.php';

try {
    $database = new Database();
    $db = $database->getConnection();

    // Inspect ta_user_log_activity
    echo "=== Structure of ta_user_log_activity ===\n";
    $stmt = $db->query("DESCRIBE ta_user_log_activity");
    $cols = $stmt->fetchAll(PDO::FETCH_ASSOC);
    foreach ($cols as $col) {
        echo $col['Field'] . " (" . $col['Type'] . ")\n";
    }

    // Inspect ta_apbd again for column names
    echo "\n=== Structure of ta_apbd ===\n";
    $stmt = $db->query("DESCRIBE ta_apbd");
    $cols = $stmt->fetchAll(PDO::FETCH_ASSOC);
    foreach ($cols as $col) {
        echo $col['Field'] . " (" . $col['Type'] . ")\n";
    }

    // Check content of ta_user_log_activity
    echo "\n=== Recent entries in ta_user_log_activity (limit 5) ===\n";
    // Check if 'idt' or 'id' exists
    $pk = 'id';
    $stmt = $db->query("SHOW COLUMNS FROM ta_user_log_activity LIKE 'idt'");
    if ($stmt->fetch()) {
        $pk = 'idt';
    }
    
    $stmt = $db->query("SELECT * FROM ta_user_log_activity ORDER BY $pk DESC LIMIT 5");
    print_r($stmt->fetchAll(PDO::FETCH_ASSOC));

} catch(PDOException $e) {
    echo "Error: " . $e->getMessage();
}
?>
