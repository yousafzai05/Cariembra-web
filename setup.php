<?php
// setup.php - WORKING VERSION
echo "<style>
    body { font-family: Arial, sans-serif; padding: 20px; background: #f5f5f5; }
    .container { max-width: 800px; margin: auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
    .success { color: green; font-weight: bold; }
    .error { color: red; font-weight: bold; }
    .warning { color: orange; font-weight: bold; }
</style>";

echo "<div class='container'>";
echo "<h1 style='color: #FF8A80;'>🚀 CariEmbra Auto-Setup</h1>";
echo "<p>Starting setup at: " . date('Y-m-d H:i:s') . "</p>";

// Database connection
$host = 'localhost';
$dbname = 'cariembra';
$username = 'root';
$password = '';

try {
    // Connect to MySQL server
    $pdo = new PDO("mysql:host=$host", $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $pdo->setAttribute(PDO::MYSQL_ATTR_USE_BUFFERED_QUERY, true);
    
    // Create database if not exists
    $pdo->exec("CREATE DATABASE IF NOT EXISTS $dbname");
    $pdo->exec("USE $dbname");
    echo "<p class='success'>✅ Database '$dbname' created/selected</p>";
    
    // Check if main table exists
    $check = $pdo->query("SHOW TABLES LIKE 'users'")->fetch();
    
    if (!$check) {
        echo "<p>📦 Creating simplified database schema...</p>";
        
        // Read simplified SQL file
        $sqlFile = 'simple-schema.sql';
        if (file_exists($sqlFile)) {
            $sql = file_get_contents($sqlFile);
            
            // Remove DELIMITER statements which cause issues
            $sql = str_replace('DELIMITER $$', '', $sql);
            $sql = str_replace('DELIMITER ;', ';', $sql);
            
            // Split by semicolon
            $queries = explode(';', $sql);
            $successCount = 0;
            $errorCount = 0;
            
            foreach ($queries as $query) {
                $query = trim($query);
                if (!empty($query) && strlen($query) > 5) {
                    try {
                        $pdo->exec($query);
                        $successCount++;
                    } catch(Exception $e) {
                        $errorMsg = $e->getMessage();
                        // Skip duplicate table errors
                        if (strpos($errorMsg, 'already exists') === false && 
                            strpos($errorMsg, 'Duplicate column') === false) {
                            echo "<p class='warning'>⚠️ Note: " . htmlspecialchars(substr($errorMsg, 0, 100)) . "...</p>";
                            $errorCount++;
                        }
                    }
                }
            }
            
            echo "<p class='success'>✅ $successCount SQL commands executed ($errorCount warnings)</p>";
        } else {
            echo "<p class='error'>❌ SQL file not found: $sqlFile</p>";
            echo "<p>Creating basic tables instead...</p>";
            createBasicTables($pdo);
        }
    } else {
        echo "<p class='success'>✅ Database already exists with tables</p>";
    }
    
    // Check and add sample data if needed
    $userCount = $pdo->query("SELECT COUNT(*) as count FROM users")->fetch()['count'];
    if ($userCount < 2) {
        echo "<p>📝 Adding sample data...</p>";
        addSampleData($pdo);
    } else {
        echo "<p class='success'>✅ Sample data already exists ($userCount users)</p>";
    }
    
    // Show database status
    showDatabaseStatus($pdo);
    
    echo "<h2 style='color: green;'>🎉 SETUP COMPLETE!</h2>";
    echo "<div style='margin: 20px 0; padding: 15px; background: #f0f8ff; border-radius: 5px;'>";
    echo "<h3>🔑 Login Credentials:</h3>";
    echo "<p><strong>Customer:</strong> customer@cariembra.com / password123</p>";
    echo "<p><strong>Provider:</strong> provider@cariembra.com / password123</p>";
    echo "<p><strong>Admin:</strong> admin@cariembra.com / password123</p>";
    echo "</div>";
    
    echo "<div style='display: flex; gap: 10px; margin-top: 20px;'>";
    echo "<a href='cariembra.html' style='background: #FF8A80; color: white; padding: 12px 24px; border-radius: 5px; text-decoration: none;'>🏠 Go to Website</a>";
    echo "<a href='database.php' style='background: #4DB6AC; color: white; padding: 12px 24px; border-radius: 5px; text-decoration: none;'>📊 Check Database</a>";
    echo "<a href='process.php' style='background: #2196F3; color: white; padding: 12px 24px; border-radius: 5px; text-decoration: none;'>🔄 Test API</a>";
    echo "</div>";
    
} catch(PDOException $e) {
    echo "<h2 style='color: red;'>❌ Setup Failed</h2>";
    echo "<p>Error: " . $e->getMessage() . "</p>";
    echo "<p>Make sure:</p>";
    echo "<ul>";
    echo "<li>1. MySQL is running in XAMPP (green light)</li>";
    echo "<li>2. You're using port 8080 in URL (localhost:8080)</li>";
    echo "<li>3. Files are in C:\\xampp\\htdocs\\cariembra\\</li>";
    echo "</ul>";
}

echo "</div>";

function createBasicTables($pdo) {
    $tables = [
        "CREATE TABLE IF NOT EXISTS users (
            id INT AUTO_INCREMENT PRIMARY KEY,
            email VARCHAR(255) NOT NULL UNIQUE,
            password_hash VARCHAR(255) NOT NULL,
            full_name VARCHAR(100) NOT NULL,
            phone_number VARCHAR(20),
            role ENUM('customer', 'provider', 'admin') DEFAULT 'customer',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )",
        
        "CREATE TABLE IF NOT EXISTS service_providers (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL UNIQUE,
            business_name VARCHAR(255),
            business_bio TEXT,
            hourly_rate DECIMAL(10, 2),
            is_verified BOOLEAN DEFAULT FALSE,
            average_rating DECIMAL(3, 2) DEFAULT 0.00,
            total_reviews INT DEFAULT 0,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )"
    ];
    
    foreach ($tables as $tableSql) {
        try {
            $pdo->exec($tableSql);
        } catch(Exception $e) {
            echo "<p class='warning'>⚠️ Table creation: " . $e->getMessage() . "</p>";
        }
    }
}

function addSampleData($pdo) {
    $hashed_password = password_hash('password123', PASSWORD_DEFAULT);
    
    $sampleUsers = [
        ['customer@cariembra.com', $hashed_password, 'John Smith', '555-123-4567', 'customer'],
        ['provider@cariembra.com', $hashed_password, 'Sarah Johnson', '555-987-6543', 'provider']
    ];
    
    foreach ($sampleUsers as $user) {
        try {
            $stmt = $pdo->prepare("INSERT IGNORE INTO users (email, password_hash, full_name, phone_number, role) VALUES (?, ?, ?, ?, ?)");
            $stmt->execute($user);
        } catch(Exception $e) {
            echo "<p class='warning'>⚠️ User insert: " . $e->getMessage() . "</p>";
        }
    }
    
    // Add provider profile
    try {
        $stmt = $pdo->prepare("INSERT IGNORE INTO service_providers (user_id, business_name, business_bio, hourly_rate, is_verified, average_rating, total_reviews) 
                               VALUES (2, 'Compassionate Care Inc.', 'Specialized in dementia care with 10+ years experience', 25.00, TRUE, 4.8, 127)");
        $stmt->execute();
        echo "<p class='success'>✅ Added provider profile</p>";
    } catch(Exception $e) {
        echo "<p class='warning'>⚠️ Provider insert: " . $e->getMessage() . "</p>";
    }
}

function showDatabaseStatus($pdo) {
    $tables = ['users', 'service_providers', 'service_categories', 'provider_services', 'bookings', 'reviews'];
    
    echo "<h3>📊 Database Status:</h3>";
    echo "<table border='1' cellpadding='8' cellspacing='0' style='width: 100%; border-collapse: collapse; margin: 10px 0;'>";
    echo "<tr style='background: #4DB6AC; color: white;'><th>Table</th><th>Records</th><th>Status</th></tr>";
    
    foreach ($tables as $table) {
        try {
            $result = $pdo->query("SHOW TABLES LIKE '$table'");
            if ($result->rowCount() > 0) {
                $count = $pdo->query("SELECT COUNT(*) as count FROM $table")->fetch()['count'];
                $status = $count > 0 ? "<span style='color: green;'>✅ $count records</span>" : "<span style='color: orange;'>⚠️ Empty</span>";
                echo "<tr><td>$table</td><td>$count</td><td>$status</td></tr>";
            } else {
                echo "<tr><td>$table</td><td>-</td><td><span style='color: red;'>❌ Missing</span></td></tr>";
            }
        } catch(Exception $e) {
            echo "<tr><td>$table</td><td>-</td><td><span style='color: gray;'>⚠️ Error</span></td></tr>";
        }
    }
    echo "</table>";
}
?>