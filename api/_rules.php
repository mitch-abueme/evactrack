
<?php
// EvacTrack validation and business rules

require_once __DIR__ . '/db.php';

// Check required text fields
function required_text(array $data, string $field): string {
    $value = trim((string)($data[$field] ?? ''));

    if ($value === '') {
        json_out(['error' => $field . ' is required'], 422);
    }

    return $value;
}

// Validate ID
function valid_id($id): int {
    $id = filter_var($id, FILTER_VALIDATE_INT);

    if ($id === false || $id < 1) {
        json_out(['error' => 'Invalid ID'], 422);
    }

    return $id;
}

// Check evacuation center capacity
function check_capacity(int $capacity, int $current_occupancy, int $incoming_members): void {
    if ($capacity < 1 || $current_occupancy < 0 || $incoming_members < 1) {
        json_out(['error' => 'Invalid capacity information'], 422);
    }

    if (($current_occupancy + $incoming_members) > $capacity) {
        json_out([
            'error' => 'Not enough available capacity',
            'capacity' => $capacity,
            'current_occupancy' => $current_occupancy,
            'incoming_members' => $incoming_members
        ], 409);
    }
}
