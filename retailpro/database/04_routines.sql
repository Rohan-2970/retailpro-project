USE retailpro;
DELIMITER $$
CREATE PROCEDURE sp_get_customer_purchase_history(IN p_customer_id BIGINT UNSIGNED)
BEGIN
 SELECT o.order_number,o.ordered_at,o.order_status,o.total_amount,
        COUNT(oi.order_item_id) line_items
 FROM orders o LEFT JOIN order_items oi ON oi.order_id=o.order_id
 WHERE o.customer_id=p_customer_id
 GROUP BY o.order_id,o.order_number,o.ordered_at,o.order_status,o.total_amount
 ORDER BY o.ordered_at DESC;
END$$

CREATE PROCEDURE sp_adjust_inventory(
 IN p_store_id BIGINT UNSIGNED, IN p_product_id BIGINT UNSIGNED,
 IN p_delta INT, IN p_employee_id BIGINT UNSIGNED, IN p_note VARCHAR(255)
)
BEGIN
 DECLARE v_current INT;
 START TRANSACTION;
 SELECT quantity_on_hand INTO v_current FROM inventory
 WHERE store_id=p_store_id AND product_id=p_product_id FOR UPDATE;
 IF v_current IS NULL OR v_current+p_delta<0 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Inventory row missing or adjustment would make stock negative';
 END IF;
 UPDATE inventory SET quantity_on_hand=quantity_on_hand+p_delta
 WHERE store_id=p_store_id AND product_id=p_product_id;
 INSERT INTO inventory_movements(store_id,product_id,employee_id,movement_type,quantity_change,reference_note)
 VALUES(p_store_id,p_product_id,p_employee_id,'adjustment',p_delta,p_note);
 COMMIT;
END$$
DELIMITER ;
