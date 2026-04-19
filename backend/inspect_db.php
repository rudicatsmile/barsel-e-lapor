<?php
require_once __DIR__ . '/config/database.php';

try {
    $database = new Database();
    $db = $database->getConnection();

    echo "=== Tables ===\n";
    $stmt = $db->query("SHOW TABLES");
    $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    print_r($tables);
    
    // Check if there is any table that looks like a log table
    $logTables = array_filter($tables, function($t) {
        return stripos($t, 'log') !== false || stripos($t, 'history') !== false;
    });
    
    if (!empty($logTables)) {
        foreach ($logTables as $lt) {
            echo "\n=== Structure of $lt ===\n";
            $stmt = $db->query("DESCRIBE $lt");
            $cols = $stmt->fetchAll(PDO::FETCH_ASSOC);
            foreach ($cols as $col) {
                echo $col['Field'] . " (" . $col['Type'] . ")\n";
            }
            
            // Peek at recent logs related to APBD or Dinas Pendidikan (201)
            echo "\n=== Recent entries in $lt (limit 5) ===\n";
            // Try to find columns that might store queries or data
            $stmt = $db->query("SELECT * FROM $lt ORDER BY id DESC LIMIT 5"); 
            // Assuming 'id' exists, if not query will fail, catch block handles it
            try {
                 print_r($stmt->fetchAll(PDO::FETCH_ASSOC));
            } catch (Exception $e) {
                 echo "Could not fetch rows: " . $e->getMessage();
            }
        }
    } else {
        echo "\nNo obvious log tables found. Checking ta_apbd structure again just in case there are audit columns.\n";
        $stmt = $db->query("DESCRIBE ta_apbd");
        $cols = $stmt->fetchAll(PDO::FETCH_ASSOC);
         foreach ($cols as $col) {
                echo $col['Field'] . " (" . $col['Type'] . ")\n";
            }
    }

} catch(PDOException $e) {
    echo "Error: " . $e->getMessage();
}
?>
