
<?php
// EvacTrack authentication and session helpers

require_once __DIR__ . '/db.php';

function start_auth_session(): void {
    if (session_status() === PHP_SESSION_NONE) {
        session_start();
    }
}

start_auth_session();

// Get the currently logged-in user
function current_user(): ?array {
    return $_SESSION['user'] ?? null;
}

// Check if the user is logged in
function require_login(): array {
    $user = current_user();

    if (!$user) {
        json_out(['error' => 'Please log in first'], 401);
    }

    return $user;
}

// Save user information after successful login
function login_user(array $user): void {
    session_regenerate_id(true);

    $_SESSION['user'] = [
        'id' => (int)$user['id'],
        'username' => $user['username'],
        'role' => $user['role'],
        'center_id' => isset($user['center_id'])
            ? (int)$user['center_id']
            : null
    ];
}

// Log out the current user
function logout_user(): void {
    $_SESSION = [];
    session_destroy();
}

// Check user role permissions
function require_role(array $allowed_roles): array {
    $user = require_login();

    if (!in_array($user['role'], $allowed_roles, true)) {
        json_out(['error' => 'You do not have permission'], 403);
    }

    return $user;
}

// Check whether a user can access an evacuation center
function require_center_access(int $center_id): array {
    $user = require_login();

    if (
        $user['role'] !== 'admin' &&
        (int)$user['center_id'] !== $center_id
    ) {
        json_out(['error' => 'Access to this center is not allowed'], 403);
    }

    return $user;
}
