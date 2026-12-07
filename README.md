# EvacTrack - Typhoon Evacuation and Relief Management System

**Developer:** Michelle M. Abueme (BSIT-3D)

## 1. The Problem

During typhoons, the disaster office has difficulty monitoring the number of families staying in different evacuation centers because headcounts are collected manually through phone calls. Relief goods are also recorded on paper, which can result in some families receiving supplies more than once while others are missed.

EvacTrack helps monitor the occupancy of evacuation centers and keeps track of the families staying in each center and the relief goods distributed to them.

## 2. User Roles

| Role | Description |
|---|---|
| Camp Manager (`manager`) | Manages family check-ins and check-outs and records relief distributions for the assigned evacuation center. |
| MDRRMO Staff (`admin`) | Manages evacuation centers and views records and reports across all centers. |
| Public | Views evacuation center occupancy and available capacity without logging in. |

## 3. Main Resources

| Resource | Fields |
|---|---|
| Evacuation Centers | id, center_name, location, capacity, status |
| Families | id, family_name, head_of_family, member_count, contact_number, center_id, check_in_date, check_out_date, status |
| Relief Distributions | id, family_id, center_id, distribution_type, quantity, distribution_date |

### Supporting Tables

| Table | Purpose |
|---|---|
| Users | Stores staff accounts, login credentials, roles, and assigned evacuation centers. |
| Activity Logs | Records important system activities for monitoring and accountability. |

## 4. Key Features

- Public dashboard showing evacuation center occupancy and available capacity.
- Staff login with role-based access.
- Evacuation center management for MDRRMO Staff.
- Family registration and check-in/check-out for Camp Managers.
- Relief distribution recording.
- Activity history for monitoring important operations.
- Server-side validation and access control through PHP.

## 5. System Rules

1. Camp Managers can only manage families assigned to their evacuation center.
2. Camp Managers can only record relief distributions for families belonging to their assigned center.
3. MDRRMO Staff can add, view, update, and delete evacuation centers.
4. The public can only view evacuation center information and cannot modify records.
5. A family cannot be checked in if the evacuation center is closed.
6. A family cannot be checked in if the center does not have enough available capacity.
7. The system calculates occupancy based on the total number of members in families currently checked in.
8. A family cannot receive the same type of relief distribution more than once on the same date.
9. Users can only access functions allowed by their assigned roles.
10. PHP verifies permissions and business rules on the server side instead of relying only on frontend restrictions.
11. An evacuation center cannot be deleted while dependent records still exist.

## 6. Technology Stack

- **Frontend:** React and Vite
- **Backend:** PHP
- **Database:** MySQL
- **Local Development:** XAMPP
- **API Testing:** Postman
- **Version Control:** Git and GitHub

## 7. API Endpoints

| Endpoint | Purpose |
|---|---|
| `auth.php` | Staff login, session checking, and logout |
| `centers.php` | Evacuation center operations |
| `families.php` | Family records and check-in/check-out |
| `relief.php` | Relief distribution records |
| `users.php` | Staff account management |
| `activity.php` | Activity log records |
| `health.php` | API health check |

## 8. Security and Validation

EvacTrack uses PHP sessions for staff authentication, password hashing for account credentials, prepared statements for database queries, and role-based authorization.

Important business rules, including center capacity, assigned-center access, and duplicate relief distribution prevention, are validated on the backend to prevent unauthorized or invalid requests.
