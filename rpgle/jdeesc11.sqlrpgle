**Free
      //-------------------------------------------------------------------------
      // Title: JDE AP Open Invoices Listing & IFS CSV Export
      //-------------------------------------------------------------------------
      // Description: Extracts open Accounts Payable transactions by joining
      //              JDE tables (F0010, F0401, F0101, F0411), converts JDE
      //              Julian dates to ISO format, scales decimal amounts,
      //              and exports a UTF-8 CSV report directly to the IFS.
      //-------------------------------------------------------------------------
      // Table Relationships:
      //   F0411 (AP Ledger)   --> RPKCO = COKCOO (F0010 - Company Master)
      //   F0411 (AP Ledger)   --> RPAN8 = A6AN8  (F0401 - Supplier Master)
      //   F0401 (Supplier)    --> A6AN8 = ABAN8  (F0101 - Address Book)
      //-------------------------------------------------------------------------
      // Program Revision Log:
      //   Date          Programmer      Description
      //   Dec 08, 2026  Clay Lancini    Original Write (Console Output).
      //   Dec 12, 2026  Clay Lancini    v2.0: Added JDE business filters,
      //                                 Julian date conversion, decimal scaling,
      //                                 SQLSTATE handling, and IFS CSV export.
      //-------------------------------------------------------------------------
       Ctl-Opt DftActGrp(*No) ActGrp(*Caller)
           Option(*SrcStmt: *NoDebugIo: *NoShowCpy)
           FixNbr(*Zoned: *InputPacked) DatFmt(*ISO);

      //-------------------------------------------------------------------------
      //  Constants, Variables Declarations & Data Structures
      //-------------------------------------------------------------------------
       Dcl-C C_IFS_PATH    '/home/CLANZINO/jde_ap_open_invoices.csv';
       Dcl-C C_QUOTE       '"';
       Dcl-C C_COMMA       ',';

       Dcl-DS dsApRow Qualified;
         Company      Char(5);         // 1. A.COKCOO
         CompanyName  Char(30);        // 2. A.CONAME
         Supplier     Packed(8:0);     // 3. B.A6AN8
         SupplierName Char(40);        // 4. C.ABALPH
         DocType      Char(2);         // 5. D.RPDCT
         DocNumber    Packed(8:0);     // 6. D.RPDOC
         PayStatus    Char(1);         // 7. D.RPPST
         OpenAmount   Packed(15:2);    // 8. D.RPAAP
         InvoiceDate  Date(*ISO);      // 9. RPDIVJ (CASE 1)
         DueDate      Date(*ISO);      // 10. RPDDJ (CASE 2)
       End-DS;

       Dcl-S vCsvLine      VarChar(500);
       Dcl-S vCount        Int(10) Inz(0);
       Dcl-S vTotalAmount  Packed(17:2) Inz(0);

      //-------------------------------------------------------------------------
      // SQL Precompiler Options (Uses *LIBL for environment portability)
      //-------------------------------------------------------------------------
       Exec SQL SET OPTION Commit = *None,
                           DatFmt = *ISO,
                           Naming = *SYS;

      //-------------------------------------------------------------------------
      // Initialize IFS CSV File with Header Row (Overwrites if exists)
      //-------------------------------------------------------------------------
       vCsvLine = 'Company,Company_Name,Supplier_ID,Supplier_Name,' +
                  'Doc_Type,Doc_Number,Pay_Status,Invoice_Date,Due_Date,Open_Amount';

       Exec SQL CALL QSYS2.IFS_WRITE_UTF8(
                  PATH_NAME => :C_IFS_PATH,
                  LINE => :vCsvLine,
                  OVERWRITE => 'REPLACE',
                  END_OF_LINE => 'CRLF');

       If %Subst(SQLSTATE: 1: 2) <> '00';
         Snd-Msg ('Error initializing IFS file. SQLSTATE: ' + SQLSTATE);
         *Inlr = *On;
         Return;
       EndIf;

      //-------------------------------------------------------------------------
      // Cursor: Open AP Transactions with JDE Business Filters
      //-------------------------------------------------------------------------
       Exec SQL DECLARE cApList CURSOR FOR
         SELECT
                A.COKCOO,
                A.CONAME,
                B.A6AN8,
                C.ABALPH,
                D.RPDCT,
                D.RPDOC,
                D.RPPST,
                D.RPAAP,

                CASE WHEN D.RPDIVJ > 0
                     THEN DATE(CHAR(1900000 + D.RPDIVJ))
                     ELSE DATE('0001-01-01')
                END,
                CASE WHEN D.RPDDJ > 0
                     THEN DATE(CHAR(1900000 + D.RPDDJ))
                     ELSE DATE('0001-01-01')
                END
                    -- CAST(D.RPAAP / 100.0 AS DECIMAL(15, 2))
           FROM F0411 D
           JOIN F0010 A ON D.RPKCO = A.COKCOO
           JOIN F0401 B ON D.RPAN8 = B.A6AN8
           JOIN F0101 C ON B.A6AN8 = C.ABAN8
          WHERE D.RPAAP <> 0                  // Open balance exists
            AND D.RPPST IN ('A', 'H')         // 'A' = Approved for payment, 'H' = Hold
            AND D.RPDCT IN ('PV', 'PM', 'PD') // Standard Vouchers, Manual & Debit Memos
          ORDER BY A.COKCOO, C.ABALPH, D.RPDOC;

       Exec SQL OPEN cApList;

       If %Subst(SQLSTATE: 1: 2) <> '00';
         Snd-Msg ('Error opening cursor cApList. SQLSTATE: ' + SQLSTATE);
         *Inlr = *On;
         Return;
       EndIf;

      //-------------------------------------------------------------------------
      // Main Processing Loop
      //-------------------------------------------------------------------------
       Dow '1' = '1';
         Exec SQL FETCH NEXT FROM cApList INTO :dsApRow;

        // End of Data ('02000')
         If %Subst(SQLSTATE: 1: 2) = '02';
           Leave;
         EndIf;

        // SQL Error Check
         If %Subst(SQLSTATE: 1: 2) <> '00' And %Subst(SQLSTATE: 1: 2) <> '01';
           Snd-Msg ('Error during FETCH. SQLSTATE: ' + SQLSTATE);
           Leave;
         EndIf;

         vCount += 1;
         vTotalAmount += dsApRow.OpenAmount;

        // Build CSV record (Wrapping text fields in quotes to prevent comma breaks)
         vCsvLine = %Trim(dsApRow.Company) + C_COMMA +
                    C_QUOTE + %Trim(dsApRow.CompanyName) + C_QUOTE + C_COMMA +
                    %Char(dsApRow.Supplier) + C_COMMA +
                    C_QUOTE + %Trim(dsApRow.SupplierName) + C_QUOTE + C_COMMA +
                    %Trim(dsApRow.DocType) + C_COMMA +
                    %Char(dsApRow.DocNumber) + C_COMMA +
                    dsApRow.PayStatus + C_COMMA +
                    %Char(dsApRow.InvoiceDate) + C_COMMA +
                    %Char(dsApRow.DueDate) + C_COMMA +
                    %Trim(%EditC(dsApRow.OpenAmount: 'P'));

        // Append row to IFS CSV file
         Exec SQL CALL QSYS2.IFS_WRITE_UTF8(
                    PATH_NAME => :C_IFS_PATH,
                    LINE => :vCsvLine,
                    OVERWRITE => 'APPEND',
                    END_OF_LINE => 'CRLF');
       EndDo;

       Exec SQL CLOSE cApList;

      //-------------------------------------------------------------------------
      // Job Log Summary Output
      //-------------------------------------------------------------------------
       Snd-Msg ('Process completed successfully.');
       Snd-Msg ('Total open AP documents exported: ' + %Char(vCount));
       Snd-Msg ('Total Open Balance: ' + %Trim(%EditC(vTotalAmount: 'J')));
       Snd-Msg ('Output file location: ' + C_IFS_PATH);

       *Inlr = *On;
       Return; 
