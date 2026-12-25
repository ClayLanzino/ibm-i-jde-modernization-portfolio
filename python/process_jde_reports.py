#!/usr/bin/env python3
"""
process_jde_reports.py

Reads jde_ap_payload.json and generates:
  1. reporte_ap.html  (web view for quick reading)
  2. reporte_ap.xlsx  (formatted Excel for end users)
Author: Clay Lancini On Dec 14, 2026
Version: 1.0.0
Requires: Python 3.9+ (Tested on Python 3.14)

"""
import json
from pathlib import Path
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

JSON_FILE = Path("jde_ap_payload.json")
HTML_FILE = Path("reporte_ap.html")
EXCEL_FILE = Path("reporte_ap.xlsx")


def generar_html(data: dict) -> None:
    """Generate a clean, readable HTML report with emojis."""
    filas = ""
    for tx in data.get("transactions", []):
        filas += f"""
        <tr>
            <td>🏢 {tx['company_code']}</td>
            <td>{tx['company_name']}</td>
            <td>🆔 {tx['supplier_id']}</td>
            <td>{tx['supplier_name']}</td>
            <td>📄 {tx['document']['type']}</td>
            <td>🔢 {tx['document']['number']}</td>
            <td>📅 {tx['dates']['invoice_date']}</td>
            <td>⏰ {tx['dates']['due_date']}</td>
            <td class="monto">💵 ${tx['open_amount']:,.2f}</td>
        </tr>
        """

    resumen = ""
    for comp, total in data.get("summary_by_company", {}).items():
        resumen += f"<li>🏢 <strong>{comp}:</strong> 💵 ${total:,.2f}</li>"

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>📊 AP Report - JDE</title>
    <style>
        body {{ font-family: Arial, sans-serif; margin: 20px; background: #f4f6f9; }}
        h1 {{ color: #1f4e78; }}
        .resumen {{ background: white; padding: 15px; border-radius: 8px; margin-bottom: 20px; }}
        table {{ width: 100%; border-collapse: collapse; background: white; }}
        th, td {{ border: 1px solid #ddd; padding: 8px; text-align: left; font-size: 13px; }}
        th {{ background: #1f4e78; color: white; }}
        tr:nth-child(even) {{ background: #f9f9f9; }}
        .monto {{ text-align: right; font-weight: bold; }}
    </style>
</head>
<body>
    <h1>📊 Accounts Payable Report (Open AP)</h1>
    <div class="resumen">
        <p>🖥️ <strong>Source System:</strong> {data.get('source_system')}</p>
        <p>📦 <strong>Total Documents:</strong> {data.get('record_count')}</p>
        <p>💰 <strong>Grand Total Open Balance:</strong>
           <span style="color:#c00000;font-size:18px;">${data.get('grand_total_open_balance'):,.2f}</span></p>
        <h3>🏢 Summary by Company:</h3>
        <ul>{resumen}</ul>
    </div>
    <table>
        <thead>
            <tr>
                <th>🏢 Company</th><th>Company Name</th><th>🆔 Supplier ID</th><th>Supplier</th>
                <th>📄 Doc Type</th><th>🔢 Document</th><th>📅 Invoice Date</th>
                <th>⏰ Due Date</th><th>💵 Open Amount</th>
            </tr>
        </thead>
        <tbody>
            {filas}
        </tbody>
    </table>
</body>
</html>
"""
    HTML_FILE.write_text(html, encoding="utf-8")
    print(f"✅ HTML report generated: {HTML_FILE.resolve()}")


def generar_excel(data: dict) -> None:
    """Generate a professionally formatted Excel workbook with 2 sheets."""
    wb = Workbook()

    # Reusable styles
    header_font = Font(name="Calibri", size=11, bold=True, color="FFFFFF")
    header_fill = PatternFill(start_color="1F4E78", end_color="1F4E78", fill_type="solid")
    total_font = Font(name="Calibri", size=11, bold=True)
    total_fill = PatternFill(start_color="D9E1F2", end_color="D9E1F2", fill_type="solid")
    money_format = '"$"#,##0.00'
    thin = Side(style="thin", color="BFBFBF")
    border = Border(left=thin, right=thin, top=thin, bottom=thin)
    center = Alignment(horizontal="center", vertical="center")
    right = Alignment(horizontal="right", vertical="center")

    # ==========================================================
    # SHEET 1: AP DETAIL
    # ==========================================================
    ws = wb.active
    ws.title = "📋 AP Detail"

    headers = [
        "🏢 Company", "Company Name", "🆔 Supplier ID", "Supplier",
        "📄 Doc Type", "🔢 Doc Number", "✅ Pay Status", "📅 Invoice Date",
        "⏰ Due Date", "💵 Open Amount"
    ]

    for col_num, header in enumerate(headers, 1):
        cell = ws.cell(row=1, column=col_num, value=header)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = center
        cell.border = border

    row_num = 2
    for tx in data.get("transactions", []):
        ws.cell(row=row_num, column=1, value=f"🏢 {tx['company_code']}").border = border
        ws.cell(row=row_num, column=2, value=tx["company_name"]).border = border
        ws.cell(row=row_num, column=3, value=f"🆔 {tx['supplier_id']}").border = border
        ws.cell(row=row_num, column=4, value=tx["supplier_name"]).border = border
        c5 = ws.cell(row=row_num, column=5, value=f"📄 {tx['document']['type']}")
        c5.alignment = center
        c5.border = border
        ws.cell(row=row_num, column=6, value=f"🔢 {tx['document']['number']}").border = border
        c7 = ws.cell(row=row_num, column=7, value=f"✅ {tx['document']['pay_status']}")
        c7.alignment = center
        c7.border = border
        c8 = ws.cell(row=row_num, column=8, value=f"📅 {tx['dates']['invoice_date']}")
        c8.alignment = center
        c8.border = border
        c9 = ws.cell(row=row_num, column=9, value=f"⏰ {tx['dates']['due_date']}")
        c9.alignment = center
        c9.border = border

        monto_cell = ws.cell(row=row_num, column=10, value=tx["open_amount"])
        monto_cell.number_format = money_format
        monto_cell.alignment = right
        monto_cell.border = border
        row_num += 1

    # Grand total row
    total_row = row_num
    ws.cell(row=total_row, column=9, value="💰 GRAND TOTAL:").font = total_font
    ws.cell(row=total_row, column=9).alignment = right
    ws.cell(row=total_row, column=9).fill = total_fill

    total_cell = ws.cell(row=total_row, column=10, value=data.get("grand_total_open_balance", 0))
    total_cell.font = total_font
    total_cell.fill = total_fill
    total_cell.number_format = money_format
    total_cell.alignment = right

    # Auto column widths
    for col_num in range(1, len(headers) + 1):
        col_letter = get_column_letter(col_num)
        max_len = max(
            (len(str(ws.cell(row=r, column=col_num).value or "")) for r in range(1, total_row + 1)),
            default=10
        )
        ws.column_dimensions[col_letter].width = min(max_len + 3, 35)

    ws.freeze_panes = "A2"
    ws.auto_filter.ref = f"A1:J{total_row - 1}"

    # ==========================================================
    # SHEET 2: COMPANY SUMMARY
    # ==========================================================
    ws2 = wb.create_sheet(title="🏢 Company Summary")
    ws2["A1"] = "🏢 Summary by Company"
    ws2["A1"].font = Font(size=14, bold=True, color="1F4E78")

    ws2["A3"] = "🏢 Company"
    ws2["B3"] = "💵 Total Open Balance"
    for cell in (ws2["A3"], ws2["B3"]):
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = center
        cell.border = border

    r = 4
    for comp, total in data.get("summary_by_company", {}).items():
        ws2.cell(row=r, column=1, value=f"🏢 {comp}").border = border
        c = ws2.cell(row=r, column=2, value=total)
        c.number_format = money_format
        c.alignment = right
        c.border = border
        r += 1

    ws2.cell(row=r, column=1, value="💰 GRAND TOTAL").font = total_font
    ws2.cell(row=r, column=1).fill = total_fill
    gt = ws2.cell(row=r, column=2, value=data.get("grand_total_open_balance", 0))
    gt.font = total_font
    gt.fill = total_fill
    gt.number_format = money_format
    gt.alignment = right

    ws2.column_dimensions["A"].width = 45
    ws2.column_dimensions["B"].width = 22

    wb.save(EXCEL_FILE)
    print(f"✅ Excel report generated: {EXCEL_FILE.resolve()}")


def main():
    print("🚀 Starting report generation...\n")

    if not JSON_FILE.exists():
        print(f"❌ ERROR: JSON file not found: {JSON_FILE.resolve()}")
        print("👉 Please run process_jde_ap.py first to generate the JSON.")
        return

    with JSON_FILE.open(mode="r", encoding="utf-8") as f:
        data = json.load(f)

    print(f"📂 Loaded JSON: {JSON_FILE.resolve()}")
    print(f"📦 Records: {data.get('record_count')}")
    print(f"💰 Grand Total: ${data.get('grand_total_open_balance'):,.2f}\n")

    generar_html(data)
    generar_excel(data)

    print("\n🎉 All done! Reports are ready for the end user.")
    print("   📄 Open reporte_ap.html in any browser")
    print("   📊 Open reporte_ap.xlsx in Excel")


if __name__ == "__main__":
    main()
