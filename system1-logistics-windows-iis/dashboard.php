<?php
/**
 * Logistics Management System - Dashboard
 * IIS-based implementation
 */

session_start();

// Check if user is logged in
if (!isset($_SESSION['username'])) {
    header('Location: index.php');
    exit;
}

$username = $_SESSION['username'];
$ipAddress = $_SERVER['REMOTE_ADDR'];

// Log dashboard access
define('LOG_DIR', __DIR__ . '/logs');
define('AUTH_LOG', LOG_DIR . '/auth.log');

function logToFile($file, $message) {
    $timestamp = date('Y-m-d H:i:s');
    file_put_contents($file, "[$timestamp] $message\n", FILE_APPEND);
}

logToFile(AUTH_LOG, "INFO - Dashboard access: $username from $ipAddress");

// Simulated logistics data
$logisticsData = [
    'active_shipments' => 47,
    'pending_deliveries' => 23,
    'warehouse_capacity' => '68%',
    'vehicles_active' => 15,
    'recent_shipments' => [
        ['id' => 'SHP-1001', 'destination' => 'Mumbai', 'status' => 'In Transit'],
        ['id' => 'SHP-1002', 'destination' => 'Delhi', 'status' => 'Delivered'],
        ['id' => 'SHP-1003', 'destination' => 'Bangalore', 'status' => 'Processing'],
        ['id' => 'SHP-1004', 'destination' => 'Chennai', 'status' => 'In Transit'],
        ['id' => 'SHP-1005', 'destination' => 'Kolkata', 'status' => 'Pending'],
    ]
];
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Logistics Dashboard</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f5f5f5;
        }

        .navbar {
            background: #1e3c72;
            color: white;
            padding: 15px 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }

        .navbar h1 {
            font-size: 20px;
        }

        .navbar .user-info {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .navbar .username {
            font-size: 14px;
        }

        .navbar a {
            color: white;
            text-decoration: none;
            padding: 8px 15px;
            background: rgba(255,255,255,0.2);
            border-radius: 5px;
            transition: background 0.3s;
        }

        .navbar a:hover {
            background: rgba(255,255,255,0.3);
        }

        .container {
            max-width: 1200px;
            margin: 30px auto;
            padding: 0 20px;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 8px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }

        .stat-card h3 {
            color: #666;
            font-size: 14px;
            margin-bottom: 10px;
            text-transform: uppercase;
        }

        .stat-card .value {
            font-size: 32px;
            font-weight: bold;
            color: #1e3c72;
        }

        .stat-card.success .value {
            color: #28a745;
        }

        .stat-card.warning .value {
            color: #ffc107;
        }

        .stat-card.info .value {
            color: #17a2b8;
        }

        .shipments-section {
            background: white;
            padding: 25px;
            border-radius: 8px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }

        .shipments-section h2 {
            color: #333;
            margin-bottom: 20px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }

        th {
            background: #f8f9fa;
            color: #333;
            font-weight: 600;
        }

        tr:hover {
            background: #f8f9fa;
        }

        .status-badge {
            padding: 5px 10px;
            border-radius: 3px;
            font-size: 12px;
            font-weight: 600;
        }

        .status-in-transit {
            background: #d1ecf1;
            color: #0c5460;
        }

        .status-delivered {
            background: #d4edda;
            color: #155724;
        }

        .status-processing {
            background: #fff3cd;
            color: #856404;
        }

        .status-pending {
            background: #f8d7da;
            color: #721c24;
        }

        .badge {
            display: inline-block;
            padding: 3px 8px;
            background: #28a745;
            color: white;
            border-radius: 3px;
            font-size: 10px;
            font-weight: bold;
            margin-left: 5px;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h1>📦 Logistics Management System <span class="badge">IIS</span></h1>
        <div class="user-info">
            <span class="username">👤 <?php echo htmlspecialchars($username); ?></span>
            <a href="logout.php">Logout</a>
        </div>
    </div>

    <div class="container">
        <div class="stats-grid">
            <div class="stat-card info">
                <h3>Active Shipments</h3>
                <div class="value"><?php echo $logisticsData['active_shipments']; ?></div>
            </div>

            <div class="stat-card warning">
                <h3>Pending Deliveries</h3>
                <div class="value"><?php echo $logisticsData['pending_deliveries']; ?></div>
            </div>

            <div class="stat-card success">
                <h3>Warehouse Capacity</h3>
                <div class="value"><?php echo $logisticsData['warehouse_capacity']; ?></div>
            </div>

            <div class="stat-card info">
                <h3>Active Vehicles</h3>
                <div class="value"><?php echo $logisticsData['vehicles_active']; ?></div>
            </div>
        </div>

        <div class="shipments-section">
            <h2>Recent Shipments</h2>
            <table>
                <thead>
                    <tr>
                        <th>Shipment ID</th>
                        <th>Destination</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($logisticsData['recent_shipments'] as $shipment): ?>
                    <tr>
                        <td><?php echo htmlspecialchars($shipment['id']); ?></td>
                        <td><?php echo htmlspecialchars($shipment['destination']); ?></td>
                        <td>
                            <span class="status-badge status-<?php echo strtolower(str_replace(' ', '-', $shipment['status'])); ?>">
                                <?php echo htmlspecialchars($shipment['status']); ?>
                            </span>
                        </td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>
