import {Router} from 'express';
import {pool} from '../config/db.js';
const router=Router();
router.get('/summary',async(req,res,next)=>{
 try {
  const storeId=req.user.storeId;
  const [[summary]]=await pool.execute(`SELECT COUNT(*) total_orders, COALESCE(SUM(total_amount),0) revenue,
    COALESCE(AVG(total_amount),0) average_order_value FROM orders WHERE store_id=? AND order_status='completed'`,[storeId]);
  const [[customers]]=await pool.execute('SELECT COUNT(DISTINCT customer_id) total_customers FROM orders WHERE store_id=?',[storeId]);
  const [[lowStock]]=await pool.execute(`SELECT COUNT(*) low_stock_products FROM inventory i JOIN products p ON p.product_id=i.product_id WHERE i.store_id=? AND i.quantity_on_hand<=p.reorder_level`,[storeId]);
  const [monthly]=await pool.execute(`SELECT DATE_FORMAT(ordered_at,'%Y-%m') month,ROUND(SUM(total_amount),2) revenue FROM orders WHERE store_id=? AND order_status='completed' GROUP BY month ORDER BY month`,[storeId]);
  res.json({...summary,...customers,...lowStock,monthly});
 } catch(e){next(e)}
});
export default router;
