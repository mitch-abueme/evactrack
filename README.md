# My system: EvacTrack - Evacuation Center Tracker

**Developer:** Michelle M. Abueme (BSIT-3D)

### The problem in my own words

During typhoons, the disaster office has difficulty monitoring the number of families staying in different evacuation centers because headcounts are collected manually through phone calls. Relief goods are also recorded on paper, which can result in some families receiving supplies more than once while others are missed. EvacTrack will help monitor the occupancy of each evacuation center and keep track of the relief goods distributed to every family.

### Roles

| Role | What they can do |
|---|---|
| Camp Manager (`manager`) | Check families in and out of their assigned evacuation center and record relief goods distributed to families staying there. |
| MDRRMO Staff (`admin`) | Add, view, update, and delete evacuation centers, and view occupancy information and relief distribution records for all centers. |
| Public | View the current occupancy and available capacity of evacuation centers without logging in. |

### Resources (my database tables)

| Resource | Fields |
|---|---|
| Evacuation Centers | id, center_name, location, capacity, status |
| Families | id, family_name, head_of_family, member_count, contact_number, center_id, check_in_date, check_out_date, status |
| Relief Distributions | id, family_id, center_id, distribution_type, quantity, distribution_date |

### Key feature

EvacTrack monitors the occupancy of all evacuation centers and compares the number of evacuees against each center's maximum capacity. It prevents families from checking in when a center does not have enough available capacity. It also prevents the same family from receiving the same type of relief distribution more than once on the same date.

These rules are checked in PHP on the server side to prevent users from bypassing them by changing or manipulating requests from the React frontend.

### Rules (who can do what)

- Camp Managers can only check families in and out of their assigned evacuation center.
- Camp Managers can only record relief distributions for families belonging to their assigned center.
- MDRRMO Staff can add, view, update, and delete evacuation centers and access information from all centers.
- The public can only view evacuation center occupancy and available capacity. They cannot modify any records.
- A family cannot be checked in if the evacuation center is closed or does not have enough available capacity.
- A family can only receive the same type of relief distribution once per date.
- Users can only access features allowed by their assigned roles, and PHP must verify their permissions on the server.