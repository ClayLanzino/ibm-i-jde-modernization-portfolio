-- =========================================================================
-- JD Edwards Simulated Tables Setup (IBM i / DB2 for i)
-- Tables: F0010 (Company), F0101 (Address Book), F0401 (Supplier), F0411 (AP)
-- =========================================================================

-- 1. Company Constants (F0010)
CREATE TABLE F0010 (
    COKCOO CHAR(5)  NOT NULL PRIMARY KEY,
    CONAME CHAR(30) NOT NULL
);

INSERT INTO F0010 (COKCOO, CONAME) VALUES
    ('00001', 'Compañía Matriz'),
    ('00002', 'Sucursal Norte');

-- 2. Address Book Master (F0101)
CREATE TABLE F0101 (
    ABAN8  DECIMAL(8, 0) NOT NULL PRIMARY KEY,
    ABALPH CHAR(40)      NOT NULL,
    ABAT1  CHAR(3)       NOT NULL
);

INSERT INTO F0101 (ABAN8, ABALPH, ABAT1) VALUES
    (1001, 'Acme Manufacturing', 'V'),
    (1002, 'Global Foods Inc',   'V');

-- 3. Supplier Master (F0401)
CREATE TABLE F0401 (
    A6AN8 DECIMAL(8, 0) NOT NULL PRIMARY KEY,
    A6APC CHAR(4)       NOT NULL
);

INSERT INTO F0401 (A6AN8, A6APC) VALUES
    (1001, 'AP01'),
    (1002, 'AP02');

-- 4. Accounts Payable Ledger (F0411)
CREATE TABLE F0411 (
    RPDOC   DECIMAL(8, 0)  NOT NULL,
    RPDCT   CHAR(2)        NOT NULL,
    RPKCO   CHAR(5)        NOT NULL,
    RPSFX   CHAR(3)        NOT NULL,
    RPAN8   DECIMAL(8, 0)  NOT NULL,
    RPAAP   DECIMAL(15, 2) NOT NULL,
    RPDIVJ  DECIMAL(6, 0)  NOT NULL,
    RPPST   CHAR(1)        NOT NULL,
    RPDDJ   DECIMAL(6, 0)  NOT NULL,
    PRIMARY KEY (RPDOC, RPDCT, RPKCO, RPSFX)
);

INSERT INTO F0411 (RPDOC, RPDCT, RPKCO, RPSFX, RPAN8, RPAAP, RPDIVJ, RPPST, RPDDJ) VALUES
    (5001, 'PV', '00001', '001', 1001, 1500.00, 126334, 'A', 126364),
    (5002, 'PV', '00001', '001', 1002, 2300.00, 126335, 'A', 126365),
    (5003, 'PV', '00002', '001', 1001,  800.00, 126336, 'A', 127001),
    (5004, 'PD', '00001', '001', 1001, -250.00, 126337, 'H', 127002),
    (5005, 'PV', '00002', '001', 1002,    0.00, 126330, 'P', 126360);
