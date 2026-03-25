<?php
/**
 * Logistics Management System - Login Page
 * IIS-based implementation with Windows Event Log integration
 */

session_start();

// Configuration
define('LOG_DIR', __DIR__ . '/logs');
define('AUTH_LOG', LOG_DIR . '/auth.log');
define('SECURITY_LOG', LOG_DIR . '/security_events.log');

// Create logs directory if it doesn't exist
if (!is_dir(LOG_DIR)) {
    mkdir(LOG_DIR, 0777, true);
}

// User database (in production, use database)
$users = [
    'admin' => password_hash('admin123', PASSWORD_DEFAULT),
    'logistics_manager' => password_hash('manager456', PASSWORD_DEFAULT),
    'warehouse_staff' => password_hash('staff789', PASSWORD_DEFAULT)
];

// Failed login tracking
if (!isset($_SESSION['failed_attempts'])) {
    $_SESSION['failed_attempts'] = [];
}

/**
 * Log to file
 */
function logToFile($file, $message) {
    $timestamp = date('Y-m-d H:i:s');
    file_put_contents($file, "[$timestamp] $message\n", FILE_APPEND);
}

/**
 * Log Windows Event (simulated)
 */
function logWindowsEvent($eventId, $username, $ipAddress, $success) {
    $event = [
        'EventID' => $eventId,
        'Username' => $username,
        'IPAddress' => $ipAddress,
        'Timestamp' => date('c'),
        'Success' => $success
    ];

    $logEntry = "Event ID: $eventId - " . json_encode($event);
    logToFile(SECURITY_LOG, $logEntry);

    // Also create Windows Event Log entry using PowerShell
    $message = $success ? "Successful login: $username" : "Failed login: $username";
    $eventType = $success ? 'Information' : 'Warning';
    $psCmd = "powershell -Command \"Write-EventLog -LogName Application -Source 'LogisticsSystem' -EventId $eventId -EntryType $eventType -Message '$message from $ipAddress'\" 2>&1";

    // Try to create Windows Event Log entry
    exec($psCmd, $output, $returnCode);
}

/**
 * Check for brute force attack
 */
function checkBruteForce($username, $ipAddress) {
    if (!isset($_SESSION['failed_attempts'][$username])) {
        $_SESSION['failed_attempts'][$username] = [];
    }

    // Clean old attempts (older than 5 minutes)
    $fiveMinutesAgo = time() - 300;
    $_SESSION['failed_attempts'][$username] = array_filter(
        $_SESSION['failed_attempts'][$username],
        function($attempt) use ($fiveMinutesAgo) {
            return $attempt['time'] > $fiveMinutesAgo;
        }
    );

    $recentAttempts = count($_SESSION['failed_attempts'][$username]);

    if ($recentAttempts >= 5) {
        $msg = "BRUTE FORCE DETECTED: $username from $ipAddress - $recentAttempts attempts";
        logToFile(AUTH_LOG, "CRITICAL - $msg");
        return true;
    }

    return false;
}

// Handle login submission
$error = '';
$success = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = $_POST['username'] ?? '';
    $password = $_POST['password'] ?? '';
    $ipAddress = $_SERVER['REMOTE_ADDR'];

    // Check if user exists and password matches
    if (isset($users[$username]) && password_verify($password, $users[$username])) {
        // Successful login
        $_SESSION['username'] = $username;
        $_SESSION['login_time'] = time();

        // Log successful login - Event ID 4624
        logWindowsEvent(4624, $username, $ipAddress, true);
        logToFile(AUTH_LOG, "INFO - Successful login: $username from $ipAddress");

        // Clear failed attempts
        unset($_SESSION['failed_attempts'][$username]);

        // Redirect to dashboard
        header('Location: dashboard.php');
        exit;
    } else {
        // Failed login
        logWindowsEvent(4625, $username, $ipAddress, false);
        logToFile(AUTH_LOG, "WARNING - Failed login attempt: $username from $ipAddress");

        // Track failed attempt
        if (!isset($_SESSION['failed_attempts'][$username])) {
            $_SESSION['failed_attempts'][$username] = [];
        }
        $_SESSION['failed_attempts'][$username][] = [
            'time' => time(),
            'ip' => $ipAddress
        ];

        // Check for brute force
        if (checkBruteForce($username, $ipAddress)) {
            $error = 'Account locked due to multiple failed attempts. Contact administrator.';
        } else {
            $error = 'Invalid username or password';
        }
    }
}

// If already logged in, redirect to dashboard
if (isset($_SESSION['username'])) {
    header('Location: dashboard.php');
    exit;
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Logistics Management System - Login</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .login-container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.3);
            width: 100%;
            max-width: 400px;
        }

        .logo-section {
            text-align: center;
            margin-bottom: 30px;
        }

        .logo-section .icon {
            font-size: 48px;
            margin-bottom: 10px;
        }

        .logo-section h1 {
            color: #1e3c72;
            font-size: 24px;
            margin-bottom: 5px;
        }

        .logo-section .subtitle {
            color: #666;
            font-size: 14px;
        }

        .alert {
            padding: 12px;
            border-radius: 5px;
            margin-bottom: 20px;
            font-size: 14px;
        }

        .alert-danger {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }

        .alert-success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 5px;
            color: #333;
            font-weight: 500;
        }

        .form-group input {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
            transition: border-color 0.3s;
        }

        .form-group input:focus {
            outline: none;
            border-color: #2a5298;
        }

        .btn-login {
            width: 100%;
            padding: 12px;
            background: #2a5298;
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: background 0.3s;
        }

        .btn-login:hover {
            background: #1e3c72;
        }

        .system-info {
            margin-top: 20px;
            padding: 15px;
            background: #f8f9fa;
            border-radius: 5px;
            font-size: 12px;
            color: #666;
        }

        .system-info h4 {
            color: #333;
            margin-bottom: 8px;
        }

        .footer {
            text-align: center;
            margin-top: 20px;
            font-size: 12px;
            color: #999;
        }

        .badge {
            display: inline-block;
            padding: 3px 8px;
            background: #28a745;
            color: white;
            border-radius: 3px;
            font-size: 10px;
            font-weight: bold;
            margin-left: 10px;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="logo-section">
            <div class="icon">📦</div>
            <h1>Logistics Management System <span class="badge">IIS</span></h1>
            <p class="subtitle">SOC Project - System 1 (Windows IIS)</p>
        </div>

        <?php if ($error): ?>
            <div class="alert alert-danger"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <?php if ($success): ?>
            <div class="alert alert-success"><?php echo htmlspecialchars($success); ?></div>
        <?php endif; ?>

        <form method="POST" action="index.php">
            <div class="form-group">
                <label for="username">Username</label>
                <input type="text" id="username" name="username" required autofocus>
            </div>

            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" required>
            </div>

            <button type="submit" class="btn-login">Login</button>
        </form>

        <div class="system-info">
            <h4>Test Credentials:</h4>
            <p><strong>Admin:</strong> admin / admin123</p>
            <p><strong>Manager:</strong> logistics_manager / manager456</p>
            <p><strong>Staff:</strong> warehouse_staff / staff789</p>
        </div>

        <div class="footer">
            <p>&copy; 2026 SOC Project | Logistics Management System</p>
            <p>Windows IIS + PHP Implementation</p>
        </div>
    </div>
</body>
</html>
