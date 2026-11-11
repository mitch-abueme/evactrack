
-- ============================================
-- EVACTRACK: EVACUATION CENTER TRACKER
-- Developer: Michelle M. Abueme
-- Section: BSIT-3D
-- ============================================

-- Remove the old example Notes table.
DROP TABLE IF EXISTS notes;

-- ============================================
-- 1. EVACUATION CENTERS
-- ============================================

CREATE TABLE IF NOT EXISTS evacuation_centers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    center_name VARCHAR(150) NOT NULL UNIQUE,
    location VARCHAR(255) NOT NULL,
    capacity INT NOT NULL,
    status ENUM('open', 'closed') NOT NULL DEFAULT 'open',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- 2. USERS
-- ============================================

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('camp_manager', 'mdrrmo_staff') NOT NULL,
    center_id INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (center_id)
        REFERENCES evacuation_centers(id)
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- 3. FAMILIES
-- ============================================

CREATE TABLE IF NOT EXISTS families (
    id INT AUTO_INCREMENT PRIMARY KEY,
    family_name VARCHAR(150) NOT NULL,
    head_of_family VARCHAR(150) NOT NULL,
    member_count INT NOT NULL DEFAULT 1,
    contact_number VARCHAR(30),
    center_id INT NULL,
    check_in_date DATETIME NULL,
    check_out_date DATETIME NULL,
    status ENUM('checked_in', 'checked_out')
        NOT NULL DEFAULT 'checked_out',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_family_occupancy (center_id, status),

    FOREIGN KEY (center_id)
        REFERENCES evacuation_centers(id)
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- 4. RELIEF EVENTS
-- ============================================

CREATE TABLE IF NOT EXISTS relief_events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    event_name VARCHAR(150) NOT NULL,
    center_id INT NOT NULL,
    distribution_date DATE NOT NULL,
    description TEXT,
    created_by INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (center_id)
        REFERENCES evacuation_centers(id),

    FOREIGN KEY (created_by)
        REFERENCES users(id)
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- 5. RELIEF DISTRIBUTIONS
-- ============================================

CREATE TABLE IF NOT EXISTS relief_distributions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    relief_event_id INT NOT NULL,
    family_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    distribution_type VARCHAR(150) NOT NULL,
    distribution_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    recorded_by INT NULL,

    UNIQUE KEY unique_family_distribution
        (relief_event_id, family_id),

    FOREIGN KEY (relief_event_id)
        REFERENCES relief_events(id)
        ON DELETE CASCADE,

    FOREIGN KEY (family_id)
        REFERENCES families(id),

    FOREIGN KEY (recorded_by)
        REFERENCES users(id)
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- SAMPLE EVACUATION CENTERS
-- ============================================

INSERT INTO evacuation_centers
(id, center_name, location, capacity, status)
VALUES
(1, 'Sta. Lumina Elementary School',
    'Sta. Lumina, Main Road', 100, 'open'),

(2, 'Sta. Lumina Community Hall',
    'Sta. Lumina, Poblacion', 80, 'open'),

(3, 'Sta. Lumina Covered Court',
    'Sta. Lumina, Riverside', 150, 'open')
ON DUPLICATE KEY UPDATE
    location = VALUES(location),
    capacity = VALUES(capacity),
    status = VALUES(status);

-- ============================================
-- SAMPLE FAMILIES
-- ============================================

INSERT INTO families
(id, family_name, head_of_family, member_count,
 contact_number, center_id, check_in_date,
 check_out_date, status)
VALUES
(1, 'Dela Cruz Family', 'Juan Dela Cruz', 5,
 '09171234567', 1, NOW(), NULL, 'checked_in'),

(2, 'Santos Family', 'Maria Santos', 4,
 '09181234567', 1, NOW(), NULL, 'checked_in'),

(3, 'Reyes Family', 'Pedro Reyes', 3,
 '09191234567', 2, NOW(), NULL, 'checked_in'),

(4, 'Garcia Family', 'Ana Garcia', 6,
 '09201234567', 2, NULL, NULL, 'checked_out')
ON DUPLICATE KEY UPDATE
    family_name = VALUES(family_name),
    head_of_family = VALUES(head_of_family),
    member_count = VALUES(member_count),
    contact_number = VALUES(contact_number),
    center_id = VALUES(center_id),
    check_in_date = VALUES(check_in_date),
    check_out_date = VALUES(check_out_date),
    status = VALUES(status);

-- ============================================
-- SAMPLE RELIEF EVENTS
-- ============================================

INSERT INTO relief_events
(id, event_name, center_id, distribution_date, description)
VALUES
(1, 'Typhoon Relief Distribution 2026 - Center 1',
    1, '2026-11-10', 'Food packs for affected families'),

(2, 'Typhoon Relief Distribution 2026 - Center 2',
    2, '2026-11-10', 'Food packs for affected families')
ON DUPLICATE KEY UPDATE
    event_name = VALUES(event_name),
    center_id = VALUES(center_id),
    distribution_date = VALUES(distribution_date),
    description = VALUES(description);

-- ============================================
-- SAMPLE RELIEF DISTRIBUTIONS
-- ============================================

INSERT INTO relief_distributions
(id, relief_event_id, family_id, quantity, distribution_type)
VALUES
(1, 1, 1, 1, 'Family Food Pack'),
(2, 1, 2, 1, 'Family Food Pack'),
(3, 2, 3, 1, 'Family Food Pack')
ON DUPLICATE KEY UPDATE
    quantity = VALUES(quantity),
    distribution_type = VALUES(distribution_type);
