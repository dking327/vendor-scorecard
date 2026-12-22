Vendor Scorecard — Supplier Delivery Performance
Practice project built with synthetic data for a fictional company
(Cascade Industrial Distribution) — not real employer results.

What this is
I work in receiving, where vendor delivery problems land on my dock
first. I built this scorecard to practice measuring supplier delivery
performance the way a buyer or planner would: not "did it eventually
show up," but "did the full quantity arrive by the due date."

The data
360 purchase order lines across 6 suppliers, April–September 2026
455 receipts, with a September 30, 2026 cutoff
A line counts as on time only if the full ordered quantity was
received by the due date
Method
Built in Excel with live formulas (COUNTIFS, SUMIFS, VLOOKUP, MINIFS).
Receipts are matched to PO lines, quantities received by the due date
are totaled per line, and each line is classified on time, completed
late, or incomplete at cutoff. Three duplicate receipts were removed
during cleaning; see the cleaning_log sheet.

I then rebuilt the same analysis in SQL (SQLite) — seven queries
covering sanity counts, lines with no receipts, quantity received by
due date, the on-time flag, the overall scorecard, the scorecard by
supplier, and the status split. The SQL reproduces the Excel numbers
exactly.

Results
150 of 360 lines on time and complete (41.67%)
189 lines completed late, 21 incomplete at cutoff
Lowest performer: S004 Northstar Materials at 28.77% on time
across 73 lines, with a 6-day average delay
Files
vendor-scorecard-official.xlsx — the full workbook. Start with the
START_HERE sheet; findings and the data dictionary explain the rest.
worksheet.sql — the SQL rebuild, seven queries with targets.

## About me

Supply chain and inventory professional in the Seattle area —
receiving, inventory control, and vendor coordination.
LinkedIn: https://www.linkedin.com/in/daniel-king-148ba920a
