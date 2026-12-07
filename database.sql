
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS activity_logs;
DROP TABLE IF EXISTS relief_distributions;
DROP TABLE IF EXISTS families;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS evacuation_centers;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE evacuation_centers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    center_name VARCHAR(150) NOT NULL,
    location VARCHAR(255) NOT NULL,
    capacity INT NOT NULL,
    status ENUM('open','closed') NOT NULL DEFAULT 'open'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin','manager') NOT NULL,
    center_id INT DEFAULT NULL,
    FOREIGN KEY (center_id) REFERENCES evacuation_centers(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE families (
    id INT AUTO_INCREMENT PRIMARY KEY,
    family_name VARCHAR(150) NOT NULL,
    head_of_family VARCHAR(150) NOT NULL,
    member_count INT NOT NULL,
    contact_number VARCHAR(30),
    center_id INT NOT NULL,
    check_in_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    check_out_date DATETIME DEFAULT NULL,
    status ENUM('checked_in','checked_out') NOT NULL DEFAULT 'checked_in',
    FOREIGN KEY (center_id) REFERENCES evacuation_centers(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE relief_distributions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    family_id INT NOT NULL,
    center_id INT NOT NULL,
    distribution_type VARCHAR(100) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    distribution_date DATE NOT NULL,
    FOREIGN KEY (family_id) REFERENCES families(id),
    FOREIGN KEY (center_id) REFERENCES evacuation_centers(id),
    UNIQUE KEY unique_distribution (family_id, distribution_type, distribution_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- Activity History
CREATE TABLE activity_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    username VARCHAR(50) NOT NULL,
    user_role VARCHAR(20) NOT NULL,
    action VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    center_id INT NOT NULL,
    center_name VARCHAR(150) NOT NULL,
    family_id INT DEFAULT NULL,
    family_name VARCHAR(150) DEFAULT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_activity_center (center_id),
    INDEX idx_activity_user (user_id),
    INDEX idx_activity_action (action),
    INDEX idx_activity_date (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO evacuation_centers
(center_name, location, capacity, status)
VALUES
('Sta. Lumina Elementary School', 'Sta. Lumina', 10, 'open'),
('Sta. Lumina National High School', 'Sta. Lumina', 50, 'open'),
('Barangay Hall', 'Sta. Lumina', 30, 'open'),
('Community Center', 'Sta. Lumina', 40, 'open'),
('Covered Court', 'Sta. Lumina', 60, 'open'),
('Public School Annex', 'Sta. Lumina', 35, 'open'),
('Multipurpose Hall', 'Sta. Lumina', 25, 'open'),
('Church Evacuation Center', 'Sta. Lumina', 20, 'closed');

-- Demo accounts:
-- Admin: username = admin, password = admin123
-- Camp Manager: username = manager, password = manager123
-- Passwords are stored as bcrypt hashes.
INSERT INTO users
(full_name, username, password_hash, role, center_id)
VALUES
('Michelle M. Abueme', 'admin', '$2y$12$p.HdtUfNNAhPKTTSm5qDP.Ess4nqdKm1MQ365f62KNXBxWRPQ.1XG', 'admin', NULL),
('Camp Manager', 'manager', '$2y$12$7iTRPGw.2N4PMWULNyPmSejWebnH578xhwfEUFOYRkKrTp1BM2Un2', 'manager', 1);

INSERT INTO families
(family_name, head_of_family, member_count, contact_number, center_id, status)
VALUES
('Dela Cruz Family', 'Juan Dela Cruz', 4, '09123456789', 1, 'checked_in'),
('Santos Family', 'Maria Santos', 2, '09987654321', 1, 'checked_in'),
('Reyes Family', 'Pedro Reyes', 3, '09111222333', 2, 'checked_in'),
('Garcia Family', 'Ana Garcia', 5, '09444555666', 2, 'checked_in');

INSERT INTO relief_distributions
(family_id, center_id, distribution_type, quantity, distribution_date)
VALUES
(1, 1, 'Food Pack', 1, CURDATE()),
(2, 1, 'Food Pack', 1, CURDATE()),
(3, 2, 'Hygiene Kit', 1, CURDATE());
