# EvacTrack: Evacuation Center Tracker

**Developer:** Michelle Abueme (BSIT-3D) · **Users:** camp manager, MDRRMO staff, public  
**Final pull request deadline:** Friday, December 4

---

## Problem statement

During typhoons, Sta. Lumina opens 8 evacuation centers. The disaster office collects headcounts by phone every few
hours, and relief packs are distributed from paper lists, so some families receive twice while others are missed.

## General objective

To develop a tracker that shows live occupancy per center and records relief goods given to each family.

## Core modules (deliver all of them)

- Evacuation center list with capacity
- Family check-in and check-out per center
- Live occupancy dashboard across all centers (real-time or polling)
- Relief goods distribution per family with duplicate check
- Summary report of evacuees and relief goods per center

**Main CRUD resources (minimum):** Evacuation centers, Families, Relief distributions  
**Key feature beyond CRUD:** Occupancy against capacity across all centers, refreshing every few seconds, and one relief release per family per distribution

## Who can do what

Camp managers check families in and out of their own center and record relief releases. MDRRMO staff manage centers
and view every report. The public sees only center occupancy. A family cannot be checked in to a full center, and
receives relief only once per distribution.

---

## Requirements for every IT304 system

| Area | Requirement |
| --- | --- |
| Stack | React (Vite) frontend + PHP API in `api/` + MySQL in `database.sql`, on the IT304 template |
| Login and roles | Login with hashed passwords; every PHP endpoint checks the user's role on the server |
| CRUD | Full create, read, update, delete on at least 3 resources |
| Key feature | The feature above works and is enforced in PHP, not only in React |
| Security | Prepared statements only (`?` placeholders), no passwords in the code |
| Data | `database.sql` creates all tables and sample data, and can be imported twice. Your live site is public: sample data only |
| Design | Works on a phone and a laptop |
| Workflow | Work on `dev`; every release goes through a pull request to `main` |

## How to build it: **P**roblems **R**equire **D**ata, **A**PIs, **F**rontends, **T**ests

| Step | Do this | By |
| --- | --- | --- |
| 1. Problem | List the pain points above and what your system must guarantee | Nov 11 |
| 2. Requirements | Write your roles, resources and rules (who can do what) in your README | Nov 11 |
| 3. Database | `database.sql`: one table per resource, foreign keys, sample data | Nov 18 |
| 4. API | `api/*.php`: login, roles, CRUD, the key feature | Nov 25 |
| 5. Frontend | React pages, one per task, phone-friendly | Nov 25 |
| 6. Test and deploy | Try to break each rule, build, push to `dev`, open a pull request | Dec 4 |

## How you'll be graded (100 points)

Graded on your **live site**, released from `main`, against this file. Full rubric: ask your instructor for the IT304 Final Project Rubric.

| Criterion | Points |
| --- | --- |
| Core modules: every module above works | 25 |
| Key feature: works and is enforced in PHP | 20 |
| Login and roles: hashed passwords, roles checked in PHP | 15 |
| Database: `database.sql` with tables, foreign keys, sample data | 10 |
| Security: prepared statements, no secrets in the code | 10 |
| Design: usable on a phone and a laptop | 10 |
| Workflow: steady commits, pull request by Dec 4 | 10 |

AI tools are allowed, but you must be able to explain any part of your code during the demo.
