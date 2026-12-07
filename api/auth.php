
<?php
// EvacTrack Authentication API

require_once __DIR__ . '/_auth.php';

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {

    // GET: Check logged-in user
    case 'GET':
        $user = require_login();

        json_out([
            'success' => true,
            'user' => $user
        ]);
        break;

    // POST: Login
    case 'POST':
        $data = json_in();

        $username = trim((string)($data['username'] ?? ''));
        $password = (string)($data['password'] ?? '');

        if ($username === '' || $password === '') {
            json_out([
                'error' => 'Username and password are required'
            ], 422);
        }

        $stmt = db()->prepare(
            'SELECT id, full_name, username, password_hash, role, center_id
             FROM users
             WHERE username = ?
             LIMIT 1'
        );

        $stmt->execute([$username]);
        $user = $stmt->fetch();

        if (!$user || !password_verify($password, $user['password_hash'])) {
            json_out([
                'error' => 'Invalid username or password'
            ], 401);
        }

        login_user($user);

        json_out([
            'success' => true,
            'message' => 'Login successful',
            'user' => current_user()
        ]);
        break;

    // DELETE: Logout
    case 'DELETE':
        require_login();

        logout_user();

        json_out([
            'success' => true,
            'message' => 'Logout successful'
        ]);
        break;

    // Unsupported method
    default:
        json_out([
            'error' => 'Method not allowed'
        ], 405);
}
