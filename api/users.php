
<?php
require_once __DIR__ . '/_auth.php';

require_role(['admin']);
$method = $_SERVER['REQUEST_METHOD'];
$pdo = db();

function manager_center_id($value): int {
    $id = filter_var($value, FILTER_VALIDATE_INT);

    if ($id === false || $id < 1) {
        json_out(['error' => 'Please select a valid evacuation center'], 422);
    }

    $stmt = db()->prepare('SELECT id FROM evacuation_centers WHERE id = ?');
    $stmt->execute([$id]);

    if (!$stmt->fetch()) {
        json_out(['error' => 'Evacuation center not found'], 404);
    }

    return (int)$id;
}

switch ($method) {
    case 'GET':
        $stmt = $pdo->query(
            "SELECT u.id, u.full_name, u.username, u.center_id, c.center_name
             FROM users u
             LEFT JOIN evacuation_centers c ON c.id = u.center_id
             WHERE u.role = 'manager'
             ORDER BY u.full_name"
        );

        json_out(['success' => true, 'managers' => $stmt->fetchAll()]);
        break;

    case 'POST':
        $data = json_in();

        $full_name = trim((string)($data['full_name'] ?? ''));
        $username = trim((string)($data['username'] ?? ''));
        $password = (string)($data['password'] ?? '');
        $center_id = manager_center_id($data['center_id'] ?? null);

        if ($full_name === '' || strlen($full_name) > 150) {
            json_out(['error' => 'Full name is required and must not exceed 150 characters'], 422);
        }

        if ($username === '' || strlen($username) > 50) {
            json_out(['error' => 'Username is required and must not exceed 50 characters'], 422);
        }

        if (strlen($password) < 8) {
            json_out(['error' => 'Password must contain at least 8 characters'], 422);
        }

        try {
            $stmt = $pdo->prepare(
                "INSERT INTO users (full_name, username, password_hash, role, center_id)
                 VALUES (?, ?, ?, 'manager', ?)"
            );

            $stmt->execute([
                $full_name,
                $username,
                password_hash($password, PASSWORD_DEFAULT),
                $center_id
            ]);
        } catch (PDOException $e) {
            if ($e->getCode() === '23000') {
                json_out(['error' => 'That username is already in use'], 409);
            }
            throw $e;
        }

        json_out([
            'success' => true,
            'message' => 'Camp Manager account created',
            'id' => (int)$pdo->lastInsertId()
        ], 201);
        break;

    case 'PUT':
        $data = json_in();

        $id = filter_var($data['id'] ?? null, FILTER_VALIDATE_INT);
        $full_name = trim((string)($data['full_name'] ?? ''));
        $username = trim((string)($data['username'] ?? ''));
        $center_id = manager_center_id($data['center_id'] ?? null);
        $password = (string)($data['password'] ?? '');

        if ($id === false || $id < 1 || $full_name === '' ||
            strlen($full_name) > 150 || $username === '' || strlen($username) > 50) {
            json_out(['error' => 'A valid manager ID, full name, and username are required'], 422);
        }

        $check = $pdo->prepare(
            "SELECT id FROM users WHERE id = ? AND role = 'manager'"
        );
        $check->execute([$id]);

        if (!$check->fetch()) {
            json_out(['error' => 'Camp Manager account not found'], 404);
        }

        if ($password !== '' && strlen($password) < 8) {
            json_out(['error' => 'New password must contain at least 8 characters'], 422);
        }

        try {
            if ($password !== '') {
                $stmt = $pdo->prepare(
                    "UPDATE users
                     SET full_name = ?, username = ?, center_id = ?, password_hash = ?
                     WHERE id = ? AND role = 'manager'"
                );

                $stmt->execute([
                    $full_name,
                    $username,
                    $center_id,
                    password_hash($password, PASSWORD_DEFAULT),
                    $id
                ]);
            } else {
                $stmt = $pdo->prepare(
                    "UPDATE users
                     SET full_name = ?, username = ?, center_id = ?
                     WHERE id = ? AND role = 'manager'"
                );

                $stmt->execute([$full_name, $username, $center_id, $id]);
            }
        } catch (PDOException $e) {
            if ($e->getCode() === '23000') {
                json_out(['error' => 'That username is already in use'], 409);
            }
            throw $e;
        }

        json_out(['success' => true, 'message' => 'Camp Manager account updated']);
        break;

    case 'DELETE':
        $data = json_in();
        $id = filter_var($data['id'] ?? null, FILTER_VALIDATE_INT);

        if ($id === false || $id < 1) {
            json_out(['error' => 'Invalid manager ID'], 422);
        }

        if ((int)$id === (int)current_user()['id']) {
            json_out(['error' => 'You cannot delete your own account'], 409);
        }

        $stmt = $pdo->prepare(
            "DELETE FROM users WHERE id = ? AND role = 'manager'"
        );
        $stmt->execute([$id]);

        if ($stmt->rowCount() === 0) {
            json_out(['error' => 'Camp Manager account not found'], 404);
        }

        json_out([
            'success' => true,
            'message' => 'Camp Manager account deleted. Existing family and relief records were preserved.'
        ]);
        break;

    default:
        json_out(['error' => 'Method not allowed'], 405);
}
