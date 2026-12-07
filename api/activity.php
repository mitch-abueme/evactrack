
<?php
require_once __DIR__ . '/_auth.php';
require_once __DIR__ . '/_rules.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    json_out(['error' => 'Method not allowed'], 405);
}

// Activity history is Admin-only.
require_role(['admin']);

$conditions = [];
$params = [];

// Filter by evacuation center.
if (!empty($_GET['center_id'])) {
    $center_id = valid_id($_GET['center_id']);
    $conditions[] = 'center_id = ?';
    $params[] = $center_id;
}

// Filter by Manager user ID.
if (!empty($_GET['user_id'])) {
    $user_id = valid_id($_GET['user_id']);
    $conditions[] = 'user_id = ?';
    $params[] = $user_id;
}

// Filter by activity type.
if (!empty($_GET['action'])) {
    $action = trim($_GET['action']);

    $allowed_actions = [
        'family_registered',
        'family_checked_in',
        'family_checked_out',
        'relief_distributed'
    ];

    if (!in_array($action, $allowed_actions, true)) {
        json_out(['error' => 'Invalid activity type'], 422);
    }

    $conditions[] = 'action = ?';
    $params[] = $action;
}

// Validate date filters.
$date_from = $_GET['date_from'] ?? '';
$date_to = $_GET['date_to'] ?? '';

foreach (['date_from' => $date_from, 'date_to' => $date_to] as $field => $value) {
    if ($value !== '') {
        $date = DateTime::createFromFormat('!Y-m-d', $value);

        if (!$date || $date->format('Y-m-d') !== $value) {
            json_out(['error' => "Invalid {$field} date"], 422);
        }
    }
}

if ($date_from !== '') {
    $conditions[] = 'created_at >= ?';
    $params[] = $date_from . ' 00:00:00';
}

if ($date_to !== '') {
    $conditions[] = 'created_at <= ?';
    $params[] = $date_to . ' 23:59:59';
}

if ($date_from !== '' && $date_to !== '' && $date_from > $date_to) {
    json_out(['error' => 'Start date cannot be after end date'], 422);
}

// Retrieve activity history.
$sql = '
    SELECT id, user_id, username, user_role, action,
           description, center_id, center_name,
           family_id, family_name, created_at
    FROM activity_logs
';

if ($conditions) {
    $sql .= ' WHERE ' . implode(' AND ', $conditions);
}

$sql .= ' ORDER BY created_at DESC, id DESC LIMIT 500';

$stmt = db()->prepare($sql);
$stmt->execute($params);

json_out([
    'success' => true,
    'activities' => $stmt->fetchAll()
]);
