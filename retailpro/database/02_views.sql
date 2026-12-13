USE retailpro;
CREATE OR REPLACE VIEW v_product_inventory AS
SELECT p.product_id, p.sku, p.product_name, c.category_name, s.store_id, s.store_name,
       COALESCE(i.quantity_on_hand,0) AS quantity_on_hand, p.reorder_level,
       CASE WHEN COALESCE(i.quantity_on_hand,0) <= p.reorder_level THEN 'LOW STOCK' ELSE 'IN STOCK' END AS stock_status,
       p.unit_cost, p.unit_price
FROM products p JOIN categories c ON c.category_id=p.category_id
CROSS JOIN stores s LEFT JOIN inventory i ON i.product_id=p.product_id AND i.store_id=s.store_id;

CREATE OR REPLACE VIEW v_completed_sales AS
SELECT o.order_id, o.order_number, o.ordered_at, o.store_id,
       CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       o.subtotal, o.discount_amount, o.tax_amount, o.total_amount
FROM orders o JOIN customers c ON c.customer_id=o.customer_id
WHERE o.order_status='completed';

CREATE OR REPLACE VIEW v_product_profitability AS
SELECT p.product_id, p.sku, p.product_name,
       COALESCE(SUM(oi.quantity),0) AS units_sold,
       COALESCE(SUM(oi.line_total),0) AS net_sales,
       COALESCE(SUM(oi.quantity*oi.unit_cost),0) AS cost_of_goods,
       COALESCE(SUM(oi.line_total - oi.quantity*oi.unit_cost),0) AS gross_profit
FROM products p LEFT JOIN order_items oi ON oi.product_id=p.product_id
LEFT JOIN orders o ON o.order_id=oi.order_id AND o.order_status='completed'
GROUP BY p.product_id,p.sku,p.product_name;
