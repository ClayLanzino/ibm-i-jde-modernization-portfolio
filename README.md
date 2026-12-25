# IBM i (AS/400) JD Edwards AP Extraction & Python Integration
![Repo Views](https://komarev.com/ghpvc/?username=ClayLanzino-jde-modern&color=052FAD&style=for-the-badge&label=REPO+VIEWS)


A modern **IBM i (DB2/400)** integration pipeline built with **Free-Format RPGLE**, **Embedded SQL**, and **Python**. This project extracts open Accounts Payable (A/P) transactions from a simulated **JD Edwards (JDE)** ERP database, converts legacy Julian dates ('CYYDDD') to ISO format, exports a UTF-8 CSV directly to the **Integrated File System (IFS)**, and transforms the dataset into a REST-ready JSON payload via Python.

---

## Architecture & Data Flow

```text
+---------------------------------------+

|       IBM i / DB2 for i (PUB400)      |
|  JD Edwards Simulated Tables:         |
|  F0411 (AP) + F0010 + F0401 + F0101   |
+-------------------+-------------------+
                    |
                    v  Embedded SQL (JOIN, CASE, Julian -> ISO)
+-------------------+-------------------+

|      Free-Format RPGLE Program        |
|  - Business filters (RPPST, RPDCT)    |
|  - QSYS2.IFS_WRITE_UTF8               |
+-------------------+-------------------+
                    |
                    v  UTF-8 CSV Output (/home/USER/jde_ap_open_invoices.csv)
+-------------------+-------------------+

|       Python Integration Script       |
|  - Parses CSV & aggregates balances   |
|  - Generates REST API JSON payload    |
+---------------------------------------+
```

---

## Key Technical Features

* **100% Free-Format RPGLE ('**Free'):** Uses qualified data structures ('Dcl-DS'), 'SQLSTATE' error handling, and '*SYS' naming conventions for environment portability ('*LIBL').
* **JD Edwards Relational Model:** Joins core ERP tables ('F0411' AP Ledger, 'F0010' Company Master, 'F0401' Supplier Master, and 'F0101' Address Book).
* **Legacy Julian Date Conversion:** Converts JDE 'CYYDDD' numeric dates ('RPDIVJ', 'RPDDJ') into standard 'YYYY-MM-DD' ISO dates directly within the SQL cursor.
* **Native IFS UTF-8 Export:** Uses 'QSYS2.IFS_WRITE_UTF8' to generate clean CSV files without external 'CPYTOIMPF' CL wrappers, preserving special characters (e.g., 'ñ', accents).
* **Python Downstream Bridge:** Includes a zero-dependency Python 3 script ('process_jde_ap.py') ready to run inside **IBM i PASE** or external servers to convert the CSV into a structured JSON payload.

---

## Repository Structure

```text
├── sql/
│   └── jde_ap_setup.sql          # DDL & DML scripts to create and populate F0010, F0101, F0401, F0411
├── rpgle/
│   └── JDEESC11.sqlrpgle        # Main Free-Format RPGLE + Embedded SQL extraction program
├── python/
│   └── process_jde_ap.py         # Python script to parse IFS CSV and generate JSON summary 
|   └── process_jde_reports.py    # Reads jde_ap_payload.json and generates: 
|                                 # 1. reporte_ap.html  (web view for quick reading) 2. reporte_ap.xlsx  (formatted Excel for end users)
└── README.md
```

---

## How to Run (IBM i / PUB400)

1. **Database Setup:** Execute 'sql/jde_ap_setup.sql' via IBM i Access Client Solutions (ACS) *Run SQL Scripts* to create the JDE tables and sample records.
2. **Compile the RPGLE Program:**
   ```cl
   CRTSQLRPGI OBJ(YOURLIB/JDEESC11) SRCFILE(YOURLIB/QRPGLESRC) SRCMBR(JDEESC11) COMMIT(*NONE) DBGVIEW(*SOURCE)
   ```
3. **Execute Program:**
   ```cl
   CALL PGM(YOURLIB/JDEESC11)
   ```
   Verify the generated file in the IFS: '/home/YOURUSER/jde_ap_open_invoices.csv'.
4. **Run Python Transformation (Optional - via PASE 'QP2TERM' or local):**
   ```bash
   python3 process_jde_ap.py
   python3 process_jde_reports.py
   ```

---

## Author
**Clay Lancini** — Senior IBM i (AS/400) Developer & Integration Consultant  
*Specializing in RPGLE Free Format, DB2/400, JD Edwards ERP, and Python/API Modernization.*
