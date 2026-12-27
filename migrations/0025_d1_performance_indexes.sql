-- D1 rows-read fix (2026-12-27)
-- Problem: sales-leads OR JOIN scanned the leads table for every sale because
-- leads.alternate_mobile had no index; several list/report queries also
-- full-scanned. These indexes let SQLite use index lookups on both sides
-- of the OR JOIN and on date-range filters.
-- Safe to run multiple times (IF NOT EXISTS). No data is changed.

-- OR JOIN: s.customer_contact = l.mobile_number OR s.customer_contact = l.alternate_mobile
-- (idx_leads_mobile on mobile_number already exists)
CREATE INDEX IF NOT EXISTS idx_leads_alternate_mobile ON leads(alternate_mobile);
CREATE INDEX IF NOT EXISTS idx_sales_customer_contact ON sales(customer_contact);

-- Balance-payment history filters/orders by payment_date
CREATE INDEX IF NOT EXISTS idx_payment_history_payment_date ON payment_history(payment_date);

-- Inventory list: latest QC row per device
-- (SELECT MAX(id) FROM quality_check GROUP BY device_serial_no)
CREATE INDEX IF NOT EXISTS idx_quality_check_serial_id ON quality_check(device_serial_no, id);

-- Orders/dispatch joins by order_id (sale_items/dispatch indexes already exist,
-- these are no-ops if present under the same name)
CREATE INDEX IF NOT EXISTS idx_sale_items_order_id ON sale_items(order_id);
CREATE INDEX IF NOT EXISTS idx_dispatch_records_order_id ON dispatch_records(order_id);
