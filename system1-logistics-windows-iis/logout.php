<?php
/**
 * Logout Script
 */

session_start();

// Log logout event
if (isset($_SESSION['username'])) {
    $username = $_SESSION['username'];
    $ipAddress = $_SERVER['REMOTE_ADDR'];

    define('LOG_DIR', __DIR__ . '/logs');
    define('AUTH_LOG', LOG_DIR . '/auth.log');

    function logToFile($file, $message) {
        $timestamp = date('Y-m-d H:i:s');
        file_put_contents($file, "[$timestamp] $message\n", FILE_APPEND);
    }

    logToFile(AUTH_LOG, "INFO - User logout: $username from $ipAddress");
}

// Destroy session
session_destroy();

// Redirect to login
header('Location: index.php');
exit;
?>
