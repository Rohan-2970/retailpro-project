import {Router} from 'express';
import {pool} from '../config/db.js';
const router=Router();
router.get('/',async(req,res,next)=>{
 try {
  const page=Math.max(1,Number(req.query.page)||1), limit=Math.min(100,Math.max(1,Number(req.query.limit)||20));
  const search=`%${String(req.query.search||'').slice(0,80)}%`;
  const [rows]=await pool.execute(`SELECT p.product_id,p.sku,p.product_name,p.unit_cost,p.unit_price,p.reorder_level,c.category_name,COALESCE(i.quantity_on_hand,0) quantity_on_hand
   FROM products p JOIN categories c ON c.category_id=p.category_id LEFT JOIN inventory i ON i.product_id=p.product_id AND i.store_id=?
   WHERE p.active=1 AND (p.product_name LIKE ? OR p.sku LIKE ?) ORDER BY p.product_name LIMIT ? OFFSET ?`,[req.user.storeId,search,search,limit,(page-1)*limit]);
  res.json({data:rows,page,limit});
 } catch(e){next(e)}
});
router.post('/',async(req,res,next)=>{
 try {
  if(!['admin','manager'].includes(req.user.role)) return res.status(403).json({error:'Manager or admin role required'});
  const {category_id,supplier_id,sku,product_name,unit_cost,unit_price,reorder_level=10,initial_stock=0}=req.body;
  if(!category_id||!supplier_id||!sku||!product_name||unit_cost==null||unit_price==null||Number(unit_price)<Number(unit_cost)) return res.status(400).json({error:'Valid product fields are required; selling price must be at least cost'});
  const conn=await pool.getConnection();
  try {await conn.beginTransaction();
   const [r]=await conn.execute('INSERT INTO products(category_id,supplier_id,sku,product_name,unit_cost,unit_price,reorder_level) VALUES(?,?,?,?,?,?,?)',[category_id,supplier_id,sku,product_name,unit_cost,unit_price,reorder_level]);
   await conn.execute('INSERT INTO inventory(store_id,product_id,quantity_on_hand) VALUES(?,?,?)',[req.user.storeId,r.insertId,initial_stock]);
   await conn.commit();res.status(201).json({productId:r.insertId});
  } catch(e){await conn.rollback();throw e} finally{conn.release()}
 } catch(e){next(e)}
});
export default router;
