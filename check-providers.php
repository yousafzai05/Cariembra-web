<?php
// check-providers.php - Fixed version
$host = 'localhost';
$dbname = 'cariembra';
$username = 'root';
$password = '';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname", $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    echo "<style>
        body { font-family: Arial, sans-serif; padding: 20px; background: #f5f5f5; }
        .container { max-width: 1000px; margin: auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
        .success { color: green; font-weight: bold; }
        .error { color: red; font-weight: bold; }
        .info { color: #2196F3; }
        table { border-collapse: collapse; width: 100%; margin: 10px 0; }
        th { background: #4DB6AC; color: white; padding: 10px; }
        td { border: 1px solid #ddd; padding: 8px; }
        .btn { display: inline-block; padding: 10px 15px; background: #FF8A80; color: white; border-radius: 5px; text-decoration: none; margin: 5px; }
    </style>";
    
    echo "<div class='container'>";
    echo "<h1 style='color: #FF8A80;'>🔍 CariEmbra Database Debug</h1>";
    
    // Check what tables exist
    $tables = $pdo->query("SHOW TABLES")->fetchAll(PDO::FETCH_COLUMN);
    echo "<h3>📊 Database has " . count($tables) . " tables</h3>";
    
    // Check service_providers specifically
    if (in_array('service_providers', $tables)) {
        echo "<p class='success'>✅ Found service_providers table</p>";
        $providers = $pdo->query("SELECT * FROM service_providers")->fetchAll();
        
        if (count($providers) > 0) {
            echo "<p>Found " . count($providers) . " providers:</p>";
            echo "<table>";
            echo "<tr><th>ID</th><th>Business Name</th><th>User ID</th><th>Hourly Rate</th><th>Verified</th><th>Rating</th></tr>";
            foreach ($providers as $provider) {
                echo "<tr>";
                echo "<td>{$provider['id']}</td>";
                echo "<td><strong>{$provider['business_name']}</strong></td>";
                echo "<td>{$provider['user_id']}</td>";
                echo "<td>\${$provider['hourly_rate']}</td>";
                echo "<td>" . ($provider['is_verified'] ? '✅ Yes' : '❌ No') . "</td>";
                echo "<td>⭐ {$provider['average_rating']} ({$provider['total_reviews']} reviews)</td>";
                echo "</tr>";
            }
            echo "</table>";
        } else {
            echo "<p class='error'>❌ service_providers table is EMPTY!</p>";
            
            echo "<h3>➕ Let's fix this:</h3>";
            
            // First, check user_roles and users tables
            echo "<h4>Step 1: Check user roles</h4>";
            $roles = $pdo->query("SELECT * FROM user_roles")->fetchAll();
            echo "<table>";
            echo "<tr><th>ID</th><th>Role Name</th><th>Description</th></tr>";
            foreach ($roles as $role) {
                echo "<tr><td>{$role['id']}</td><td>{$role['role_name']}</td><td>{$role['description']}</td></tr>";
            }
            echo "</table>";
            
            echo "<h4>Step 2: Check existing users</h4>";
            $users = $pdo->query("SELECT u.id, u.email, u.full_name, ur.role_name FROM users u JOIN user_roles ur ON u.role_id = ur.id")->fetchAll();
            echo "<p>Found " . count($users) . " users:</p>";
            echo "<table>";
            echo "<tr><th>ID</th><th>Name</th><th>Email</th><th>Role</th></tr>";
            foreach ($users as $user) {
                echo "<tr>";
                echo "<td>{$user['id']}</td>";
                echo "<td>{$user['full_name']}</td>";
                echo "<td>{$user['email']}</td>";
                echo "<td>{$user['role_name']}</td>";
                echo "</tr>";
            }
            echo "</table>";
            
            echo "<h4>Step 3: Add sample providers</h4>";
            
            // Check for provider users
            $providerUsers = $pdo->query("SELECT u.id, u.email, u.full_name FROM users u JOIN user_roles ur ON u.role_id = ur.id WHERE ur.role_name = 'provider'")->fetchAll();
            
            if (count($providerUsers) > 0) {
                echo "<p class='info'>Found " . count($providerUsers) . " provider users. Adding them to service_providers...</p>";
                
                foreach ($providerUsers as $user) {
                    // Check if provider already exists for this user
                    $check = $pdo->prepare("SELECT id FROM service_providers WHERE user_id = ?");
                    $check->execute([$user['id']]);
                    
                    if (!$check->fetch()) {
                        // Insert provider
                        $business_name = $user['full_name'] . "'s Care Services";
                        $stmt = $pdo->prepare("INSERT INTO service_providers (user_id, business_name, business_bio, hourly_rate, is_verified, average_rating, total_reviews) 
                                              VALUES (?, ?, ?, ?, ?, ?, ?)");
                        
                        $hourly_rate = rand(20, 35); // Random rate between 20-35
                        $rating = rand(35, 50) / 10; // Random rating 3.5-5.0
                        $reviews = rand(10, 200);
                        
                        $stmt->execute([
                            $user['id'],
                            $business_name,
                            "Professional care services by " . $user['full_name'],
                            $hourly_rate,
                            true,
                            $rating,
                            $reviews
                        ]);
                        
                        echo "<p class='success'>✅ Added provider for {$user['full_name']} (\${$hourly_rate}/hr, ⭐{$rating})</p>";
                    }
                }
                
                // Also add some extra sample providers
                addSampleProviders($pdo);
                
            } else {
                echo "<p class='error'>❌ No provider users found! Creating sample data...</p>";
                
                // Create provider user
                $hashed_password = password_hash('provider123', PASSWORD_DEFAULT);
                $stmt = $pdo->prepare("INSERT INTO users (email, password_hash, full_name, role_id) VALUES (?, ?, ?, 2)");
                $stmt->execute(['sample@provider.com', $hashed_password, 'Sample Provider']);
                $provider_user_id = $pdo->lastInsertId();
                
                // Add provider profile
                $stmt = $pdo->prepare("INSERT INTO service_providers (user_id, business_name, business_bio, hourly_rate, is_verified, average_rating, total_reviews) 
                                      VALUES (?, ?, ?, ?, ?, ?, ?)");
                $stmt->execute([
                    $provider_user_id,
                    'Sample Care Services',
                    'Professional sample care provider for testing',
                    25.00,
                    true,
                    4.5,
                    50
                ]);
                
                echo "<p class='success'>✅ Created sample provider user and profile</p>";
                
                // Add more sample providers
                addSampleProviders($pdo);
            }
            
            // Refresh to show new providers
            echo "<script>setTimeout(() => location.reload(), 2000);</script>";
        }
    } else {
        echo "<p class='error'>❌ service_providers table doesn't exist!</p>";
        echo "<p>Run setup.php first!</p>";
    }
    
    // Test the API
    echo "<h3>🔗 Test API Endpoints:</h3>";
    echo "<a href='process.php?action=get_providers' class='btn' target='_blank'>🔄 Test /get_providers</a>";
    echo "<a href='process.php' class='btn' style='background: #2196F3;' target='_blank'>📋 All API Endpoints</a>";
    
    echo "<h3>🏠 Quick Links:</h3>";
    echo "<a href='cariembra.html' class='btn' style='background: #4DB6AC;'>🏠 Go to Website</a>";
    echo "<a href='database.php' class='btn' style='background: #9C27B0;'>📊 Database Status</a>";
    
    echo "</div>";
    
} catch(PDOException $e) {
    echo "<div class='container'>";
    echo "<h2 style='color: red;'>❌ Database Error</h2>";
    echo "<p>Error: " . $e->getMessage() . "</p>";
    echo "<p>Debug info:</p>";
    echo "<pre>" . print_r($e->errorInfo, true) . "</pre>";
    echo "<a href='setup.php' class='btn' style='background: red;'>Run Setup Again</a>";
    echo "</div>";
}

function addSampleProviders($pdo) {
    $sampleProviders = [
        [
            'business_name' => 'Compassionate Care Inc.',
            'business_bio' => 'Specialized in dementia care with 10+ years experience',
            'hourly_rate' => 25.00,
            'rating' => 4.8,
            'reviews' => 127
        ],
        [
            'business_name' => 'Happy Hearts Care',
            'business_bio' => 'Early childhood education specialist',
            'hourly_rate' => 22.00,
            'rating' => 4.9,
            'reviews' => 89
        ],
        [
            'business_name' => 'Family First Care',
            'business_bio' => 'Certified special needs caregiver',
            'hourly_rate' => 28.00,
            'rating' => 4.7,
            'reviews' => 63
        ]
    ];
    
    // First get or create a user for providers
    $user_id = 2; // Assuming user_id 2 is a provider
    
    foreach ($sampleProviders as $provider) {
        $stmt = $pdo->prepare("INSERT IGNORE INTO service_providers (user_id, business_name, business_bio, hourly_rate, is_verified, average_rating, total_reviews) 
                              VALUES (?, ?, ?, ?, ?, ?, ?)");
        $stmt->execute([
            $user_id,
            $provider['business_name'],
            $provider['business_bio'],
            $provider['hourly_rate'],
            true,
            $provider['rating'],
            $provider['reviews']
        ]);
    }
    
    echo "<p class='success'>✅ Added " . count($sampleProviders) . " sample providers</p>";
}
?>