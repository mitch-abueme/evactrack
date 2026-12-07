
<?php
// EvacTrack authentication and session helpers

require_once __DIR__ . '/db.php';

function start_auth_session(): void {
    if (session_status() === PHP_SESSION_NONE) session_start();
}
start_auth_session();

// Refresh the session from the database.
function current_user(): ?array {
    if (empty($_SESSION['user']['id'])) return null;

    $stmt = db()->prepare(
        'SELECT id, full_name, username, role, center_id
         FROM users
         WHERE id = ?
         LIMIT 1'
    );
    $stmt->execute([(int)$_SESSION['user']['id']]);
    $user = $stmt->fetch();

    if (!$user) {
        $_SESSION = [];
        session_destroy();
        return null;
    }

    $_SESSION['user'] = [
        'id' => (int)$user['id'],
        'full_name' => $user['full_name'],
        'username' => $user['username'],
        'role' => $user['role'],
        'center_id' => $user['center_id'] !== null
            ? (int)$user['center_id'] : null
    ];

    return $_SESSION['user'];
}

function require_login(): array {
    $user = current_user();
    if (!$user) json_out(['error' => 'Please log in first'], 401);
    return $user;
}

function login_user(array $user): void {
    session_regenerate_id(true);

    $_SESSION['user'] = [
        'id' => (int)$user['id'],
        'full_name' => $user['full_name'],
        'username' => $user['username'],
        'role' => $user['role'],
        'center_id' => isset($user['center_id']) && $user['center_id'] !== null
            ? (int)$user['center_id'] : null
    ];
}

function logout_user(): void {
    $_SESSION = [];

    if (ini_get('session.use_cookies')) {
        $params = session_get_cookie_params();
        setcookie(
            session_name(),
            '',
            time() - 42000,
            $params['path'],
            $params['domain'],
            $params['secure'],
            $params['httponly']
        );
    }

    session_destroy();
}

function require_role(array $allowed_roles): array {
    $user = require_login();

    if (!in_array($user['role'], $allowed_roles, true)) {
        json_out(['error' => 'You do not have permission'], 403);
    }

    return $user;
}

function require_center_access(int $center_id): array {
    $user = require_login();

    if ($user['role'] !== 'admin' && (int)$user['center_id'] !== $center_id) {
        json_out(['error' => 'Access to this center is not allowed'], 403);
    }

    return $user;
}

// Record an activity in the permanent audit history.
function log_activity(
    string $action,
    string $description,
    int $center_id,
    ?int $family_id = null,
    ?string $family_name = null
): void {
    $user = require_login();

    $centerStmt = db()->prepare(
        'SELECT center_name FROM evacuation_centers WHERE id = ? LIMIT 1'
    );
    $centerStmt->execute([$center_id]);
    $center = $centerStmt->fetch();

    if (!$center) {
        throw new RuntimeException('Activity center not found.');
    }

    $stmt = db()->prepare(
        'INSERT INTO activity_logs
        (user_id, username, user_role, action, description,
         center_id, center_name, family_id, family_name)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)'
    );

    $stmt->execute([
        $user['id'],
        $user['username'],
        $user['role'],
        $action,
        $description,
        $center_id,
        $center['center_name'],
        $family_id,
        $family_name
    ]);
}
