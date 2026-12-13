import {Router} from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import {pool} from '../config/db.js';
const router=Router();
router.post('/login',async(req,res,next)=>{
 try {
  const {email,password}=req.body;
  if(!email||!password) return res.status(400).json({error:'Email and password are required'});
  const [rows]=await pool.execute('SELECT employee_id,store_id,full_name,email,password_hash,role,active FROM employees WHERE email=?',[email]);
  const user=rows[0];
  if(!user||!user.active||!await bcrypt.compare(password,user.password_hash)) return res.status(401).json({error:'Invalid credentials'});
  const token=jwt.sign({sub:user.employee_id,storeId:user.store_id,role:user.role,name:user.full_name},process.env.JWT_SECRET,{expiresIn:process.env.JWT_EXPIRES_IN||'8h'});
  res.json({token,user:{id:user.employee_id,name:user.full_name,email:user.email,role:user.role,storeId:user.store_id}});
 } catch(e){next(e)}
});
export default router;
