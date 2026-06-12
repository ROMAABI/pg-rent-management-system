# PG Rental Management System

A complete database management system mini-project for managing Paying Guest (PG) accommodations. Designed for Anna University B.E. CSE final year submission — MySQL 8.0.

## Features

- **Owner Management** — Register PG property owners with Aadhar
- **Property Management** — Multi-floor PGs (boys, girls, co-living)
- **Room Inventory** — Single, double, triple, dorm rooms with dynamic status
- **Tenant Management** — Lease agreements, advance deposits, emergency contacts
- **Rent Tracking** — Monthly payments with UPI/cash/bank transfer support
- **Maintenance Requests** — Category-based ticketing with priority levels
- **Staff Management** — Optional: managers, caretakers, security, housekeeping

## Schema (8 Tables, 3NF)

All tables normalized to **3NF** with one controlled denormalization (`monthly_rent` stored in both `room` and `lease_agreement` to preserve historic lease rates).

## Deliverables

| # | Section | Location |
|---|---------|----------|
| 1 | Entities & Attributes + Normalization (UNF → 1NF → 2NF → 3NF) | `PG_Rental_Management_System.sql` |
| 2 | ER Diagram (Crow's Foot notation) | `PG_Rental_Management_System.sql` |
| 3 | Relational Schema | `PG_Rental_Management_System.sql` |
| 4 | DDL — 8 CREATE TABLE statements | `PG_Rental_Management_System.sql` |
| 5 | DML — Sample data (Indian context, Chennai) | `PG_Rental_Management_System.sql` |
| 6 | 12 SELECT queries | `PG_Rental_Management_System.sql` |
| 7 | 3 Views | `PG_Rental_Management_System.sql` |
| 8 | 2 Stored Procedures | `PG_Rental_Management_System.sql` |
| 9 | 3 Triggers (2 main + 1 bonus) | `PG_Rental_Management_System.sql` |
| 10 | 14 Indexes with explanations | `PG_Rental_Management_System.sql` |
| 11 | Sample output / result sets | `PG_Rental_Management_System.sql` |
| 12 | VIVA Q&A — Transaction + ACID + 20 Qs | `PG_Rental_Management_System.sql` |

## Quick Start

```sql
CREATE DATABASE pg_rental_system;
USE pg_rental_system;
SOURCE /path/to/PG_Rental_Management_System.sql;

-- Verify
SELECT COUNT(*) AS total_tenants FROM tenant;
SELECT * FROM active_tenants_view;
```

## Viva Topics

- Normalization (UNF → 1NF → 2NF → 3NF) with functional dependencies
- ER diagram design choices & cardinality
- Trigger vs Stored Procedure differences
- Indexing trade-offs (B+Tree, composite indexes)
- SQL JOIN types with project examples
- Transaction management & ACID properties
- SELECT...FOR UPDATE for concurrency control
- Crash recovery (redo log / undo log)

## File Structure

```
├── PG_Rental_Management_System.sql    # Complete project (1510+ lines)
└── README.md                          # This file
```
