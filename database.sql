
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


-- Complete local demo data
-- Insert order preserves foreign key dependencies
INSERT INTO `evacuation_centers` (`id`, `center_name`, `location`, `capacity`, `status`) VALUES (1,'Sta. Lumina Elementary School','Sta. Lumina',10,'open');
INSERT INTO `evacuation_centers` (`id`, `center_name`, `location`, `capacity`, `status`) VALUES (2,'Sta. Lumina National High School','Sta. Lumina',50,'open');
INSERT INTO `evacuation_centers` (`id`, `center_name`, `location`, `capacity`, `status`) VALUES (3,'Barangay Hall','Sta. Lumina',30,'open');
INSERT INTO `evacuation_centers` (`id`, `center_name`, `location`, `capacity`, `status`) VALUES (4,'Community Center','Sta. Lumina',40,'open');
INSERT INTO `evacuation_centers` (`id`, `center_name`, `location`, `capacity`, `status`) VALUES (5,'Covered Court','Sta. Lumina',60,'open');
INSERT INTO `evacuation_centers` (`id`, `center_name`, `location`, `capacity`, `status`) VALUES (6,'Public School Annex','Sta. Lumina',35,'open');
INSERT INTO `evacuation_centers` (`id`, `center_name`, `location`, `capacity`, `status`) VALUES (7,'Multipurpose Hall','Sta. Lumina',25,'open');
INSERT INTO `evacuation_centers` (`id`, `center_name`, `location`, `capacity`, `status`) VALUES (8,'Church Evacuation Center','Sta. Lumina',20,'closed');
INSERT INTO `evacuation_centers` (`id`, `center_name`, `location`, `capacity`, `status`) VALUES (9,'Postman Test Center Updated','Sta. Lumina',25,'open');
INSERT INTO `users` (`id`, `full_name`, `username`, `password_hash`, `role`, `center_id`) VALUES (1,'Michelle M. Abueme','admin','$2y$12$p.HdtUfNNAhPKTTSm5qDP.Ess4nqdKm1MQ365f62KNXBxWRPQ.1XG','admin',NULL);
INSERT INTO `users` (`id`, `full_name`, `username`, `password_hash`, `role`, `center_id`) VALUES (2,'Cristian Raagas','manager','$2y$12$7iTRPGw.2N4PMWULNyPmSejWebnH578xhwfEUFOYRkKrTp1BM2Un2','manager',1);
INSERT INTO `users` (`id`, `full_name`, `username`, `password_hash`, `role`, `center_id`) VALUES (3,'Janna Nea Pardilla','janna','$2y$10$b5BsaFGH2rSNUL4MhUAVROXEyPR.gPAckDSm9q02TXXANO6k8RM.y','manager',3);
INSERT INTO `users` (`id`, `full_name`, `username`, `password_hash`, `role`, `center_id`) VALUES (4,'Angelica Jacalan','angelica','$2y$10$H8cAqCgx1KS/Vif.NtXFAOMeAfK15OkbUFF0Q7Q/rbhHDZXSWBgDS','manager',4);
INSERT INTO `users` (`id`, `full_name`, `username`, `password_hash`, `role`, `center_id`) VALUES (5,'Sheryn Samson','sheryn','$2y$10$jZYHytdGW/mQlWu42eYx1ub4gA7SDLtgtDTp22/zT9yF/69kVAZkC','manager',5);
INSERT INTO `users` (`id`, `full_name`, `username`, `password_hash`, `role`, `center_id`) VALUES (6,'Voujan Jampit','voujan','$2y$10$IeM9BfYcmHWvLVIwzHmRBe9KRCkUsw1V2ymi3MFoy1sKT72ESFz9u','manager',6);
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (1,'Dela Cruz Family','Juan Dela Cruz',4,'09123456789',1,'2026-11-28 10:54:53',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (2,'Santos Family','Maria Santos',2,'09987654321',1,'2026-11-28 10:54:53','2026-11-29 04:24:48','checked_out');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (3,'Reyes Family','Pedro Reyes',3,'09111222333',2,'2026-11-28 10:54:53',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (4,'Garcia Family','Ana Garcia',5,'09444555666',2,'2026-11-28 10:54:53',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (5,'Test Family','Pedro Test',3,'09123456789',1,'2026-11-29 04:21:53',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (6,'Test Family 2','Test Head',2,NULL,1,'2026-12-04 00:43:07','2026-12-04 00:43:54','checked_out');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (22,'Flores Family','Roberto Flores',2,NULL,1,'2026-12-06 08:15:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (23,'Navarro Family','Elena Navarro',3,NULL,3,'2026-12-05 09:20:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (24,'Bautista Family','Daniel Bautista',4,NULL,3,'2026-12-06 10:10:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (25,'Ramos Family','Teresa Ramos',2,NULL,3,'2026-12-05 11:30:00','2026-12-06 15:00:00','checked_out');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (26,'Torres Family','Miguel Torres',3,NULL,4,'2026-12-05 08:40:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (27,'Castillo Family','Rosa Castillo',5,NULL,4,'2026-12-06 09:45:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (28,'Lim Family','Patricia Lim',2,NULL,4,'2026-12-05 13:10:00','2026-12-06 16:20:00','checked_out');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (29,'Aquino Family','Jose Aquino',4,NULL,5,'2026-12-05 07:50:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (30,'Fernandez Family','Lourdes Fernandez',3,NULL,5,'2026-12-06 10:35:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (31,'Cruz Family','Antonio Cruz',5,NULL,5,'2026-12-05 12:25:00','2026-12-06 14:10:00','checked_out');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (32,'Mercado Family','Gloria Mercado',2,NULL,6,'2026-12-05 08:05:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (33,'Rivera Family','Andres Rivera',3,NULL,6,'2026-12-05 09:55:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (34,'Gomez Family','Carmen Gomez',4,NULL,6,'2026-12-06 11:15:00',NULL,'checked_in');
INSERT INTO `families` (`id`, `family_name`, `head_of_family`, `member_count`, `contact_number`, `center_id`, `check_in_date`, `check_out_date`, `status`) VALUES (35,'Santiago Family','Felipe Santiago',2,NULL,6,'2026-12-05 14:00:00','2026-12-06 17:30:00','checked_out');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (1,1,1,'Food Pack',1,'2026-11-28');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (2,2,1,'Food Pack',1,'2026-11-28');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (3,3,2,'Hygiene Kit',1,'2026-11-28');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (4,5,1,'Hygiene Kit',1,'2026-11-29');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (5,5,1,'Food Pack',1,'2026-12-04');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (36,22,1,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (37,23,3,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (38,24,3,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (39,25,3,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (40,26,4,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (41,27,4,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (42,28,4,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (43,29,5,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (44,30,5,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (45,31,5,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (46,32,6,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (47,33,6,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (48,34,6,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (49,35,6,'Food Pack',1,'2026-12-05');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (51,22,1,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (52,23,3,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (53,24,3,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (54,25,3,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (55,26,4,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (56,27,4,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (57,28,4,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (58,29,5,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (59,30,5,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (60,31,5,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (61,32,6,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (62,33,6,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (63,34,6,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `relief_distributions` (`id`, `family_id`, `center_id`, `distribution_type`, `quantity`, `distribution_date`) VALUES (64,35,6,'Hygiene Kit',1,'2026-12-06');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (38,2,'manager','manager','family_registered','Registered family: Flores Family',1,'Sta. Lumina Elementary School',22,'Flores Family','2026-12-06 08:15:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (39,3,'janna','manager','family_registered','Registered family: Navarro Family',3,'Barangay Hall',23,'Navarro Family','2026-12-05 09:20:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (40,3,'janna','manager','family_registered','Registered family: Bautista Family',3,'Barangay Hall',24,'Bautista Family','2026-12-06 10:10:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (41,3,'janna','manager','family_registered','Registered family: Ramos Family',3,'Barangay Hall',25,'Ramos Family','2026-12-05 11:30:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (42,4,'angelica','manager','family_registered','Registered family: Torres Family',4,'Community Center',26,'Torres Family','2026-12-05 08:40:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (43,4,'angelica','manager','family_registered','Registered family: Castillo Family',4,'Community Center',27,'Castillo Family','2026-12-06 09:45:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (44,4,'angelica','manager','family_registered','Registered family: Lim Family',4,'Community Center',28,'Lim Family','2026-12-05 13:10:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (45,5,'sheryn','manager','family_registered','Registered family: Aquino Family',5,'Covered Court',29,'Aquino Family','2026-12-05 07:50:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (46,5,'sheryn','manager','family_registered','Registered family: Fernandez Family',5,'Covered Court',30,'Fernandez Family','2026-12-06 10:35:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (47,5,'sheryn','manager','family_registered','Registered family: Cruz Family',5,'Covered Court',31,'Cruz Family','2026-12-05 12:25:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (48,6,'voujan','manager','family_registered','Registered family: Mercado Family',6,'Public School Annex',32,'Mercado Family','2026-12-05 08:05:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (49,6,'voujan','manager','family_registered','Registered family: Rivera Family',6,'Public School Annex',33,'Rivera Family','2026-12-05 09:55:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (50,6,'voujan','manager','family_registered','Registered family: Gomez Family',6,'Public School Annex',34,'Gomez Family','2026-12-06 11:15:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (51,6,'voujan','manager','family_registered','Registered family: Santiago Family',6,'Public School Annex',35,'Santiago Family','2026-12-05 14:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (53,2,'manager','manager','family_checked_in','Checked in family: Flores Family (2 members)',1,'Sta. Lumina Elementary School',22,'Flores Family','2026-12-06 08:15:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (54,3,'janna','manager','family_checked_in','Checked in family: Navarro Family (3 members)',3,'Barangay Hall',23,'Navarro Family','2026-12-05 09:20:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (55,3,'janna','manager','family_checked_in','Checked in family: Bautista Family (4 members)',3,'Barangay Hall',24,'Bautista Family','2026-12-06 10:10:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (56,3,'janna','manager','family_checked_in','Checked in family: Ramos Family (2 members)',3,'Barangay Hall',25,'Ramos Family','2026-12-05 11:30:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (57,4,'angelica','manager','family_checked_in','Checked in family: Torres Family (3 members)',4,'Community Center',26,'Torres Family','2026-12-05 08:40:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (58,4,'angelica','manager','family_checked_in','Checked in family: Castillo Family (5 members)',4,'Community Center',27,'Castillo Family','2026-12-06 09:45:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (59,4,'angelica','manager','family_checked_in','Checked in family: Lim Family (2 members)',4,'Community Center',28,'Lim Family','2026-12-05 13:10:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (60,5,'sheryn','manager','family_checked_in','Checked in family: Aquino Family (4 members)',5,'Covered Court',29,'Aquino Family','2026-12-05 07:50:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (61,5,'sheryn','manager','family_checked_in','Checked in family: Fernandez Family (3 members)',5,'Covered Court',30,'Fernandez Family','2026-12-06 10:35:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (62,5,'sheryn','manager','family_checked_in','Checked in family: Cruz Family (5 members)',5,'Covered Court',31,'Cruz Family','2026-12-05 12:25:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (63,6,'voujan','manager','family_checked_in','Checked in family: Mercado Family (2 members)',6,'Public School Annex',32,'Mercado Family','2026-12-05 08:05:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (64,6,'voujan','manager','family_checked_in','Checked in family: Rivera Family (3 members)',6,'Public School Annex',33,'Rivera Family','2026-12-05 09:55:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (65,6,'voujan','manager','family_checked_in','Checked in family: Gomez Family (4 members)',6,'Public School Annex',34,'Gomez Family','2026-12-06 11:15:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (66,6,'voujan','manager','family_checked_in','Checked in family: Santiago Family (2 members)',6,'Public School Annex',35,'Santiago Family','2026-12-05 14:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (68,3,'janna','manager','family_checked_out','Checked out family: Ramos Family',3,'Barangay Hall',25,'Ramos Family','2026-12-06 15:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (69,4,'angelica','manager','family_checked_out','Checked out family: Lim Family',4,'Community Center',28,'Lim Family','2026-12-06 16:20:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (70,5,'sheryn','manager','family_checked_out','Checked out family: Cruz Family',5,'Covered Court',31,'Cruz Family','2026-12-06 14:10:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (71,6,'voujan','manager','family_checked_out','Checked out family: Santiago Family',6,'Public School Annex',35,'Santiago Family','2026-12-06 17:30:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (75,2,'manager','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Flores Family',1,'Sta. Lumina Elementary School',22,'Flores Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (76,2,'manager','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Flores Family',1,'Sta. Lumina Elementary School',22,'Flores Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (77,3,'janna','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Navarro Family',3,'Barangay Hall',23,'Navarro Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (78,3,'janna','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Bautista Family',3,'Barangay Hall',24,'Bautista Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (79,3,'janna','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Ramos Family',3,'Barangay Hall',25,'Ramos Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (80,3,'janna','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Navarro Family',3,'Barangay Hall',23,'Navarro Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (81,3,'janna','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Bautista Family',3,'Barangay Hall',24,'Bautista Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (82,3,'janna','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Ramos Family',3,'Barangay Hall',25,'Ramos Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (83,4,'angelica','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Torres Family',4,'Community Center',26,'Torres Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (84,4,'angelica','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Castillo Family',4,'Community Center',27,'Castillo Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (85,4,'angelica','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Lim Family',4,'Community Center',28,'Lim Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (86,4,'angelica','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Torres Family',4,'Community Center',26,'Torres Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (87,4,'angelica','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Castillo Family',4,'Community Center',27,'Castillo Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (88,4,'angelica','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Lim Family',4,'Community Center',28,'Lim Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (89,5,'sheryn','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Aquino Family',5,'Covered Court',29,'Aquino Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (90,5,'sheryn','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Fernandez Family',5,'Covered Court',30,'Fernandez Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (91,5,'sheryn','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Cruz Family',5,'Covered Court',31,'Cruz Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (92,5,'sheryn','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Aquino Family',5,'Covered Court',29,'Aquino Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (93,5,'sheryn','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Fernandez Family',5,'Covered Court',30,'Fernandez Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (94,5,'sheryn','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Cruz Family',5,'Covered Court',31,'Cruz Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (95,6,'voujan','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Mercado Family',6,'Public School Annex',32,'Mercado Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (96,6,'voujan','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Rivera Family',6,'Public School Annex',33,'Rivera Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (97,6,'voujan','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Gomez Family',6,'Public School Annex',34,'Gomez Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (98,6,'voujan','manager','relief_distributed','Distributed 1 unit(s) of Food Pack to family: Santiago Family',6,'Public School Annex',35,'Santiago Family','2026-12-05 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (99,6,'voujan','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Mercado Family',6,'Public School Annex',32,'Mercado Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (100,6,'voujan','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Rivera Family',6,'Public School Annex',33,'Rivera Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (101,6,'voujan','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Gomez Family',6,'Public School Annex',34,'Gomez Family','2026-12-06 12:00:00');
INSERT INTO `activity_logs` (`id`, `user_id`, `username`, `user_role`, `action`, `description`, `center_id`, `center_name`, `family_id`, `family_name`, `created_at`) VALUES (102,6,'voujan','manager','relief_distributed','Distributed 1 unit(s) of Hygiene Kit to family: Santiago Family',6,'Public School Annex',35,'Santiago Family','2026-12-06 12:00:00');
