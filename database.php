<?php
// database.php - Simple database test
$host = 'localhost';
$dbname = 'cariembra';
$username = 'root';
$password = '';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname", $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    echo "<h1 style='color: green;'>✅ Database Connected Successfully!</h1>";
    echo "<p>Database: $dbname</p>";
    
    // Show tables
    $tables = $pdo->query("SHOW TABLES")->fetchAll(PDO::FETCH_COLUMN);
    echo "<h3>Tables:</h3><ul>";
    foreach ($tables as $table) {
        echo "<li>$table</li>";
    }
    echo "</ul>";
    
} catch(PDOException $e) {
    echo "<h1 style='color: red;'>❌ Connection failed: " . $e->getMessage() . "</h1>";
}
?>