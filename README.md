# CareTrack Pro — Hospital Operations & Clinical Workflow Database

Hospitals generate enormous amounts of interconnected data, but poor database design causes scheduling chaos, fragmented patient histories, and billing errors. **CareTrack Pro** is a centralized healthcare operations database that manages patients, admissions, diagnostics, treatment workflows, staff scheduling, and insurance claims with strict relational integrity, ACID transactional safety, and HIPAA-compliant data security.

This project is built from scratch utilizing **PostgreSQL 15+** to demonstrate production-grade database architecture, procedural intelligence, and performance engineering.

---

## Relational Architecture & Directory Layout

The database consists of **12 core operational tables** structured across four clinical and financial domains:

```
caretrack-pro/
├── README.md                          # Project landing page & quickstart
├── schema/
│   ├── 01_cleanup.sql                 # Clean resets between developer iterations
│   ├── 02_ddl_tables.sql              # Table definitions, domains, and CHECK constraints
│   ├── 03_partitioning.sql            # Audit log declarative range partitioning schema
│   ├── 04_indexes.sql                 # Indexing strategy (B-Tree, Partial, Expression, GIN)
│   ├── 05_views.sql                   # Reporting viewpoints (Doctor, Revenue, Patient 360)
│   └── 06_security_rbac.sql           # Roles, privileges, and Row-Level Security (RLS)
├── procedures/
│   ├── 01_conflict_triggers.sql       # Doctor shift & appointment conflict triggers
│   ├── 02_audit_triggers.sql          # JSONB auditing & historical treatment versioning
│   └── 03_workflow_procedures.sql     # Stored Procedures (Admissions, Billing & Claims)
├── data/
│   ├── 01_seed_generator.py           # High-volume synthetic data generator script
│   └── 02_seed_data.sql               # Pre-populated high-quality SQL mock seed dataset
├── benchmarks/
│   ├── query_benchmark.py             # Analytical query plan parser and benchmark script
│   └── performance_report.md          # Generated indexing and optimization comparisons
├── docs/
│   ├── er_diagram.md                  # Detailed Markdown Mermaid ER Diagram
│   ├── backup_recovery.md             # Enterprise disaster recovery and PITR guide
│   └── performance_engineering.md     # The Killer Portfolio Piece: Performance Engineering Notes
└── run_setup.ps1                      # Windows PowerShell automated deployment script
```

---

## Main Relational Modules & Tables

1. **Patient Registry (`patients`)**: Demographics, emergency contacts, primary insurance details, and manual temporal tracking columns (`valid_from`, `valid_to`) supporting system-period versioning.
2. **Medical Staff & Rosters (`doctors`, `staff_shifts`)**: Physician licenses, contact emails, active statuses, and scheduled working shifts.
3. **Hospital Logistics (`departments`, `admissions`)**: Physical department layouts (budgets, buildings, floors) and inpatient hospitalizations tracking beds and discharge dates.
4. **Clinical Workflows (`appointments`, `treatments`, `prescriptions`, `lab_tests`)**: Chronological patient appointments, administered treatments, prescribed drug records (with dosage thresholds), and diagnostic laboratory assays.
5. **Ledger & Billing (`billing`, `insurance_claims`)**: Accounts receivable invoices tracking room, treatment, lab, and prescription fee aggregations.
6. **Regulatory Compliance (`medical_audit_logs`, `treatment_history`)**: Temporal treatment versioning archive and a system-wide audit trail.

---

## Core SQL & Database Engineering Skills Highlighted

* **Declarative Table Partitioning**: The high-volume `medical_audit_logs` table is range-partitioned by calendar year to enable localized indexing, high write throughput, and rapid bulk-archiving.
* **Partial Indexing & Expression Indexes**: Employs B-tree indexing limited to active operational rows (`WHERE discharge_date IS NULL` or `WHERE status = 'Unpaid'`), keeping index footprints in RAM, and leverages lowercase expression indexes (`LOWER(email)`) to accelerate search portals.
* **Row-Level Security (RLS) & RBAC**: Segmented privileges segregating clinical doctors (no access to financial ledgers) from billing agents (no access to clinical diagnoses), backed by logged-in database session checks (`LOWER(email) = LOWER(CURRENT_USER)`).
* **Scheduling Conflict Prevention Triggers**: Automated triggers block doctor double-bookings and ensure appointments are booked *only* during active staff shift windows.
* **ACID-Compliant Stored Procedures**: Transaction-controlled workflows (`admit_patient_workflow()` and `process_billing_and_claims_workflow()`) executing multi-table updates with robust rollback capability on failure.

---

## Quickstart Local Deployment

To deploy CareTrack Pro instantly on your local PostgreSQL instance:

### Option A: Windows PowerShell Orchestration (Automated)
Run the PowerShell installer to connect, build the schema, bind triggers, load the seed data, and check performance:
```powershell
./run_setup.ps1
```
*Note: The script respects standard PG environment variables (`PGHOST`, `PGPORT`, `PGUSER`, `PGDATABASE`) or falls back to standard defaults.*

### Option B: Manual Command-Line Deployment
If executing via CLI, apply scripts sequentially:
```bash
psql -h localhost -U postgres -d postgres -c "CREATE DATABASE caretrack_pro;"
psql -h localhost -U postgres -d caretrack_pro -f schema/02_ddl_tables.sql
psql -h localhost -U postgres -d caretrack_pro -f schema/03_partitioning.sql
psql -h localhost -U postgres -d caretrack_pro -f schema/04_indexes.sql
psql -h localhost -U postgres -d caretrack_pro -f schema/05_views.sql
psql -h localhost -U postgres -d caretrack_pro -f schema/06_security_rbac.sql
psql -h localhost -U postgres -d caretrack_pro -f procedures/01_conflict_triggers.sql
psql -h localhost -U postgres -d caretrack_pro -f procedures/02_audit_triggers.sql
psql -h localhost -U postgres -d caretrack_pro -f procedures/03_workflow_procedures.sql
psql -h localhost -U postgres -d caretrack_pro -f data/02_seed_data.sql
```

---

## The Masterpiece Showcase: Performance Engineering Notes

Inside your portfolio, recruiters and engineering leads look for a deep understanding of production-scale engineering. 

We have compiled an elite [Performance Engineering Notes](file:///C:/Users/abc/.gemini/antigravity/scratch/caretrack-pro/docs/performance_engineering.md) document detailing:
* **Correlated Subquery Latency Analysis**: Deep-dive `EXPLAIN ANALYZE` diagnostics revealing nested loop bottlenecks.
* **Indexing Decisions & Storage Benchmarks**: Tradeoff comparisons between raw B-Trees, partial indexes, and JSONB GIN index patterns.
* **Pessimistic Concurrency Controls**: Resolving concurrent bed-assignment race conditions utilizing `SELECT ... FOR UPDATE` row locks.
* **Serialization Anomaly Prevention**: Utilizing `SERIALIZABLE` and `REPEATABLE READ` transaction boundaries to block clinical write skews.
* **Before vs. After Execution Plans**: Demonstrating a **213x speedup** on department analytical queries by replacing subqueries with Common Table Expressions (CTEs).

👉 **[Read the Full Performance Engineering Report](file:///C:/Users/abc/.gemini/antigravity/scratch/caretrack-pro/docs/performance_engineering.md)**

👉 **[Read the Entity Relationship Relational Map](file:///C:/Users/abc/.gemini/antigravity/scratch/caretrack-pro/docs/er_diagram.md)**

👉 **[Read the Disaster Recovery & Backup Playbook](file:///C:/Users/abc/.gemini/antigravity/scratch/caretrack-pro/docs/backup_recovery.md)**
