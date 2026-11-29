
<?php
require_once __DIR__ . '/_auth.php';
require_once __DIR__ . '/_rules.php';

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {

    // GET: View relief distributions
    case 'GET':
        $user = require_login();
        $id = $_GET['id'] ?? null;

        if ($id !== null) {
            $id = valid_id($id);

            $stmt = db()->prepare(
                'SELECT id, family_id, center_id, distribution_type,
                        quantity, distribution_date
                 FROM relief_distributions
                 WHERE id = ?'
            );
            $stmt->execute([$id]);
            $distribution = $stmt->fetch();

            if (!$distribution) {
                json_out(['error' => 'Relief distribution not found'], 404);
            }

            if ($user['role'] === 'manager') {
                require_center_access((int)$distribution['center_id']);
            }

            json_out([
                'success' => true,
                'distribution' => $distribution
            ]);
        }

        if ($user['role'] === 'manager') {
            $stmt = db()->prepare(
                'SELECT id, family_id, center_id, distribution_type,
                        quantity, distribution_date
                 FROM relief_distributions
                 WHERE center_id = ?
                 ORDER BY id'
            );
            $stmt->execute([(int)$user['center_id']]);
        } else {
            $stmt = db()->query(
                'SELECT id, family_id, center_id, distribution_type,
                        quantity, distribution_date
                 FROM relief_distributions
                 ORDER BY id'
            );
        }

        json_out([
            'success' => true,
            'distributions' => $stmt->fetchAll()
        ]);
        break;

    // POST: Record a relief distribution
    case 'POST':
        $user = require_role(['manager']);
        $data = json_in();

        $family_id = valid_id($data['family_id'] ?? null);
        $center_id = valid_id($data['center_id'] ?? null);
        $distribution_type = required_text($data, 'distribution_type');

        $quantity = filter_var(
            $data['quantity'] ?? 1,
            FILTER_VALIDATE_INT
        );

        if ($quantity === false || $quantity < 1) {
            json_out(['error' => 'Quantity must be at least 1'], 422);
        }

        $distribution_date = $data['distribution_date'] ?? date('Y-m-d');

        $date = DateTime::createFromFormat('!Y-m-d', $distribution_date);

        if (!$date || $date->format('Y-m-d') !== $distribution_date) {
            json_out(['error' => 'Invalid distribution date'], 422);
        }

        // Managers can only distribute at their assigned center.
        require_center_access($center_id);

        // Check whether the family exists and belongs to this center.
        $stmt = db()->prepare(
            'SELECT id, center_id
             FROM families
             WHERE id = ?'
        );
        $stmt->execute([$family_id]);
        $family = $stmt->fetch();

        if (!$family) {
            json_out(['error' => 'Family not found'], 404);
        }

        if ((int)$family['center_id'] !== $center_id) {
            json_out([
                'error' => 'Family does not belong to this center'
            ], 403);
        }

        // Prevent duplicate distributions.
        $stmt = db()->prepare(
            'SELECT id
             FROM relief_distributions
             WHERE family_id = ?
             AND distribution_type = ?
             AND distribution_date = ?'
        );
        $stmt->execute([
            $family_id,
            $distribution_type,
            $distribution_date
        ]);

        if ($stmt->fetch()) {
            json_out([
                'error' => 'Family already received this distribution today'
            ], 409);
        }

        // Save the distribution.
        $stmt = db()->prepare(
            'INSERT INTO relief_distributions
             (family_id, center_id, distribution_type,
              quantity, distribution_date)
             VALUES (?, ?, ?, ?, ?)'
        );

        $stmt->execute([
            $family_id,
            $center_id,
            $distribution_type,
            $quantity,
            $distribution_date
        ]);

        json_out([
            'success' => true,
            'message' => 'Relief distribution recorded successfully',
            'id' => (int)db()->lastInsertId()
        ], 201);
        break;

    default:
        json_out(['error' => 'Method not allowed'], 405);
}
