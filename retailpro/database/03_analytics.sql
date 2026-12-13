USE retailpro;
-- 1. Monthly revenue and order volume
SELECT DATE_FORMAT(ordered_at,'%Y-%m') AS sales_month, COUNT(*) AS orders,
       ROUND(SUM(total_amount),2) AS revenue
FROM orders WHERE order_status='completed'
GROUP BY DATE_FORMAT(ordered_at,'%Y-%m') ORDER BY sales_month;

-- 2. Month-over-month revenue growth (window function)
WITH monthly AS (
 SELECT DATE_FORMAT(ordered_at,'%Y-%m') AS sales_month, SUM(total_amount) revenue
 FROM orders WHERE order_status='completed'
 GROUP BY DATE_FORMAT(ordered_at,'%Y-%m')
), trend AS (
 SELECT sales_month,revenue,LAG(revenue) OVER(ORDER BY sales_month) previous_revenue FROM monthly
)
SELECT sales_month, revenue, previous_revenue,
 ROUND(100*(revenue-previous_revenue)/NULLIF(previous_revenue,0),2) AS mom_growth_pct
FROM trend ORDER BY sales_month;

-- 3. Top 10 products by units sold
SELECT p.sku,p.product_name,SUM(oi.quantity) units_sold,SUM(oi.line_total) net_sales
FROM order_items oi JOIN products p ON p.product_id=oi.product_id
JOIN orders o ON o.order_id=oi.order_id WHERE o.order_status='completed'
GROUP BY p.product_id,p.sku,p.product_name ORDER BY units_sold DESC LIMIT 10;

-- 4. Top customers by lifetime value
SELECT c.customer_id,CONCAT(c.first_name,' ',c.last_name) customer_name,
 COUNT(o.order_id) completed_orders,SUM(o.total_amount) lifetime_value
FROM customers c JOIN orders o ON o.customer_id=c.customer_id AND o.order_status='completed'
GROUP BY c.customer_id,customer_name ORDER BY lifetime_value DESC LIMIT 10;

-- 5. Customers who have never ordered
SELECT c.customer_id,c.first_name,c.last_name,c.email
FROM customers c LEFT JOIN orders o ON o.customer_id=c.customer_id
WHERE o.order_id IS NULL;

-- 6. Products below reorder level
SELECT * FROM v_product_inventory WHERE stock_status='LOW STOCK';

-- 7. Category revenue contribution
SELECT c.category_name, SUM(oi.line_total) revenue,
 ROUND(100*SUM(oi.line_total)/(SELECT SUM(oi2.line_total) FROM order_items oi2 JOIN orders o2 ON o2.order_id=oi2.order_id WHERE o2.order_status='completed'),2) revenue_share_pct
FROM categories c JOIN products p ON p.category_id=c.category_id
JOIN order_items oi ON oi.product_id=p.product_id JOIN orders o ON o.order_id=oi.order_id
WHERE o.order_status='completed' GROUP BY c.category_id,c.category_name ORDER BY revenue DESC;

-- 8. Average order value by store
SELECT s.store_name,COUNT(o.order_id) orders_count,ROUND(AVG(o.total_amount),2) average_order_value
FROM stores s JOIN orders o ON o.store_id=s.store_id
WHERE o.order_status='completed' GROUP BY s.store_id,s.store_name;

-- 9. Rank products within each category
WITH product_sales AS (
 SELECT c.category_name,p.product_name,SUM(oi.line_total) revenue
 FROM categories c JOIN products p ON p.category_id=c.category_id
 JOIN order_items oi ON oi.product_id=p.product_id JOIN orders o ON o.order_id=oi.order_id
 WHERE o.order_status='completed' GROUP BY c.category_name,p.product_id,p.product_name
)
SELECT *,DENSE_RANK() OVER(PARTITION BY category_name ORDER BY revenue DESC) category_rank
FROM product_sales;

-- 10. Employee sales leaderboard
SELECT e.employee_id,e.full_name,COUNT(o.order_id) orders_handled,SUM(o.total_amount) sales_value
FROM employees e JOIN orders o ON o.employee_id=e.employee_id
WHERE o.order_status='completed' GROUP BY e.employee_id,e.full_name ORDER BY sales_value DESC;

-- 11. Payment success rate
SELECT payment_method,COUNT(*) attempts,
 SUM(payment_status='successful') successful,
 ROUND(100*AVG(payment_status='successful'),2) success_rate_pct
FROM payments GROUP BY payment_method;

-- 12. Running revenue total by day
WITH daily AS (
 SELECT DATE(ordered_at) sales_date,SUM(total_amount) revenue FROM orders
 WHERE order_status='completed' GROUP BY DATE(ordered_at)
)
SELECT sales_date,revenue,SUM(revenue) OVER(ORDER BY sales_date) running_revenue FROM daily;

-- 13. Repeat customers (more than one completed order)
SELECT c.customer_id,CONCAT(c.first_name,' ',c.last_name) customer_name,COUNT(*) order_count
FROM customers c JOIN orders o ON o.customer_id=c.customer_id
WHERE o.order_status='completed' GROUP BY c.customer_id,customer_name HAVING COUNT(*)>1;

-- 14. Gross profit by product
SELECT * FROM v_product_profitability ORDER BY gross_profit DESC;

-- 15. Orders with payment mismatch
SELECT o.order_number,o.total_amount,COALESCE(SUM(CASE WHEN p.payment_status='successful' THEN p.amount ELSE 0 END),0) paid_amount
FROM orders o LEFT JOIN payments p ON p.order_id=o.order_id
GROUP BY o.order_id,o.order_number,o.total_amount
HAVING ABS(o.total_amount-paid_amount)>0.01;
