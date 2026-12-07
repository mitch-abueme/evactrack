
<?php
require_once __DIR__ . '/_auth.php';
require_once __DIR__ . '/_rules.php';

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {

    // GET: View families
    case 'GET':
        $user = require_login();
        $id = $_GET['id'] ?? null;

        if ($id !== null) {
            $id = valid_id($id);

            $stmt = db()->prepare(
                'SELECT id, family_name, head_of_family, member_count,
                        contact_number, center_id, check_in_date,
                        check_out_date, status
                 FROM families
                 WHERE id = ?'
            );
            $stmt->execute([$id]);
            $family = $stmt->fetch();

            if (!$family) {
                json_out(['error' => 'Family not found'], 404);
            }

            if ($user['role'] === 'manager') {
                require_center_access((int)$family['center_id']);
            }

            json_out(['success' => true, 'family' => $family]);
        }

        if ($user['role'] === 'manager') {
            $stmt = db()->prepare(
                'SELECT id, family_name, head_of_family, member_count,
                        contact_number, center_id, check_in_date,
                        check_out_date, status
                 FROM families
                 WHERE center_id = ?
                 ORDER BY id'
            );
            $stmt->execute([(int)$user['center_id']]);
        } else {
            $stmt = db()->query(
                'SELECT id, family_name, head_of_family, member_count,
                        contact_number, center_id, check_in_date,
                        check_out_date, status
                 FROM families
                 ORDER BY id'
            );
        }

        json_out(['success' => true, 'families' => $stmt->fetchAll()]);
        break;

    // POST: Register and check in a family
    case 'POST':
        $user = require_role(['manager']);
        $data = json_in();

        $family_name = required_text($data, 'family_name');
        $head_of_family = required_text($data, 'head_of_family');

        $member_count = filter_var(
            $data['member_count'] ?? null,
            FILTER_VALIDATE_INT
        );

        $center_id = valid_id($data['center_id'] ?? null);

        if ($member_count === false || $member_count < 1) {
            json_out(['error' => 'Member count must be at least 1'], 422);
        }

        require_center_access($center_id);

        try {
            $pdo = db();
            $pdo->beginTransaction();

            // Lock the center while checking capacity.
            $stmt = $pdo->prepare(
                'SELECT id, capacity, status
                 FROM evacuation_centers
                 WHERE id = ?
                 FOR UPDATE'
            );
            $stmt->execute([$center_id]);
            $center = $stmt->fetch();

            if (!$center) {
                $pdo->rollBack();
                json_out(['error' => 'Evacuation center not found'], 404);
            }

            if ($center['status'] !== 'open') {
                $pdo->rollBack();
                json_out(['error' => 'Evacuation center is closed'], 409);
            }

            // Calculate current occupancy.
            $stmt = $pdo->prepare(
                "SELECT COALESCE(SUM(member_count), 0)
                 FROM families
                 WHERE center_id = ?
                 AND status = 'checked_in'"
            );
            $stmt->execute([$center_id]);
            $current_occupancy = (int)$stmt->fetchColumn();

            // Check center capacity.
            check_capacity(
                (int)$center['capacity'],
                $current_occupancy,
                $member_count
            );

            // Save family registration and check-in.
            $stmt = $pdo->prepare(
                "INSERT INTO families
                 (family_name, head_of_family, member_count,
                  contact_number, center_id, status)
                 VALUES (?, ?, ?, ?, ?, 'checked_in')"
            );

            $contact_number = trim(
                (string)($data['contact_number'] ?? '')
            );

            $stmt->execute([
                $family_name,
                $head_of_family,
                $member_count,
                $contact_number !== '' ? $contact_number : null,
                $center_id
            ]);

            $family_id = (int)$pdo->lastInsertId();

            // Record both registration and check-in.
            log_activity(
                'family_registered',
                "Registered family: {$family_name}",
                $center_id,
                $family_id,
                $family_name
            );

            log_activity(
                'family_checked_in',
                "Checked in family: {$family_name} ({$member_count} members)",
                $center_id,
                $family_id,
                $family_name
            );

            $pdo->commit();

            json_out([
                'success' => true,
                'message' => 'Family checked in successfully',
                'id' => $family_id
            ], 201);

        } catch (Throwable $e) {
            if (isset($pdo) && $pdo->inTransaction()) {
                $pdo->rollBack();
            }

            throw $e;
        }
        break;

    // PUT: Check out a family
    case 'PUT':
        $user = require_role(['manager']);
        $data = json_in();

        $id = valid_id($data['id'] ?? null);

        try {
            $pdo = db();
            $pdo->beginTransaction();

            // Lock the family record during checkout.
            $stmt = $pdo->prepare(
                'SELECT id, family_name, center_id, status
                 FROM families
                 WHERE id = ?
                 FOR UPDATE'
            );
            $stmt->execute([$id]);
            $family = $stmt->fetch();

            if (!$family) {
                $pdo->rollBack();
                json_out(['error' => 'Family not found'], 404);
            }

            require_center_access((int)$family['center_id']);

            if ($family['status'] !== 'checked_in') {
                $pdo->rollBack();
                json_out(['error' => 'Family is already checked out'], 409);
            }

            $stmt = $pdo->prepare(
                "UPDATE families
                 SET status = 'checked_out',
                     check_out_date = NOW()
                 WHERE id = ?
                 AND status = 'checked_in'"
            );
            $stmt->execute([$id]);

            // Record the checkout activity.
            log_activity(
                'family_checked_out',
                "Checked out family: {$family['family_name']}",
                (int)$family['center_id'],
                (int)$family['id'],
                $family['family_name']
            );

            $pdo->commit();

            json_out([
                'success' => true,
                'message' => 'Family checked out successfully'
            ]);

        } catch (Throwable $e) {
            if (isset($pdo) && $pdo->inTransaction()) {
                $pdo->rollBack();
            }

            throw $e;
        }
        break;

    default:
        json_out(['error' => 'Method not allowed'], 405);
}
