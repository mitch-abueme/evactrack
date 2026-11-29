
<?php
require_once __DIR__ . '/_auth.php';
require_once __DIR__ . '/_rules.php';

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {

// GET: View evacuation centers with occupancy
case 'GET':
    $id = $_GET['id'] ?? null;

    if ($id !== null) {
        $id = valid_id($id);

        $stmt = db()->prepare(
            'SELECT
                c.id,
                c.center_name,
                c.location,
                c.capacity,
                c.status,
                COALESCE(o.current_occupancy, 0) AS current_occupancy,
                c.capacity - COALESCE(o.current_occupancy, 0) AS available_capacity
             FROM evacuation_centers c
             LEFT JOIN (
                SELECT center_id, SUM(member_count) AS current_occupancy
                FROM families
                WHERE status = "checked_in"
                GROUP BY center_id
             ) o ON c.id = o.center_id
             WHERE c.id = ?'
        );

        $stmt->execute([$id]);
        $center = $stmt->fetch();

        if (!$center) {
            json_out(['error' => 'Evacuation center not found'], 404);
        }

        json_out(['success' => true, 'center' => $center]);
    }

    $stmt = db()->query(
        'SELECT
            c.id,
            c.center_name,
            c.location,
            c.capacity,
            c.status,
            COALESCE(o.current_occupancy, 0) AS current_occupancy,
            c.capacity - COALESCE(o.current_occupancy, 0) AS available_capacity
         FROM evacuation_centers c
         LEFT JOIN (
            SELECT center_id, SUM(member_count) AS current_occupancy
            FROM families
            WHERE status = "checked_in"
            GROUP BY center_id
         ) o ON c.id = o.center_id
         ORDER BY c.id'
    );

    json_out(['success' => true, 'centers' => $stmt->fetchAll()]);
    break;
    
    // POST: Add a new evacuation center
    case 'POST':
        require_role(['admin']);

        $data = json_in();
        $center_name = required_text($data, 'center_name');
        $location = required_text($data, 'location');

        $capacity = filter_var(
            $data['capacity'] ?? null,
            FILTER_VALIDATE_INT
        );

        if ($capacity === false || $capacity < 1) {
            json_out(['error' => 'Capacity must be a positive number'], 422);
        }

        $status = $data['status'] ?? 'open';

        if (!in_array($status, ['open', 'closed'], true)) {
            json_out(['error' => 'Invalid center status'], 422);
        }

        $stmt = db()->prepare(
            'INSERT INTO evacuation_centers
             (center_name, location, capacity, status)
             VALUES (?, ?, ?, ?)'
        );

        $stmt->execute([
            $center_name,
            $location,
            $capacity,
            $status
        ]);

        json_out([
            'success' => true,
            'message' => 'Evacuation center added',
            'id' => (int)db()->lastInsertId()
        ], 201);
        break;

    // PUT: Update an evacuation center
    case 'PUT':
        require_role(['admin']);

        $data = json_in();
        $id = valid_id($data['id'] ?? null);
        $center_name = required_text($data, 'center_name');
        $location = required_text($data, 'location');

        $capacity = filter_var(
            $data['capacity'] ?? null,
            FILTER_VALIDATE_INT
        );

        if ($capacity === false || $capacity < 1) {
            json_out(['error' => 'Capacity must be a positive number'], 422);
        }

        $status = $data['status'] ?? null;

        if (!in_array($status, ['open', 'closed'], true)) {
            json_out(['error' => 'Invalid center status'], 422);
        }

        $stmt = db()->prepare(
            'UPDATE evacuation_centers
             SET center_name = ?, location = ?, capacity = ?, status = ?
             WHERE id = ?'
        );

        $stmt->execute([
            $center_name,
            $location,
            $capacity,
            $status,
            $id
        ]);

        if ($stmt->rowCount() === 0) {
            $check = db()->prepare(
                'SELECT id FROM evacuation_centers WHERE id = ?'
            );
            $check->execute([$id]);

            if (!$check->fetch()) {
                json_out(['error' => 'Evacuation center not found'], 404);
            }
        }

        json_out([
            'success' => true,
            'message' => 'Evacuation center updated'
        ]);
        break;

    // DELETE: Delete an evacuation center
    case 'DELETE':
        require_role(['admin']);

        $data = json_in();
        $id = valid_id($data['id'] ?? null);

        $pdo = db();

        $stmt = $pdo->prepare(
            'SELECT id FROM evacuation_centers WHERE id = ?'
        );
        $stmt->execute([$id]);

        if (!$stmt->fetch()) {
            json_out(['error' => 'Evacuation center not found'], 404);
        }

        // Prevent deletion if families still reference this center.
        $stmt = $pdo->prepare(
            'SELECT COUNT(*) FROM families WHERE center_id = ?'
        );
        $stmt->execute([$id]);
        $family_count = (int)$stmt->fetchColumn();

        // Also check relief distribution records.
        $stmt = $pdo->prepare(
            'SELECT COUNT(*) FROM relief_distributions WHERE center_id = ?'
        );
        $stmt->execute([$id]);
        $distribution_count = (int)$stmt->fetchColumn();

        if ($family_count > 0 || $distribution_count > 0) {
            json_out([
                'error' => 'Cannot delete this center because it has existing records',
                'families' => $family_count,
                'distributions' => $distribution_count
            ], 409);
        }

        $stmt = $pdo->prepare(
            'DELETE FROM evacuation_centers WHERE id = ?'
        );
        $stmt->execute([$id]);

        json_out([
            'success' => true,
            'message' => 'Evacuation center deleted successfully'
        ]);
        break;

    default:
        json_out(['error' => 'Method not allowed'], 405);
}
