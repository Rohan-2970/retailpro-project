import {Router} from 'express';
import {pool} from '../config/db.js';
const router=Router();
router.post('/',async(req,res,next)=>{
 const {customerId,items,paymentMethod='upi'}=req.body;
 if(!customerId||!Array.isArray(items)||items.length===0) return res.status(400).json({error:'customerId and at least one item are required'});
 const conn=await pool.getConnection();
 try {
  await conn.beginTransaction();
  const [customer]=await conn.execute('SELECT customer_id FROM customers WHERE customer_id=?',[customerId]);
  if(!customer.length) throw Object.assign(new Error('Customer not found'),{status:404});
  let subtotal=0; const prepared=[];
  for(const item of items){
   const qty=Number(item.quantity);
   if(!Number.isInteger(qty)||qty<1) throw Object.assign(new Error('Item quantity must be a positive integer'),{status:400});
   const [products]=await conn.execute('SELECT p.product_id,p.unit_price,p.unit_cost,i.quantity_on_hand FROM products p JOIN inventory i ON i.product_id=p.product_id WHERE p.product_id=? AND i.store_id=? AND p.active=1 FOR UPDATE',[item.productId,req.user.storeId]);
   const p=products[0]; if(!p) throw Object.assign(new Error(`Product ${item.productId} is unavailable`),{status:404});
   if(p.quantity_on_hand<qty) throw Object.assign(new Error(`Insufficient stock for product ${item.productId}`),{status:409});
   subtotal+=p.unit_price*qty; prepared.push({...p,quantity:qty});
  }
  const discount=0,tax=Number((subtotal*0.18).toFixed(2)),total=Number((subtotal+tax-discount).toFixed(2));
  const orderNumber=`RP-${Date.now()}-${Math.floor(Math.random()*1000)}`;
  const [order]=await conn.execute(`INSERT INTO orders(store_id,customer_id,employee_id,order_number,order_status,subtotal,discount_amount,tax_amount,total_amount)
    VALUES(?,?,?,?,'completed',?,?,?,?,?)`.replace("'completed',?,?,?,?,?","'completed',?,?,?,?"),[req.user.storeId,customerId,req.user.sub,orderNumber,subtotal,discount,tax,total]);
  for(const p of prepared){
   await conn.execute('INSERT INTO order_items(order_id,product_id,quantity,unit_price,unit_cost) VALUES(?,?,?,?,?)',[order.insertId,p.product_id,p.quantity,p.unit_price,p.unit_cost]);
   await conn.execute('UPDATE inventory SET quantity_on_hand=quantity_on_hand-? WHERE store_id=? AND product_id=?',[p.quantity,req.user.storeId,p.product_id]);
   await conn.execute("INSERT INTO inventory_movements(store_id,product_id,employee_id,movement_type,quantity_change,reference_note) VALUES(?,?,?,'sale',?,?)",[req.user.storeId,p.product_id,req.user.sub,-p.quantity,orderNumber]);
  }
  await conn.execute("INSERT INTO payments(order_id,payment_reference,payment_method,payment_status,amount,paid_at) VALUES(?,?,?,'successful',?,NOW())",[order.insertId,`PAY-${orderNumber}`,paymentMethod,total]);
  await conn.commit();res.status(201).json({orderId:order.insertId,orderNumber,subtotal,tax,total});
 } catch(e){await conn.rollback();next(e)} finally{conn.release()}
});
router.get('/',async(req,res,next)=>{
 try{const [rows]=await pool.execute('SELECT order_id,order_number,order_status,total_amount,ordered_at FROM orders WHERE store_id=? ORDER BY ordered_at DESC LIMIT 100',[req.user.storeId]);res.json(rows)}catch(e){next(e)}
});
export default router;
