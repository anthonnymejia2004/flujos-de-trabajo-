<?php
$dbPath = 'C:/Users/USUARIO/AppData/Roaming/pharma-sync/database/database.sqlite';
if (!file_exists($dbPath)) {
    die("Database not found at $dbPath\n");
}
$db = new SQLite3($dbPath);
$query = "UPDATE products SET 
    total_units = (COALESCE(stock_boxes, 0) * COALESCE(units_per_box, 1)) + COALESCE(stock_loose, 0),
    stock_units = (COALESCE(stock_boxes, 0) * COALESCE(units_per_box, 1)) + COALESCE(stock_loose, 0)";
$result = $db->exec($query);
if ($result) {
    echo "Successfully updated " . $db->changes() . " products.\n";
} else {
    echo "Error updating products: " . $db->lastErrorMsg() . "\n";
}
$db->close();
