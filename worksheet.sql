-- Vendor Scorecard — SQL rebuild
-- Practice project, synthetic data, fictional suppliers. Not real employer results.
-- Rule: a PO line is on time only if cumulative received qty on/before due_date >= ordered_qty.
-- Cutoff: 2026-09-30.

-- Q1. Sanity counts. Target: po_lines 360, receipts 455, suppliers 6.
SELECT
    (SELECT COUNT(*) FROM po_lines) AS po_lines_count,
    (SELECT COUNT(DISTINCT supplier_id) FROM po_lines) AS supplier_count,
    (SELECT COUNT(*) FROM receipts) AS receipt_count;

-- Q2. How many PO lines have NO receipts at all? Target: 11.
SELECT
count(*) AS po_line_count
FROM po_lines
LEFT JOIN receipts
ON po_lines.po_line_id = receipts.po_line_id
WHERE receipts.po_line_id is NULL;

-- Q3. Per PO line: qty received on/before due_date.
SELECT
    po_lines.po_line_id,
    po_lines.supplier_id,
    po_lines.due_date,
    po_lines.ordered_qty,
    CASE
        WHEN COALESCE(SUM(receipts.received_qty), 0) >= po_lines.ordered_qty THEN 1
        ELSE 0
    END AS on_time_flag
FROM po_lines
LEFT JOIN receipts
    ON po_lines.po_line_id = receipts.po_line_id
    AND receipts.received_date <= po_lines.due_date
GROUP BY po_lines.po_line_id;

-- Q4. Add the on-time flag
SELECT
    po_lines.po_line_id,
    po_lines.supplier_id,
    po_lines.due_date,
    po_lines.ordered_qty,
    COALESCE(SUM(receipts.received_qty), 0) AS received_by_due,
    CASE
        WHEN COALESCE(SUM(receipts.received_qty), 0) >= po_lines.ordered_qty THEN 1
        ELSE 0
    END AS on_time_flag
FROM po_lines
LEFT JOIN receipts
    ON po_lines.po_line_id = receipts.po_line_id
    AND receipts.received_date <= po_lines.due_date
GROUP BY po_lines.po_line_id;

-- Q5. Overall scorecard: total lines, on-time lines, on-time %.
SELECT
	COUNT(*) AS total_lines,
	SUM(on_time_flag) AS on_time_lines,
	ROUND(100.0 * SUM(on_time_flag) / COUNT(*), 2) AS on_time_pct
FROM (
SELECT
    po_lines.po_line_id,
    po_lines.supplier_id,
    po_lines.due_date,
    po_lines.ordered_qty,
    COALESCE(SUM(receipts.received_qty), 0) AS received_by_due,
    CASE
        WHEN COALESCE(SUM(receipts.received_qty), 0) >= po_lines.ordered_qty THEN 1
        ELSE 0
    END AS on_time_flag
FROM po_lines
LEFT JOIN receipts
    ON po_lines.po_line_id = receipts.po_line_id
    AND receipts.received_date <= po_lines.due_date
GROUP BY po_lines.po_line_id
);

-- Q6. Scorecard by supplier: lines, on-time lines, on-time %, supplier name.
SELECT
    lines.supplier_id,
    suppliers.supplier_name,
    COUNT(*) AS total_lines,
    SUM(lines.on_time_flag) AS on_time_lines,
    ROUND(100.0 * SUM(lines.on_time_flag) / COUNT(), 2) AS on_time_pct
FROM (
SELECT
    po_lines.po_line_id,
    po_lines.supplier_id,
    po_lines.due_date,
    po_lines.ordered_qty,
    COALESCE(SUM(receipts.received_qty), 0) AS received_by_due,
    CASE
        WHEN COALESCE(SUM(receipts.received_qty), 0) >= po_lines.ordered_qty THEN 1
    ELSE 0
END AS on_time_flag
FROM po_lines
    LEFT JOIN receipts
    ON po_lines.po_line_id = receipts.po_line_id
    AND receipts.received_date <= po_lines.due_date
GROUP BY po_lines.po_line_id
) AS lines
JOIN suppliers
    ON suppliers.supplier_id = lines.supplier_id
GROUP BY lines.supplier_id, suppliers.supplier_name
ORDER BY on_time_pct;

-- Q7. Status split per line: 'On time and complete' / 'Completed late' / 'Incomplete at cutoff'.
SELECT
	status,
	COUNT(*) AS lines
FROM (
	SELECT
		po_lines.po_line_id,
	CASE
		WHEN COALESCE(SUM(CASE
			WHEN receipts.received_date <= po_lines.due_date
			THEN receipts.received_qty 
				ELSE 0 END), 0)
				>= po_lines.ordered_qty THEN 'on_time'
		WHEN coalesce(sum(receipts.received_qty),0)
		>= po_lines.ordered_qty THEN 'late'
		ELSE 'incomplete'
		END AS status
	FROM po_lines
		LEFT JOIN receipts
		ON po_lines.po_line_id = receipts.po_line_id
	GROUP BY po_lines.po_line_id
)
GROUP BY status;
