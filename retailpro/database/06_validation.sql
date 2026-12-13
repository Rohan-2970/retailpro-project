USE retailpro;
-- Run after seeding to validate referential and business-data consistency.

-- Inventory rows must not be negative.
SELECT COUNT(*) AS negative_inventory_rows FROM inventory WHERE quantity_on_hand < 0;

-- Completed order totals should reconcile with successful payment totals.
SELECT o.order_number,o.total_amount,COALESCE(SUM(CASE WHEN p.payment_status='successful' THEN p.amount ELSE 0 END),0) AS successful_payments
FROM orders o LEFT JOIN payments p ON p.order_id=o.order_id
WHERE o.order_status='completed'
GROUP BY o.order_id,o.order_number,o.total_amount
HAVING ABS(o.total_amount-successful_payments)>0.01;

-- Order item net values compared with order subtotal less order-level discount.
SELECT o.order_number,o.subtotal,o.discount_amount,COALESCE(SUM(oi.line_total),0) AS item_net
FROM orders o LEFT JOIN order_items oi ON oi.order_id=o.order_id
GROUP BY o.order_id,o.order_number,o.subtotal,o.discount_amount
HAVING ABS((o.subtotal-o.discount_amount)-COALESCE(SUM(oi.line_total),0))>0.01;

-- Check duplicate customer emails (should return no rows because email is unique).
SELECT email,COUNT(*) AS occurrences FROM customers WHERE email IS NOT NULL GROUP BY email HAVING COUNT(*)>1;
