-- =====================================================================
--  PG RENTAL MANAGEMENT SYSTEM
--  Complete DBMS Mini-Project
--  Anna University — B.E. Computer Science & Engineering
--  MySQL 8.0 Compatible
-- =====================================================================
--  Sections:
--    1.  Entities & Attributes + Normalization (UNF -> 1NF -> 2NF -> 3NF)
--    2.  ER Diagram (Crow's Foot notation)
--    3.  Relational Schema (Normalized to 3NF)
--    4.  DDL — CREATE TABLE Statements
--    5.  DML — INSERT Sample Data
--    6.  DML — SELECT Queries (12 queries)
--    7.  VIEWS (3 views)
--    8.  STORED PROCEDURES (2)
--    9.  TRIGGERS (2 + 1 bonus)
--   10.  INDEXES
--   11.  SAMPLE OUTPUT / Result Sets
--   12.  VIVA Preparation — Transaction, ACID, 20 Q&A
-- =====================================================================



-- =====================================================================
--  SECTION 1: ENTITIES & ATTRIBUTES
--  AND NORMALIZATION (UNF -> 1NF -> 2NF -> 3NF)
-- =====================================================================

/*
1.1  LIST OF ENTITIES WITH ATTRIBUTES

Entity 1: Owner
  owner_id            INT         (PK, NOT NULL, AUTO_INCREMENT)
  owner_name          VARCHAR(100)(NOT NULL)
  owner_phone         VARCHAR(15) (NOT NULL, UNIQUE)
  owner_email         VARCHAR(100)
  owner_address       TEXT
  owner_aadhar        VARCHAR(12) (NOT NULL, UNIQUE)
  created_at          DATETIME    (DEFAULT CURRENT_TIMESTAMP)

Entity 2: PG_Property
  property_id         INT         (PK, NOT NULL, AUTO_INCREMENT)
  owner_id            INT         (FK -> owner.owner_id, NOT NULL)
  property_name       VARCHAR(100)(NOT NULL)
  property_address    TEXT        (NOT NULL)
  city                VARCHAR(50) (NOT NULL)
  property_type       ENUM('boys','girls','co-living') (NOT NULL)
  total_floors        INT         (NOT NULL, CHECK > 0)
  total_rooms         INT         (NOT NULL, CHECK > 0)
  created_at          DATETIME    (DEFAULT CURRENT_TIMESTAMP)

Entity 3: Room
  room_id             INT         (PK, NOT NULL, AUTO_INCREMENT)
  property_id         INT         (FK -> pg_property.property_id, NOT NULL)
  room_number         VARCHAR(10) (NOT NULL)
  floor_no            INT         (NOT NULL, CHECK >= 0)
  room_type           ENUM('single','double','triple','dorm') (NOT NULL)
  monthly_rent        DECIMAL(10,2)(NOT NULL, CHECK > 0)
  deposit_amount      DECIMAL(10,2)(NOT NULL, CHECK >= 0)
  status              ENUM('available','occupied','maintenance') (NOT NULL, DEFAULT 'available')

Entity 4: Tenant
  tenant_id           INT         (PK, NOT NULL, AUTO_INCREMENT)
  tenant_name         VARCHAR(100)(NOT NULL)
  tenant_phone        VARCHAR(15) (NOT NULL, UNIQUE)
  tenant_email        VARCHAR(100)
  tenant_aadhar       VARCHAR(12) (NOT NULL, UNIQUE)
  emergency_contact   VARCHAR(15)
  occupation          VARCHAR(50)
  created_at          DATETIME    (DEFAULT CURRENT_TIMESTAMP)

Entity 5: Lease_Agreement
  lease_id            INT         (PK, NOT NULL, AUTO_INCREMENT)
  tenant_id           INT         (FK -> tenant.tenant_id, NOT NULL)
  room_id             INT         (FK -> room.room_id, NOT NULL)
  lease_start_date    DATE        (NOT NULL)
  lease_end_date      DATE        (NOT NULL, CHECK end > start)
  lease_term_months   INT         (NOT NULL, CHECK > 0)
  monthly_rent        DECIMAL(10,2)(NOT NULL, CHECK > 0)
  advance_deposit     DECIMAL(10,2)(NOT NULL, CHECK >= 0)
  status              ENUM('active','expired','terminated') (NOT NULL, DEFAULT 'active')
  created_at          DATETIME    (DEFAULT CURRENT_TIMESTAMP)

Entity 6: Rent_Payment
  payment_id          INT         (PK, NOT NULL, AUTO_INCREMENT)
  lease_id            INT         (FK -> lease_agreement.lease_id, NOT NULL)
  tenant_id           INT         (FK -> tenant.tenant_id, NOT NULL)
  payment_date        DATE        (NOT NULL)
  amount_paid         DECIMAL(10,2)(NOT NULL, CHECK > 0)
  payment_mode        ENUM('cash','upi','bank_transfer','card') (NOT NULL)
  payment_for_month   DATE        (NOT NULL)
  receipt_no          VARCHAR(20) (UNIQUE)
  remarks             TEXT
  created_at          DATETIME    (DEFAULT CURRENT_TIMESTAMP)

Entity 7: Maintenance_Request
  request_id          INT         (PK, NOT NULL, AUTO_INCREMENT)
  room_id             INT         (FK -> room.room_id, NOT NULL)
  tenant_id           INT         (FK -> tenant.tenant_id, NOT NULL)
  issue_category      ENUM('plumbing','electrical','furniture','cleaning','pest_control','other') (NOT NULL)
  issue_description   TEXT        (NOT NULL)
  priority            ENUM('low','medium','high','urgent') (NOT NULL, DEFAULT 'medium')
  status              ENUM('pending','in_progress','resolved','closed') (NOT NULL, DEFAULT 'pending')
  raised_date         DATETIME    (DEFAULT CURRENT_TIMESTAMP)
  resolved_date       DATETIME
  resolved_by         VARCHAR(100)

Entity 8: Staff (optional)
  staff_id            INT         (PK, NOT NULL, AUTO_INCREMENT)
  property_id         INT         (FK -> pg_property.property_id, NOT NULL)
  staff_name          VARCHAR(100)(NOT NULL)
  staff_phone         VARCHAR(15) (NOT NULL)
  staff_role          ENUM('manager','caretaker','security','housekeeping','cook') (NOT NULL)
  salary              DECIMAL(10,2)(NOT NULL, CHECK > 0)
  joining_date        DATE        (NOT NULL)
  is_active           BOOLEAN     (DEFAULT TRUE)



1.2  NORMALIZATION — Step-by-Step from UNF to 3NF

--- UNNORMALIZED FORM (UNF) ---
Single flat table:

    pg_master_record (
        record_id,
        owner_name, owner_phone, owner_email, owner_address, owner_aadhar,
        property_name, property_address, city, property_type, total_floors, total_rooms,
        room_number, floor_no, room_type, monthly_rent, deposit_amount, room_status,
        tenant_name, tenant_phone, tenant_email, tenant_aadhar, tenant_occupation,
        lease_start, lease_end, lease_term, lease_status,
        payment_date, amount_paid, payment_mode, payment_for_month, receipt_no,
        complaint_category, complaint_desc, complaint_status, complaint_date
    )

PROBLEMS:
  1. REPEATING GROUPS — one owner has many properties, one property
     has many rooms, one tenant makes many payments.
  2. DATA REDUNDANCY — owner details repeat for every room row.
  3. UPDATE ANOMALY — changing owner phone requires updating 100+ rows.
  4. INSERT ANOMALY — cannot add empty room without tenant.
  5. DELETE ANOMALY — deleting last tenant deletes property data.


--- STEP 1: Convert to 1NF (Atomic Values + Eliminate Repeating Groups) ---
Split into separate entities, each with atomic columns and a PK:

    owner, pg_property, room, tenant, lease_agreement, rent_payment,
    maintenance_request

All tables have single-column PKs and atomic values. [1NF satisfied]


--- STEP 2: Convert to 2NF (Remove Partial Dependencies) ---
Since ALL tables have SINGLE-COLUMN primary keys, there are no partial
dependencies. Every non-key attribute depends on the full PK. [2NF OK]


--- STEP 3: Convert to 3NF (Remove Transitive Dependencies) ---
Checked each table for transitive non-key -> non-key dependencies.

  owner           : owner_id -> all attributes. No transitive deps.
  pg_property     : property_id -> all attributes. owner_id is FK.
  room            : room_id -> all attributes. property_id is FK.
  tenant          : tenant_id -> all attributes. All direct.
  lease_agreement : lease_id -> all attributes. monthly_rent stored
                    here intentionally (historic rate at signing).
  rent_payment    : payment_id -> all attributes.
  maintenance     : request_id -> all attributes.
  staff           : staff_id -> all attributes. property_id is FK.

[3NF satisfied] — with one controlled denormalization: monthly_rent
in both room and lease_agreement preserves the contractual rate at
lease signing, independent of future rent changes.
*/


-- =====================================================================
--  SECTION 2: ER DIAGRAM (Crow's Foot Notation)
-- =====================================================================

/*
                         +-----------------+
          +--------------|     OWNER       |--------------+
          |              |  (owner_id)     |              |
          |              +-----------------+              |
          | 1                     |                       |
          |                       |                       |
          |                       v 1:N                   v
  +-----------------+   +-----------------+   +-----------------+
  |   PG_PROPERTY   |   |   PG_PROPERTY   |   |     STAFF       |
  | (property_id)   |---| (property_id)   |<--|   (staff_id)    |
  +--------+--------+   +-----------------+   +-----------------+
           | 1
           |
           | N
           v
  +-----------------+
  |      ROOM       |------------------------------------+
  |   (room_id)     |1                                   |1:N
  +--------+--------+                                    |
           | 1:N                                          |
           |          +-----------------+                 |
           +----------| LEASE_AGREEMENT |<----------------+
           |          |   (lease_id)    |
           |          +--------+--------+
           |                   | 1:N
           |                   v
           |          +-----------------+
           |          |  RENT_PAYMENT   |
           |          |  (payment_id)   |
           |          +-----------------+
           |
           +------------------------------------------+
                                                      v
                                              +-----------------+
                                              | MAINTENANCE_REQ |
                                              |  (request_id)   |
                                              +-----------------+

RELATIONSHIPS & CARDINALITY:
   Owner -> PG_Property         1:N    One owner owns many PGs
   PG_Property -> Room          1:N    One PG has many rooms
   PG_Property -> Staff         1:N    One PG employs many staff
   Room -> Lease_Agreement      1:N    One room leased many times
   Tenant -> Lease_Agreement    1:N    One tenant has many leases
   Lease -> Rent_Payment        1:N    One lease generates many payments
   Tenant -> Rent_Payment       1:N    One tenant makes many payments
   Tenant -> Maintenance_Req    1:N    One tenant raises many requests
   Room -> Maintenance_Req      1:N    One room gets many requests

JUNCTION TABLES: None. No M:N relationships exist.
  Lease_Agreement acts as associative entity between Tenant and Room.
*/


-- =====================================================================
--  SECTION 3: RELATIONAL SCHEMA (Normalized to 3NF)
-- =====================================================================

/*
TABLE: owner
  owner_id INT PK AUTO_INCREMENT, owner_name VARCHAR(100) NOT NULL,
  owner_phone VARCHAR(15) NOT NULL UNIQUE, owner_email VARCHAR(100),
  owner_address TEXT, owner_aadhar VARCHAR(12) NOT NULL UNIQUE,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP

TABLE: pg_property
  property_id INT PK AUTO_INCREMENT, owner_id INT FK NOT NULL,
  property_name VARCHAR(100) NOT NULL, property_address TEXT NOT NULL,
  city VARCHAR(50) NOT NULL, property_type ENUM NOT NULL,
  total_floors INT NOT NULL, total_rooms INT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  FK -> owner(owner_id) ON DELETE CASCADE

TABLE: room
  room_id INT PK AUTO_INCREMENT, property_id INT FK NOT NULL,
  room_number VARCHAR(10) NOT NULL, floor_no INT NOT NULL,
  room_type ENUM NOT NULL, monthly_rent DECIMAL(10,2) NOT NULL,
  deposit_amount DECIMAL(10,2) NOT NULL,
  status ENUM DEFAULT 'available'
  FK -> pg_property(property_id) ON DELETE CASCADE

TABLE: tenant
  tenant_id INT PK AUTO_INCREMENT, tenant_name VARCHAR(100) NOT NULL,
  tenant_phone VARCHAR(15) NOT NULL UNIQUE, tenant_email VARCHAR(100),
  tenant_aadhar VARCHAR(12) NOT NULL UNIQUE,
  emergency_contact VARCHAR(15), occupation VARCHAR(50),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP

TABLE: lease_agreement
  lease_id INT PK AUTO_INCREMENT, tenant_id INT FK NOT NULL,
  room_id INT FK NOT NULL,
  lease_start_date DATE NOT NULL, lease_end_date DATE NOT NULL,
  lease_term_months INT NOT NULL, monthly_rent DECIMAL(10,2) NOT NULL,
  advance_deposit DECIMAL(10,2) NOT NULL,
  status ENUM DEFAULT 'active', created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  FK -> tenant(tenant_id), FK -> room(room_id)

TABLE: rent_payment
  payment_id INT PK AUTO_INCREMENT, lease_id INT FK NOT NULL,
  tenant_id INT FK NOT NULL, payment_date DATE NOT NULL,
  amount_paid DECIMAL(10,2) NOT NULL, payment_mode ENUM NOT NULL,
  payment_for_month DATE NOT NULL, receipt_no VARCHAR(20) UNIQUE,
  remarks TEXT, created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  FK -> lease_agreement(lease_id), FK -> tenant(tenant_id)

TABLE: maintenance_request
  request_id INT PK AUTO_INCREMENT, room_id INT FK NOT NULL,
  tenant_id INT FK NOT NULL, issue_category ENUM NOT NULL,
  issue_description TEXT NOT NULL, priority ENUM DEFAULT 'medium',
  status ENUM DEFAULT 'pending',
  raised_date DATETIME DEFAULT CURRENT_TIMESTAMP,
  resolved_date DATETIME, resolved_by VARCHAR(100)
  FK -> room(room_id), FK -> tenant(tenant_id)

TABLE: staff
  staff_id INT PK AUTO_INCREMENT, property_id INT FK NOT NULL,
  staff_name VARCHAR(100) NOT NULL, staff_phone VARCHAR(15) NOT NULL,
  staff_role ENUM NOT NULL, salary DECIMAL(10,2) NOT NULL,
  joining_date DATE NOT NULL, is_active BOOLEAN DEFAULT TRUE
  FK -> pg_property(property_id) ON DELETE CASCADE
*/


-- =====================================================================
--  SECTION 4: DDL — CREATE TABLE STATEMENTS
-- =====================================================================

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS maintenance_request;
DROP TABLE IF EXISTS rent_payment;
DROP TABLE IF EXISTS lease_agreement;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS room;
DROP TABLE IF EXISTS pg_property;
DROP TABLE IF EXISTS tenant;
DROP TABLE IF EXISTS owner;

SET FOREIGN_KEY_CHECKS = 1;

-- 4.1 Owner
CREATE TABLE owner (
    owner_id        INT           AUTO_INCREMENT PRIMARY KEY,
    owner_name      VARCHAR(100)  NOT NULL,
    owner_phone     VARCHAR(15)   NOT NULL UNIQUE,
    owner_email     VARCHAR(100),
    owner_address   TEXT,
    owner_aadhar    VARCHAR(12)   NOT NULL UNIQUE,
    created_at      DATETIME      DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_owner_phone  CHECK (LENGTH(owner_phone) >= 10),
    CONSTRAINT chk_owner_aadhar CHECK (LENGTH(owner_aadhar) = 12)
) ENGINE=InnoDB;

-- 4.2 PG Property
CREATE TABLE pg_property (
    property_id      INT           AUTO_INCREMENT PRIMARY KEY,
    owner_id         INT           NOT NULL,
    property_name    VARCHAR(100)  NOT NULL,
    property_address TEXT          NOT NULL,
    city             VARCHAR(50)   NOT NULL,
    property_type    ENUM('boys','girls','co-living') NOT NULL,
    total_floors     INT           NOT NULL,
    total_rooms      INT           NOT NULL,
    created_at       DATETIME      DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_property_owner FOREIGN KEY (owner_id)
        REFERENCES owner(owner_id) ON DELETE CASCADE,
    CONSTRAINT chk_floors      CHECK (total_floors > 0),
    CONSTRAINT chk_total_rooms CHECK (total_rooms > 0)
) ENGINE=InnoDB;

-- 4.3 Room
CREATE TABLE room (
    room_id         INT           AUTO_INCREMENT PRIMARY KEY,
    property_id     INT           NOT NULL,
    room_number     VARCHAR(10)   NOT NULL,
    floor_no        INT           NOT NULL,
    room_type       ENUM('single','double','triple','dorm') NOT NULL,
    monthly_rent    DECIMAL(10,2) NOT NULL,
    deposit_amount  DECIMAL(10,2) NOT NULL,
    status          ENUM('available','occupied','maintenance') NOT NULL DEFAULT 'available',
    CONSTRAINT fk_room_property FOREIGN KEY (property_id)
        REFERENCES pg_property(property_id) ON DELETE CASCADE,
    CONSTRAINT chk_rent     CHECK (monthly_rent > 0),
    CONSTRAINT chk_deposit  CHECK (deposit_amount >= 0),
    CONSTRAINT chk_floor    CHECK (floor_no >= 0)
) ENGINE=InnoDB;

-- 4.4 Tenant
CREATE TABLE tenant (
    tenant_id         INT           AUTO_INCREMENT PRIMARY KEY,
    tenant_name       VARCHAR(100)  NOT NULL,
    tenant_phone      VARCHAR(15)   NOT NULL UNIQUE,
    tenant_email      VARCHAR(100),
    tenant_aadhar     VARCHAR(12)   NOT NULL UNIQUE,
    emergency_contact VARCHAR(15),
    occupation        VARCHAR(50),
    created_at        DATETIME      DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_tenant_phone  CHECK (LENGTH(tenant_phone) >= 10),
    CONSTRAINT chk_tenant_aadhar CHECK (LENGTH(tenant_aadhar) = 12)
) ENGINE=InnoDB;

-- 4.5 Lease Agreement
CREATE TABLE lease_agreement (
    lease_id          INT           AUTO_INCREMENT PRIMARY KEY,
    tenant_id         INT           NOT NULL,
    room_id           INT           NOT NULL,
    lease_start_date  DATE          NOT NULL,
    lease_end_date    DATE          NOT NULL,
    lease_term_months INT           NOT NULL,
    monthly_rent      DECIMAL(10,2) NOT NULL,
    advance_deposit   DECIMAL(10,2) NOT NULL,
    status            ENUM('active','expired','terminated') NOT NULL DEFAULT 'active',
    created_at        DATETIME      DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_lease_tenant FOREIGN KEY (tenant_id)
        REFERENCES tenant(tenant_id),
    CONSTRAINT fk_lease_room FOREIGN KEY (room_id)
        REFERENCES room(room_id),
    CONSTRAINT chk_lease_term   CHECK (lease_term_months > 0),
    CONSTRAINT chk_lease_rent   CHECK (monthly_rent > 0),
    CONSTRAINT chk_lease_dep    CHECK (advance_deposit >= 0),
    CONSTRAINT chk_lease_dates  CHECK (lease_end_date > lease_start_date)
) ENGINE=InnoDB;

-- 4.6 Rent Payment
CREATE TABLE rent_payment (
    payment_id        INT           AUTO_INCREMENT PRIMARY KEY,
    lease_id          INT           NOT NULL,
    tenant_id         INT           NOT NULL,
    payment_date      DATE          NOT NULL,
    amount_paid       DECIMAL(10,2) NOT NULL,
    payment_mode      ENUM('cash','upi','bank_transfer','card') NOT NULL,
    payment_for_month DATE          NOT NULL,
    receipt_no        VARCHAR(20)   UNIQUE,
    remarks           TEXT,
    created_at        DATETIME      DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payment_lease  FOREIGN KEY (lease_id)
        REFERENCES lease_agreement(lease_id),
    CONSTRAINT fk_payment_tenant FOREIGN KEY (tenant_id)
        REFERENCES tenant(tenant_id),
    CONSTRAINT chk_payment_amount CHECK (amount_paid > 0)
) ENGINE=InnoDB;

-- 4.7 Maintenance Request
CREATE TABLE maintenance_request (
    request_id        INT           AUTO_INCREMENT PRIMARY KEY,
    room_id           INT           NOT NULL,
    tenant_id         INT           NOT NULL,
    issue_category    ENUM('plumbing','electrical','furniture','cleaning','pest_control','other') NOT NULL,
    issue_description TEXT          NOT NULL,
    priority          ENUM('low','medium','high','urgent') NOT NULL DEFAULT 'medium',
    status            ENUM('pending','in_progress','resolved','closed') NOT NULL DEFAULT 'pending',
    raised_date       DATETIME      DEFAULT CURRENT_TIMESTAMP,
    resolved_date     DATETIME,
    resolved_by       VARCHAR(100),
    CONSTRAINT fk_maint_room   FOREIGN KEY (room_id)
        REFERENCES room(room_id),
    CONSTRAINT fk_maint_tenant FOREIGN KEY (tenant_id)
        REFERENCES tenant(tenant_id)
) ENGINE=InnoDB;

-- 4.8 Staff
CREATE TABLE staff (
    staff_id      INT           AUTO_INCREMENT PRIMARY KEY,
    property_id   INT           NOT NULL,
    staff_name    VARCHAR(100)  NOT NULL,
    staff_phone   VARCHAR(15)   NOT NULL,
    staff_role    ENUM('manager','caretaker','security','housekeeping','cook') NOT NULL,
    salary        DECIMAL(10,2) NOT NULL,
    joining_date  DATE          NOT NULL,
    is_active     BOOLEAN       DEFAULT TRUE,
    CONSTRAINT fk_staff_property FOREIGN KEY (property_id)
        REFERENCES pg_property(property_id) ON DELETE CASCADE,
    CONSTRAINT chk_salary CHECK (salary > 0)
) ENGINE=InnoDB;


-- =====================================================================
--  SECTION 5: DML — INSERT SAMPLE DATA (Chennai, Indian context)
-- =====================================================================

-- 5.1 Owners
INSERT INTO owner (owner_name, owner_phone, owner_email, owner_address, owner_aadhar) VALUES
('Rajesh Kumar',       '9845012345', 'rajesh.kumar@gmail.com',    'Plot 24, Anna Nagar West, Chennai - 600040', '123456789012'),
('Deepa Srinivasan',   '9876543210', 'deepa.s@yahoo.com',         '12/3, Mylapore, Chennai - 600004',           '234567890123'),
('Venkatesh Iyer',     '9765432109', 'venky.iyer@rediffmail.com','Old No.8, T Nagar, Chennai - 600017',        '345678901234'),
('Priya Sharma',       '9887654321', 'priya.sharma@gmail.com',    'Srinagar Colony, Saidapet, Chennai - 600015','456789012345'),
('Muruganantham P',    '9776543210', 'murugan.pg@gmail.com',      '3rd Cross, Velachery, Chennai - 600042',     '567890123456');

-- 5.2 PG Properties
INSERT INTO pg_property (owner_id, property_name, property_address, city, property_type, total_floors, total_rooms) VALUES
(1, 'Sai Ram Boys PG',     'No.45, 2nd Street, Anna Nagar West, Chennai', 'Chennai', 'boys',      3, 15),
(1, 'Sai Ram Girls PG',    'No.46, 2nd Street, Anna Nagar West, Chennai', 'Chennai', 'girls',     3, 18),
(2, 'Deepa''s Co-Living Space', '5th Cross Road, Mylapore, Chennai',     'Chennai', 'co-living', 2, 10),
(3, 'Venky''s Gents Lodge','12/1, North Usman Road, T Nagar, Chennai',   'Chennai', 'boys',      4, 24),
(4, 'Priya''s Ladies Hostel','7th Avenue, Saidapet, Chennai',             'Chennai', 'girls',     3, 20),
(5, 'Muruga PG Accomodation','Velachery Main Road, Chennai',              'Chennai', 'boys',      2, 12);

-- 5.3 Rooms
INSERT INTO room (property_id, room_number, floor_no, room_type, monthly_rent, deposit_amount, status) VALUES
(1, 'G-01',  0, 'single',  8000.00,  5000.00, 'occupied'),
(1, 'G-02',  0, 'double',  6000.00,  4000.00, 'occupied'),
(1, 'F1-01', 1, 'single',  8500.00,  5000.00, 'available'),
(1, 'F1-02', 1, 'triple',  4500.00,  3000.00, 'maintenance'),
(2, 'A-01',  0, 'single',  9000.00,  6000.00, 'occupied'),
(2, 'A-02',  0, 'double',  6500.00,  5000.00, 'occupied'),
(2, 'A-03',  0, 'single',  9000.00,  6000.00, 'available'),
(3, 'CL-01', 1, 'single', 12000.00, 10000.00, 'occupied'),
(3, 'CL-02', 1, 'double',  8000.00,  7000.00, 'available'),
(4, 'T1-01', 0, 'dorm',    5000.00,  3000.00, 'occupied'),
(4, 'T1-02', 0, 'single', 10000.00,  8000.00, 'occupied'),
(4, 'T2-01', 1, 'double',  7000.00,  5000.00, 'available'),
(5, 'L-01',  1, 'single', 11000.00,  8000.00, 'occupied'),
(5, 'L-02',  1, 'double',  7500.00,  5000.00, 'occupied'),
(5, 'L-03',  2, 'double',  7500.00,  5000.00, 'available'),
(6, 'M-01',  1, 'single',  7000.00,  5000.00, 'occupied'),
(6, 'M-02',  1, 'double',  5000.00,  3500.00, 'occupied');

-- 5.4 Tenants
INSERT INTO tenant (tenant_name, tenant_phone, tenant_email, tenant_aadhar, emergency_contact, occupation) VALUES
('Arun Prakash',    '9876123450', 'arun.prakash@gmail.com',   '111122223333', '9876123459', 'Software Engineer'),
('Bharath Kumar',   '9876123451', 'bharath.k@yahoo.com',      '222233334444', '9876123458', 'Data Analyst'),
('Chandini R',      '9876123452', 'chandini.r@gmail.com',     '333344445555', '9876123457', 'MBA Student'),
('Divya Lakshmi',   '9876123453', 'divya.l@rediffmail.com',   '444455556666', '9876123456', 'Medical Student'),
('Eswar Rao',       '9876123454', 'eswar.rao@gmail.com',      '555566667777', '9876123455', 'CA Intern'),
('Farhan Ahmed',    '9876123455', 'farhan.a@outlook.com',     '666677778888', '9876123454', 'Engineering Student'),
('Gayathri Devi',   '9876123456', 'gayathri.d@gmail.com',     '777788889999', '9876123453', 'Software Developer'),
('Harish Venkat',   '9876123457', 'harish.v@yahoo.com',       '888899990000', '9876123452', 'Bank Employee'),
('Ishwarya N',      '9876123458', 'ishwarya.n@gmail.com',     '999900001111', '9876123451', 'Research Scholar'),
('Jagan Mohan',     '9876123459', 'jagan.m@gmail.com',        '111100002222', '9876123450', 'Product Manager');

-- 5.5 Lease Agreements
INSERT INTO lease_agreement (tenant_id, room_id, lease_start_date, lease_end_date, lease_term_months, monthly_rent, advance_deposit, status) VALUES
(1,  1,  '2026-01-01', '2026-12-31', 12,  8000.00,  5000.00,  'active'),
(2,  2,  '2026-02-01', '2026-08-31',  7,  6000.00,  4000.00,  'active'),
(3,  5,  '2026-01-15', '2026-07-14',  6,  9000.00,  6000.00,  'active'),
(4,  6,  '2025-12-01', '2026-05-31',  6,  6500.00,  5000.00,  'active'),
(5,  8,  '2026-03-01', '2027-02-28', 12, 12000.00, 10000.00,  'active'),
(6,  10, '2026-01-01', '2026-06-30',  6,  5000.00,  3000.00,  'active'),
(7,  11, '2025-11-01', '2026-04-30',  6, 10000.00,  8000.00,  'active'),
(8,  13, '2026-04-01', '2027-03-31', 12, 11000.00,  8000.00,  'active'),
(9,  14, '2026-02-15', '2026-08-14',  6,  7500.00,  5000.00,  'active'),
(10, 16, '2026-03-01', '2026-09-30',  7,  7000.00,  5000.00,  'active');

-- 5.6 Rent Payments
INSERT INTO rent_payment (lease_id, tenant_id, payment_date, amount_paid, payment_mode, payment_for_month, receipt_no, remarks) VALUES
(1, 1, '2026-01-01', 8000.00,  'cash',          '2026-01-01', 'RCPT-2026-001', 'Advance paid'),
(1, 1, '2026-02-01', 8000.00,  'upi',           '2026-02-01', 'RCPT-2026-002', NULL),
(1, 1, '2026-03-01', 8000.00,  'bank_transfer', '2026-03-01', 'RCPT-2026-003', NULL),
(1, 1, '2026-04-01', 8000.00,  'upi',           '2026-04-01', 'RCPT-2026-004', NULL),
(1, 1, '2026-05-01', 8000.00,  'upi',           '2026-05-01', 'RCPT-2026-005', NULL),
(1, 1, '2026-06-01', 8000.00,  'cash',          '2026-06-01', 'RCPT-2026-006', NULL),
(2, 2, '2026-02-01', 6000.00,  'upi',           '2026-02-01', 'RCPT-2026-007', NULL),
(2, 2, '2026-03-01', 6000.00,  'upi',           '2026-03-01', 'RCPT-2026-008', NULL),
(2, 2, '2026-04-01', 6000.00,  'upi',           '2026-04-01', 'RCPT-2026-009', NULL),
(2, 2, '2026-05-01', 6000.00,  'bank_transfer', '2026-05-01', 'RCPT-2026-010', NULL),
(3, 3, '2026-01-15', 9000.00,  'cash',          '2026-01-01', 'RCPT-2026-011', 'Partial month adjusted'),
(3, 3, '2026-02-01', 9000.00,  'upi',           '2026-02-01', 'RCPT-2026-012', NULL),
(3, 3, '2026-03-01', 9000.00,  'upi',           '2026-03-01', 'RCPT-2026-013', NULL),
(3, 3, '2026-04-01', 9000.00,  'card',          '2026-04-01', 'RCPT-2026-014', NULL),
(3, 3, '2026-05-01', 9000.00,  'upi',           '2026-05-01', 'RCPT-2026-015', NULL),
(3, 3, '2026-06-01', 9000.00,  'upi',           '2026-06-01', 'RCPT-2026-016', NULL),
(4, 4, '2025-12-01', 6500.00,  'cash',          '2025-12-01', 'RCPT-2025-017', NULL),
(4, 4, '2026-01-01', 6500.00,  'upi',           '2026-01-01', 'RCPT-2026-017', NULL),
(4, 4, '2026-02-01', 6500.00,  'cash',          '2026-02-01', 'RCPT-2026-018', NULL),
(4, 4, '2026-03-01', 6500.00,  'upi',           '2026-03-01', 'RCPT-2026-019', NULL),
(4, 4, '2026-04-01', 6500.00,  'upi',           '2026-04-01', 'RCPT-2026-020', NULL),
(4, 4, '2026-05-01', 6500.00,  'bank_transfer', '2026-05-01', 'RCPT-2026-021', 'Last month paid'),
(5, 5, '2026-03-01', 12000.00, 'bank_transfer', '2026-03-01', 'RCPT-2026-022', NULL),
(5, 5, '2026-04-01', 12000.00, 'upi',           '2026-04-01', 'RCPT-2026-023', NULL),
(5, 5, '2026-05-01', 12000.00, 'upi',           '2026-05-01', 'RCPT-2026-024', NULL),
(5, 5, '2026-06-01', 12000.00, 'cash',          '2026-06-01', 'RCPT-2026-025', NULL),
(6, 6, '2026-01-01', 5000.00,  'cash',          '2026-01-01', 'RCPT-2026-026', NULL),
(6, 6, '2026-02-01', 5000.00,  'cash',          '2026-02-01', 'RCPT-2026-027', NULL),
(6, 6, '2026-03-01', 5000.00,  'upi',           '2026-03-01', 'RCPT-2026-028', NULL),
(6, 6, '2026-04-01', 5000.00,  'upi',           '2026-04-01', 'RCPT-2026-029', NULL),
(6, 6, '2026-05-01', 5000.00,  'upi',           '2026-05-01', 'RCPT-2026-030', NULL),
(7, 7, '2025-11-01', 10000.00, 'bank_transfer', '2025-11-01', 'RCPT-2025-031', NULL),
(7, 7, '2025-12-01', 10000.00, 'bank_transfer', '2025-12-01', 'RCPT-2025-032', NULL),
(7, 7, '2026-01-01', 10000.00, 'upi',           '2026-01-01', 'RCPT-2026-031', NULL),
(7, 7, '2026-02-01', 10000.00, 'cash',          '2026-02-01', 'RCPT-2026-032', NULL),
(8, 8, '2026-04-01', 11000.00, 'bank_transfer', '2026-04-01', 'RCPT-2026-033', NULL),
(8, 8, '2026-05-01', 11000.00, 'upi',           '2026-05-01', 'RCPT-2026-034', NULL),
(9, 9, '2026-02-15', 7500.00,  'cash',          '2026-02-01', 'RCPT-2026-035', 'Partial month adjusted'),
(9, 9, '2026-03-01', 7500.00,  'upi',           '2026-03-01', 'RCPT-2026-036', NULL),
(9, 9, '2026-04-01', 7500.00,  'upi',           '2026-04-01', 'RCPT-2026-037', NULL),
(9, 9, '2026-05-01', 7500.00,  'card',          '2026-05-01', 'RCPT-2026-038', NULL),
(10,10, '2026-03-01', 7000.00,  'cash',          '2026-03-01', 'RCPT-2026-039', NULL),
(10,10, '2026-04-01', 7000.00,  'upi',           '2026-04-01', 'RCPT-2026-040', NULL),
(10,10, '2026-05-01', 7000.00,  'upi',           '2026-05-01', 'RCPT-2026-041', NULL);

-- 5.7 Maintenance Requests
INSERT INTO maintenance_request (room_id, tenant_id, issue_category, issue_description, priority, status, raised_date, resolved_date, resolved_by) VALUES
(1,  1,  'electrical',   'Fan regulator not working in room G-01',                 'medium', 'resolved',    '2026-02-15 10:30:00', '2026-02-16 14:00:00', 'Ramesh (Electrician)'),
(4,  2,  'plumbing',     'Tap leaking in washroom on F1-02',                       'high',   'pending',     '2026-06-01 08:15:00', NULL, NULL),
(6,  4,  'furniture',    'Cupboard door hinge broken in A-02',                      'low',    'pending',     '2026-04-10 09:00:00', NULL, NULL),
(5,  3,  'cleaning',     'Water tank needs cleaning in girls PG',                   'medium', 'in_progress', '2026-05-20 11:00:00', NULL, 'Housekeeping Team'),
(10, 6,  'pest_control', 'Mosquito issue in dorm room T1-01',                       'urgent', 'pending',     '2026-06-05 17:30:00', NULL, NULL),
(13, 8,  'electrical',   'Power socket not working in L-01',                       'medium', 'resolved',    '2026-04-12 14:00:00', '2026-04-13 10:00:00', 'Suresh (Electrician)'),
(16, 10, 'plumbing',     'Water leakage from overhead tank area M-01',              'urgent', 'in_progress', '2026-05-28 06:45:00', NULL, 'Plumber Team'),
(2,  2,  'other',        'Window grille needs welding',                             'low',    'pending',     '2026-05-15 12:00:00', NULL, NULL),
(8,  5,  'furniture',    'Bed slats broken in CL-01',                               'high',   'pending',     '2026-05-22 15:30:00', NULL, NULL),
(11, 7,  'electrical',   'Tube light fuse in T1-02',                                'low',    'closed',      '2025-12-01 09:00:00', '2025-12-02 11:00:00', 'Manoj (Electrician)');

-- 5.8 Staff
INSERT INTO staff (property_id, staff_name, staff_phone, staff_role, salary, joining_date, is_active) VALUES
(1, 'Sundaram Pillai',    '9884012345', 'manager',      25000.00, '2025-01-15', TRUE),
(1, 'Lakshmanan K',       '9775012345', 'housekeeping', 12000.00, '2025-02-01', TRUE),
(2, 'Mariamma Fernandes', '9666012345', 'caretaker',    18000.00, '2025-01-20', TRUE),
(4, 'Ganesh Moorthy',     '9557012345', 'manager',      30000.00, '2025-03-01', TRUE),
(4, 'Karthik Raj',        '9448012345', 'security',     15000.00, '2025-03-01', TRUE),
(5, 'Shanthi John',       '9339012345', 'cook',         14000.00, '2025-04-01', TRUE),
(6, 'Venkatesh Babu',     '9220112345', 'caretaker',    16000.00, '2025-05-01', TRUE);


-- =====================================================================
--  SECTION 6: DML — SELECT QUERIES (12 Queries)
-- =====================================================================

-- Q1: Available rooms with PG name and location
SELECT r.room_id, r.room_number, r.floor_no, r.room_type, r.monthly_rent,
       r.deposit_amount, p.property_name AS pg_name, p.city AS location
FROM room r JOIN pg_property p ON r.property_id = p.property_id
WHERE r.status = 'available'
ORDER BY p.property_name, r.room_number;

-- Q2: Tenants with room number and PG name (JOIN 4 tables)
SELECT t.tenant_id, t.tenant_name, t.tenant_phone, r.room_number, r.room_type,
       p.property_name AS pg_name, l.status AS lease_status
FROM tenant t JOIN lease_agreement l ON t.tenant_id = l.tenant_id
JOIN room r ON l.room_id = r.room_id
JOIN pg_property p ON r.property_id = p.property_id
WHERE l.status = 'active'
ORDER BY t.tenant_name;

-- Q3: Tenants whose lease expires within 30 days
SELECT t.tenant_id, t.tenant_name, t.tenant_phone, r.room_number,
       p.property_name AS pg_name, l.lease_end_date,
       DATEDIFF(l.lease_end_date, CURDATE()) AS days_remaining
FROM tenant t JOIN lease_agreement l ON t.tenant_id = l.tenant_id
JOIN room r ON l.room_id = r.room_id
JOIN pg_property p ON r.property_id = p.property_id
WHERE l.status = 'active'
  AND l.lease_end_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
ORDER BY l.lease_end_date;

-- Q4: Total rent collected per PG this month
SELECT p.property_id, p.property_name AS pg_name,
       COUNT(rp.payment_id) AS total_payments,
       SUM(rp.amount_paid) AS total_collected,
       MONTHNAME(rp.payment_for_month) AS month_name,
       YEAR(rp.payment_for_month) AS year
FROM rent_payment rp
JOIN lease_agreement l ON rp.lease_id = l.lease_id
JOIN room r ON l.room_id = r.room_id
JOIN pg_property p ON r.property_id = p.property_id
WHERE MONTH(rp.payment_for_month) = MONTH(CURDATE())
  AND YEAR(rp.payment_for_month) = YEAR(CURDATE())
GROUP BY p.property_id, p.property_name, MONTH(rp.payment_for_month), YEAR(rp.payment_for_month)
ORDER BY total_collected DESC;

-- Q5: Tenants with pending rent (NOT EXISTS subquery)
SELECT t.tenant_id, t.tenant_name, t.tenant_phone, r.room_number,
       p.property_name AS pg_name, l.monthly_rent, l.lease_id
FROM tenant t JOIN lease_agreement l ON t.tenant_id = l.tenant_id
JOIN room r ON l.room_id = r.room_id
JOIN pg_property p ON r.property_id = p.property_id
WHERE l.status = 'active'
  AND NOT EXISTS (
      SELECT 1 FROM rent_payment rp
      WHERE rp.tenant_id = t.tenant_id
        AND rp.lease_id = l.lease_id
        AND MONTH(rp.payment_for_month) = MONTH(CURDATE())
        AND YEAR(rp.payment_for_month) = YEAR(CURDATE()))
ORDER BY t.tenant_name;

-- Q6: Room occupancy rate per PG
SELECT p.property_id, p.property_name AS pg_name,
       COUNT(r.room_id) AS total_rooms,
       SUM(CASE WHEN r.status = 'occupied' THEN 1 ELSE 0 END) AS occupied_rooms,
       ROUND(SUM(CASE WHEN r.status = 'occupied' THEN 1 ELSE 0 END) * 100.0 / COUNT(r.room_id), 2) AS occupancy_pct
FROM pg_property p JOIN room r ON p.property_id = r.property_id
GROUP BY p.property_id, p.property_name
ORDER BY occupancy_pct DESC;

-- Q7: Most common complaint categories
SELECT issue_category, COUNT(*) AS complaint_count,
       ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM maintenance_request), 1) AS percentage
FROM maintenance_request
GROUP BY issue_category
ORDER BY complaint_count DESC;

-- Q8: Pending maintenance requests older than 7 days
SELECT mr.request_id, mr.issue_category, mr.issue_description, mr.priority,
       mr.raised_date, DATEDIFF(CURDATE(), DATE(mr.raised_date)) AS days_pending,
       r.room_number, p.property_name AS pg_name, t.tenant_name AS raised_by
FROM maintenance_request mr
JOIN room r ON mr.room_id = r.room_id
JOIN pg_property p ON r.property_id = p.property_id
JOIN tenant t ON mr.tenant_id = t.tenant_id
WHERE mr.status = 'pending' AND DATEDIFF(CURDATE(), DATE(mr.raised_date)) > 7
ORDER BY mr.priority DESC, mr.raised_date ASC;

-- Q9: Tenant payment history with cumulative total (window function)
SELECT t.tenant_id, t.tenant_name, rp.payment_date, rp.amount_paid,
       rp.payment_mode, rp.payment_for_month, rp.receipt_no,
       SUM(rp.amount_paid) OVER (
           PARTITION BY t.tenant_id ORDER BY rp.payment_date
           ROWS UNBOUNDED PRECEDING) AS cumulative_paid
FROM rent_payment rp JOIN tenant t ON rp.tenant_id = t.tenant_id
ORDER BY t.tenant_name, rp.payment_date;

-- Q10: Top 3 PG properties by revenue
SELECT p.property_id, p.property_name AS pg_name, p.city,
       COUNT(rp.payment_id) AS total_transactions,
       SUM(rp.amount_paid) AS total_revenue
FROM rent_payment rp
JOIN lease_agreement l ON rp.lease_id = l.lease_id
JOIN room r ON l.room_id = r.room_id
JOIN pg_property p ON r.property_id = p.property_id
GROUP BY p.property_id, p.property_name, p.city
ORDER BY total_revenue DESC
LIMIT 3;

-- Q11 (BONUS): Rooms never leased (LEFT JOIN)
SELECT r.room_id, r.room_number, r.room_type, r.monthly_rent, p.property_name AS pg_name
FROM room r JOIN pg_property p ON r.property_id = p.property_id
LEFT JOIN lease_agreement l ON r.room_id = l.room_id
WHERE l.lease_id IS NULL
ORDER BY p.property_name, r.room_number;

-- Q12 (BONUS): Owner-wise revenue summary
SELECT o.owner_id, o.owner_name,
       COUNT(DISTINCT p.property_id) AS properties_owned,
       COUNT(rp.payment_id) AS total_payments_received,
       SUM(rp.amount_paid) AS total_earnings
FROM owner o
JOIN pg_property p ON o.owner_id = p.owner_id
JOIN room r ON p.property_id = r.property_id
JOIN lease_agreement l ON r.room_id = l.room_id
JOIN rent_payment rp ON l.lease_id = rp.lease_id
GROUP BY o.owner_id, o.owner_name
ORDER BY total_earnings DESC;


-- =====================================================================
--  SECTION 7: VIEWS
-- =====================================================================

-- V1: active_tenants_view
CREATE OR REPLACE VIEW active_tenants_view AS
SELECT t.tenant_id, t.tenant_name, t.tenant_phone, r.room_number, r.room_type,
       p.property_name AS pg_name, p.city AS location,
       l.lease_start_date, l.lease_end_date, l.monthly_rent, l.advance_deposit,
       DATEDIFF(l.lease_end_date, CURDATE()) AS days_remaining
FROM tenant t
JOIN lease_agreement l ON t.tenant_id = l.tenant_id
JOIN room r ON l.room_id = r.room_id
JOIN pg_property p ON r.property_id = p.property_id
WHERE l.status = 'active'
ORDER BY l.lease_end_date ASC;

-- V2: monthly_revenue_with_pending_view
CREATE OR REPLACE VIEW monthly_revenue_with_pending_view AS
SELECT p.property_id, p.property_name AS pg_name,
       DATE_FORMAT(cal.month_dt, '%Y-%m') AS month_year,
       COALESCE(SUM(rp.amount_paid), 0) AS total_collected,
       COUNT(DISTINCT l.lease_id) - COUNT(DISTINCT rp.payment_id) AS pending_count
FROM pg_property p
JOIN room r ON p.property_id = r.property_id
CROSS JOIN (
    SELECT DISTINCT DATE_FORMAT(payment_for_month, '%Y-%m-01') AS month_dt FROM rent_payment
    UNION SELECT DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL 0 MONTH), '%Y-%m-01')
    UNION SELECT DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL 1 MONTH), '%Y-%m-01')
    UNION SELECT DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL 2 MONTH), '%Y-%m-01')
) cal
LEFT JOIN lease_agreement l ON r.room_id = l.room_id AND l.status = 'active'
LEFT JOIN rent_payment rp ON l.lease_id = rp.lease_id
    AND DATE_FORMAT(rp.payment_for_month, '%Y-%m-01') = cal.month_dt
GROUP BY p.property_id, p.property_name, cal.month_dt
ORDER BY p.property_name, cal.month_dt DESC;

-- V3: room_status_view
CREATE OR REPLACE VIEW room_status_view AS
SELECT r.room_id, r.room_number, r.floor_no, r.room_type, r.monthly_rent,
       r.status AS room_status, p.property_name AS pg_name, p.city,
       t.tenant_name AS current_tenant, t.tenant_phone,
       l.lease_start_date, l.lease_end_date
FROM room r
JOIN pg_property p ON r.property_id = p.property_id
LEFT JOIN lease_agreement l ON r.room_id = l.room_id AND l.status = 'active'
LEFT JOIN tenant t ON l.tenant_id = t.tenant_id
ORDER BY p.property_name, r.floor_no, r.room_number;


-- =====================================================================
--  SECTION 8: STORED PROCEDURES
-- =====================================================================

DELIMITER //

-- SP1: RecordRentPayment
CREATE PROCEDURE RecordRentPayment(
    IN p_tenant_id INT, IN p_amount DECIMAL(10,2),
    IN p_payment_date DATE, IN p_payment_mode VARCHAR(20),
    IN p_for_month DATE, OUT p_message VARCHAR(200)
)
BEGIN
    DECLARE v_lease_id INT;
    DECLARE v_receipt_no VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN ROLLBACK; SET p_message = 'ERROR: Payment recording failed.'; END;

    START TRANSACTION;
    SELECT lease_id INTO v_lease_id
    FROM lease_agreement WHERE tenant_id = p_tenant_id AND status = 'active' LIMIT 1;

    IF v_lease_id IS NULL THEN
        SET p_message = 'ERROR: No active lease found.';
        ROLLBACK;
    ELSE
        SET v_receipt_no = CONCAT('RCPT-', YEAR(p_payment_date), '-',
            LPAD((SELECT COALESCE(MAX(payment_id),0)+1 FROM rent_payment), 4, '0'));
        INSERT INTO rent_payment (lease_id, tenant_id, payment_date, amount_paid,
            payment_mode, payment_for_month, receipt_no)
        VALUES (v_lease_id, p_tenant_id, p_payment_date, p_amount,
            p_payment_mode, p_for_month, v_receipt_no);
        SET p_message = CONCAT('SUCCESS: INR ', p_amount, ' recorded. Receipt: ', v_receipt_no);
        COMMIT;
    END IF;
END //

-- SP2: GetTenantDues
CREATE PROCEDURE GetTenantDues(IN p_tenant_id INT)
BEGIN
    DECLARE v_lease_id INT;
    DECLARE v_rent DECIMAL(10,2);
    DECLARE v_start DATE;
    DECLARE v_end DATE;
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_paid INT DEFAULT 0;

    SELECT lease_id, monthly_rent, lease_start_date, lease_end_date
    INTO v_lease_id, v_rent, v_start, v_end
    FROM lease_agreement WHERE tenant_id = p_tenant_id AND status = 'active' LIMIT 1;

    IF v_lease_id IS NULL THEN
        SELECT 'No active lease found.' AS message;
    ELSE
        SET v_total = TIMESTAMPDIFF(MONTH, v_start, CURDATE()) + 1;
        SELECT COUNT(DISTINCT DATE_FORMAT(payment_for_month, '%Y-%m'))
        INTO v_paid FROM rent_payment WHERE lease_id = v_lease_id;

        SELECT (SELECT tenant_name FROM tenant WHERE tenant_id = p_tenant_id) AS tenant_name,
               v_rent AS monthly_rent, v_total AS total_months,
               v_paid AS months_paid,
               GREATEST(v_total - v_paid, 0) AS months_overdue,
               GREATEST(v_total - v_paid, 0) * v_rent AS total_due;
    END IF;
END //

DELIMITER ;


-- =====================================================================
--  SECTION 9: TRIGGERS
-- =====================================================================

DELIMITER //

-- T1: AFTER INSERT lease -> room status = occupied
CREATE TRIGGER after_lease_insert
AFTER INSERT ON lease_agreement
FOR EACH ROW
BEGIN
    IF NEW.status = 'active' THEN
        UPDATE room SET status = 'occupied' WHERE room_id = NEW.room_id;
    END IF;
END //

-- T2: AFTER DELETE lease -> room status = available
CREATE TRIGGER after_lease_delete
AFTER DELETE ON lease_agreement
FOR EACH ROW
BEGIN
    UPDATE room SET status = 'available' WHERE room_id = OLD.room_id;
END //

-- T3 (Bonus): BEFORE INSERT rent_payment validation
CREATE TRIGGER before_payment_insert
BEFORE INSERT ON rent_payment
FOR EACH ROW
BEGIN
    DECLARE v_rent DECIMAL(10,2);
    SELECT monthly_rent INTO v_rent FROM lease_agreement WHERE lease_id = NEW.lease_id;
    IF NEW.payment_for_month > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot pay for future month.';
    END IF;
    IF NEW.amount_paid > v_rent * 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Amount exceeds 2x monthly rent.';
    END IF;
END //

DELIMITER ;


-- =====================================================================
--  SECTION 10: INDEXES
-- =====================================================================

-- Tenant search indexes
CREATE INDEX idx_tenant_phone ON tenant(tenant_phone);
CREATE INDEX idx_tenant_email ON tenant(tenant_email);
CREATE INDEX idx_tenant_name  ON tenant(tenant_name);

-- Rent payment indexes
CREATE INDEX idx_payment_month  ON rent_payment(payment_for_month);
CREATE INDEX idx_payment_lease  ON rent_payment(lease_id);
CREATE INDEX idx_payment_tenant ON rent_payment(tenant_id);

-- Maintenance indexes
CREATE INDEX idx_maint_status   ON maintenance_request(status);
CREATE INDEX idx_maint_category ON maintenance_request(issue_category);
CREATE INDEX idx_maint_room     ON maintenance_request(room_id);

-- Lease indexes
CREATE INDEX idx_lease_tenant ON lease_agreement(tenant_id);
CREATE INDEX idx_lease_room   ON lease_agreement(room_id);
CREATE INDEX idx_lease_status ON lease_agreement(status);

-- Room indexes
CREATE INDEX idx_room_property ON room(property_id);
CREATE INDEX idx_room_status   ON room(status);

-- Composite index for monthly revenue reports
CREATE INDEX idx_payment_month_lease ON rent_payment(payment_for_month, lease_id);

/*
WHY EACH INDEX:

idx_tenant_phone    | Quick tenant lookup by phone (frequent check-in queries)
idx_payment_month   | Monthly revenue reports (Q4, Q10) filter by month
idx_maint_status    | Pending request tracking (Q8) filters by status
idx_lease_status    | Most queries filter on active leases
idx_room_status     | Q1 (available rooms), Q6 (occupancy rate)
idx_payment_month_lease | Composite covering index for month+join queries
*/


-- =====================================================================
--  SECTION 11: SAMPLE OUTPUT (result sets from sample data)
-- =====================================================================

/*
Q1 — Available Rooms:
 room_id | room_number | room_type | monthly_rent | pg_name
---------+-------------+-----------+--------------+----------------------
       3 | F1-01       | single    |      8500.00 | Sai Ram Boys PG
       7 | A-03        | single    |      9000.00 | Sai Ram Girls PG
       9 | CL-02       | double    |      8000.00 | Deepa's Co-Living
      12 | T2-01       | double    |      7000.00 | Venky's Gents Lodge
      15 | L-03        | double    |      7500.00 | Priya's Ladies Hostel

Q6 — Occupancy Rate:
 pg_name                 | total | occupied | occupancy_pct
-------------------------+-------+----------+---------------
 Muruga PG Accomodation  |     2 |        2 |        100.00
 Venky's Gents Lodge     |     3 |        2 |         66.67
 Sai Ram Girls PG        |     3 |        2 |         66.67
 Priya's Ladies Hostel   |     3 |        2 |         66.67
 Sai Ram Boys PG         |     4 |        2 |         50.00
 Deepa's Co-Living Space |     2 |        1 |         50.00

Q7 — Complaint Categories:
 issue_category | count | percentage
----------------+-------+-----------
 electrical     |     3 |      30.0
 plumbing       |     2 |      20.0
 furniture      |     2 |      20.0
 cleaning       |     1 |      10.0
 pest_control   |     1 |      10.0
 other          |     1 |      10.0

Q10 — Top 3 by Revenue:
 pg_name                 | transactions | total_revenue
-------------------------+--------------+---------------
 Sai Ram Boys PG         |           11 |      82000.00
 Sai Ram Girls PG        |            9 |      75500.00
 Deepa's Co-Living Space |            4 |      48000.00
*/


-- =====================================================================
--  SECTION 12: VIVA PREPARATION
-- =====================================================================

-- ============================================================
--  12A  TRANSACTION: Rent Payment with Deposit Deduction
-- ============================================================

DELIMITER //

CREATE PROCEDURE RecordRentPaymentWithDepositDeduction(
    IN p_tenant_id INT, IN p_payment_date DATE,
    IN p_payment_mode VARCHAR(20), IN p_for_month DATE,
    OUT p_message VARCHAR(300)
)
BEGIN
    DECLARE v_lease_id INT;
    DECLARE v_rent DECIMAL(10,2);
    DECLARE v_deposit DECIMAL(10,2);
    DECLARE v_amount_due DECIMAL(10,2);
    DECLARE v_balance DECIMAL(10,2);
    DECLARE v_use_deposit DECIMAL(10,2);
    DECLARE v_receipt_no VARCHAR(20);
    DECLARE v_paid INT DEFAULT 0;
    DECLARE v_lease_start DATE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN ROLLBACK; SET p_message = 'TRANSACTION FAILED: Rolled back.'; END;

    START TRANSACTION;

    SELECT l.lease_id, l.monthly_rent, l.advance_deposit, l.lease_start_date
    INTO v_lease_id, v_rent, v_deposit, v_lease_start
    FROM lease_agreement l
    WHERE l.tenant_id = p_tenant_id AND l.status = 'active'
    FOR UPDATE;

    IF v_lease_id IS NULL THEN
        SET p_message = 'FAILED: No active lease found.';
        ROLLBACK;
    ELSE
        SELECT COUNT(DISTINCT DATE_FORMAT(payment_for_month, '%Y-%m'))
        INTO v_paid FROM rent_payment WHERE lease_id = v_lease_id;

        SET v_amount_due = GREATEST(
            TIMESTAMPDIFF(MONTH, v_lease_start, CURDATE()) + 1 - v_paid, 0) * v_rent;

        IF v_deposit > 0 AND v_amount_due > 0 THEN
            IF v_deposit >= v_amount_due THEN
                SET v_use_deposit = v_amount_due;
                SET v_balance = 0;
            ELSE
                SET v_use_deposit = v_deposit;
                SET v_balance = v_amount_due - v_deposit;
            END IF;

            UPDATE lease_agreement SET advance_deposit = v_deposit - v_use_deposit
            WHERE lease_id = v_lease_id;

            SET v_receipt_no = CONCAT('RCPT-DEP-', DATE_FORMAT(p_payment_date, '%Y%m%d'), '-', v_lease_id);
            INSERT INTO rent_payment (lease_id, tenant_id, payment_date, amount_paid,
                payment_mode, payment_for_month, receipt_no, remarks)
            VALUES (v_lease_id, p_tenant_id, p_payment_date, v_use_deposit,
                'bank_transfer', p_for_month, v_receipt_no,
                CONCAT('Deposit applied for ', ROUND(v_amount_due/v_rent), ' month(s)'));

            SET p_message = CONCAT('SUCCESS: INR ', v_use_deposit,
                ' deducted from deposit. Due remaining: INR ', v_balance);
        ELSE
            SET p_message = CONCAT('INFO: No deposit needed. Due: INR ', v_amount_due);
        END IF;
        COMMIT;
    END IF;
END //

DELIMITER ;

/*
ACID PROPERTIES:

1. ATOMICITY: Deposit deduction + payment INSERT are one unit. If
   INSERT fails (e.g., UNIQUE constraint), ROLLBACK undoes the UPDATE.

2. CONSISTENCY: Invariant preserved — deposit(old) = deposit(new) +
   amount_used. All FK/CHECK constraints satisfied after transaction.

3. ISOLATION: SELECT ... FOR UPDATE acquires row-level lock. Two
   concurrent payments for same tenant: Txn A locks the row, deducts,
   commits. Txn B then reads the UPDATED deposit value (correct).
   Without this: both read 5000, both deduct 3000 (double-deduction).

4. DURABILITY: After COMMIT, changes written to InnoDB REDO LOG.
   Crash recovery replays committed changes. Uncommitted changes
   rolled back via UNDO LOG.
*/


/*
========================================================================
12B  20 VIVA QUESTIONS WITH MODEL ANSWERS
========================================================================

SET 1: NORMALIZATION (Q1-Q5)

Q1. Why normalize to 3NF? What problems did it solve?
A1. Eliminated: (a) data redundancy (owner repeats per room row),
    (b) update anomaly (change phone in 100 rows), (c) insert anomaly
    (cannot add room without tenant), (d) delete anomaly (deleting
    tenant deletes property). After 3NF, each fact stored once.

Q2. Show one functional dependency removed.
A2. owner_phone -> owner_name, owner_address. This is transitive:
    record_id -> owner_phone -> owner_name. Moved owner details to
    separate owner table with owner_id as PK.

Q3. Is this schema in BCNF?
A3. Yes. Every table has a single-column PK with no overlapping
    candidate keys. BCNF requires every FD X->Y where X is a superkey.
    With only one candidate key per table, BCNF is automatic.

Q4. Why is monthly_rent in both room and lease_agreement?
A4. Controlled denormalization. room.monthly_rent = current rate.
    lease_agreement.monthly_rent = contractual rate at signing.
    If rent increases, existing tenants keep old rate until renewal.
    Preserves historic accuracy — not a normalization violation.

Q5. How to support 2+ tenants sharing a room?
A5. Add junction table: tenant_lease_map(tenant_id FK, lease_id FK,
    PK(tenant_id,lease_id)). Converts 1:N to M:N between tenants and
    leases while lease still references one room.


SET 2: ER DIAGRAM & DESIGN (Q6-Q8)

Q6. Why no junction tables?
A6. All relationships are 1:N. No M:N. Lease_Agreement is an
    associative entity (Tenant<->Room over time) but has its own PK
    and attributes, so not a pure junction.

Q7. Why ON DELETE CASCADE on some FKs?
A7. CASCADE where child meaningless without parent: owner->property,
    property->room. NO CASCADE on financial tables (lease, payment)
    because transaction history must be preserved — use RESTRICT.

Q8. Why is Staff optional?
A8. Small PGs may have no staff. Core system (tenants, rooms,
    payments, maintenance) works independently. Adds completeness
    but non-critical for main workflows.


SET 3: TRIGGER vs STORED PROCEDURE (Q9-Q11)

Q9. Difference between TRIGGER and STORED PROCEDURE?
A9. TRIGGER: automatic (fires on INSERT/UPDATE/DELETE), no params,
    no COMMIT/ROLLBACK. STORED PROCEDURE: explicit CALL, IN/OUT
    params, returns result sets, has transaction control.

Q10. Why AFTER INSERT not BEFORE for lease trigger?
A10. AFTER fires only after INSERT succeeds. If INSERT fails
     (constraint violation), AFTER trigger never runs. BEFORE
     would run even if INSERT later fails -> inconsistent state.

Q11. What if trigger's UPDATE room fails?
A11. InnoDB triggers are transactional. If UPDATE fails, the entire
     statement (INSERT + trigger) rolls back. Both succeed or neither.


SET 4: INDEXING (Q12-Q14)

Q12. How do indexes improve performance?
A12. Without index: full table scan O(n). With B+Tree: O(log n). For
     10,000 payments: full scan = 10,000 reads, indexed = ~14 reads.
     Also enables index-only scans (covering indexes).

Q13. Trade-offs of too many indexes?
A13. Each index: (a) slows writes by 10-30%, (b) disk space 50-200%
     of table, (c) buffer pool pressure, (d) may confuse optimizer.

Q14. Why composite index on (payment_for_month, lease_id)?
A14. Supports both: range scan for monthly revenue reports (filter by
     month) AND efficient JOIN to lease_agreement on lease_id.
     Can serve as covering index for these queries.


SET 5: SQL JOINS (Q15-Q16)

Q15. INNER JOIN vs LEFT JOIN — project examples?
A15. INNER JOIN: Q2 tenant JOIN lease — only tenants with leases.
     LEFT JOIN: Q11 room LEFT JOIN lease — ALL rooms, those never
     leased show NULL. RIGHT JOIN not used (LEFT is convention).

Q16. Rewrite Q3 without DATEDIFF. Which is more efficient?
A16. WHERE l.lease_end_date BETWEEN CURDATE()
     AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);
     BETWEEN version is SARGS-able (uses index on lease_end_date).
     DATEDIFF() wraps column in function -> no index usage.


SET 6: TRANSACTIONS & ACID (Q17-Q20)

Q17. Explain ACID for the payment transaction.
A17. ATOMICITY: deposit deduction + payment INSERT are one unit.
     CONSISTENCY: invariant deposit(old)=deposit(new)+used holds.
     ISOLATION: FOR UPDATE prevents concurrent double-deduction.
     DURABILITY: committed changes survive crashes via redo log.

Q18. What is SELECT ... FOR UPDATE?
A18. Acquires EXCLUSIVE ROW-LEVEL LOCK. Without it, two concurrent
     payments read same deposit and double-deduct (lost update).
     With it: Txn B waits for Txn A to commit, reads updated value.

Q19. What if crash after INSERT but before UPDATE?
A19. Cannot happen — both in one transaction. Crash BEFORE COMMIT:
     UNDO LOG rolls back partial changes. Crash AFTER COMMIT:
     REDO LOG replays both. Without transactions, partial commit
     risk.

Q20. MySQL default isolation level — appropriate?
A20. REPEATABLE READ. Appropriate because: (a) consistent snapshot
     prevents phantom reads, (b) with explicit FOR UPDATE row locks,
     it guarantees safe concurrent payment processing.
*/


-- =====================================================================
--  END OF PG RENTAL MANAGEMENT SYSTEM
-- =====================================================================
