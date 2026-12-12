IBM i (AS/400) Native REST API Consumption (RPGLE & DB2 SQL)

A modern IBM i (DB2 for i) integration example demonstrating how to consume external RESTful APIs (GET and POST) directly from Free-Format RPGLE using native QSYS2 HTTP functions and JSON_TABLE—eliminating the need for external middleware or complex socket wrappers.

Architecture & Flow

Mostrar código
Descargar SVG del diagrama

Key Technical Features

• Zero-Middleware REST Integration: Leverages IBM's native QSYS2.HTTP_GET and QSYS2.HTTP_POST_VERBOSE SQL table functions over HTTPS.
• Relational JSON Parsing (JSON_TABLE): Maps nested JSON objects (address.city, company.name) directly into RPGLE qualified data structures (Dcl-DS).
• Native JSON Construction (JSON_OBJECT): Safely serializes RPG variables into valid UTF-8 JSON payloads without manual string concatenation.
• HTTP Status & Error Verification: Uses HTTP_POST_VERBOSE, JSON_VALUE, and SQLSTATE checks (38501 network/firewall handling) to inspect exact HTTP response codes (201 Created).

Environment Note (PUB400 vs. Enterprise IBM i)

• This code compiles cleanly on IBM i 7.4 / 7.5 (verified on PUB400).
• Note that public sandbox servers like PUB400 enforce outbound firewall restrictions on QSYS2.HTTP_* functions (SQLSTATE 38501), whereas enterprise IBM i partitions with outbound HTTPS access or internal API endpoints will return standard HTTP 200 OK / 201 Created responses.

How to Compile & Run

1. Compile the SQLRPGLE Program:cl
CRTSQLRPGI OBJ(YOURLIB/RESTAPI01) SRCFILE(YOURLIB/QRPGLESRC) SRCMBR(RESTAPI01) COMMIT(*NONE) DBGVIEW(*SOURCE)
Usa el código con precaución.
2. Execute & Inspect Job Log:cl
CALL PGM(YOURLIB/RESTAPI01)
DSPJOBLOG
Usa el código con precaución.

Author

Clay Lancini — Senior IBM i (AS/400) Developer & Integration Consultant
Specializing in RPGLE Free Format, DB2/400, JD Edwards ERP, and Modern API/Python Integrations.
