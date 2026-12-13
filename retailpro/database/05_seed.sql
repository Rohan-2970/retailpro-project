USE retailpro;
INSERT INTO stores(store_name,email,phone,address,city,state,postal_code) VALUES
('RetailPro Chennai Central','chennai@retailpro.demo','04440001001','Anna Salai','Chennai','Tamil Nadu','600002'),
('RetailPro Coimbatore','cbe@retailpro.demo','04224000101','Avinashi Road','Coimbatore','Tamil Nadu','641018');
INSERT INTO employees(store_id,full_name,email,password_hash,role) VALUES
(1,'Aarav Menon','aarav@retailpro.demo','$2b$10$REPLACE_WITH_BCRYPT_HASH','admin'),
(1,'Diya Kumar','diya@retailpro.demo','$2b$10$REPLACE_WITH_BCRYPT_HASH','manager'),
(2,'Kabir Shah','kabir@retailpro.demo','$2b$10$REPLACE_WITH_BCRYPT_HASH','cashier');
INSERT INTO customers(first_name,last_name,email,phone,city) VALUES
('Ananya','Rao','ananya@example.com','9000000001','Chennai'),('Vihaan','Iyer','vihaan@example.com','9000000002','Chennai'),
('Meera','Nair','meera@example.com','9000000003','Coimbatore'),('Arjun','Das','arjun@example.com','9000000004','Bengaluru'),
('Ishita','Patel','ishita@example.com','9000000005','Chennai'),('Rohan','Verma','rohan@example.com','9000000006','Coimbatore');
INSERT INTO suppliers(supplier_name,contact_email,phone,city) VALUES
('SouthTech Distributors','sales@southtech.demo','9000010001','Chennai'),('DailyHome Wholesale','orders@dailyhome.demo','9000010002','Coimbatore'),
('UrbanWear Supply','hello@urbanwear.demo','9000010003','Bengaluru');
INSERT INTO categories(category_name,description) VALUES
('Electronics','Consumer electronic devices'),('Home & Kitchen','Home appliances and kitchenware'),('Fashion','Clothing and accessories'),('Stationery','Office and study supplies');
INSERT INTO products(category_id,supplier_id,sku,product_name,description,unit_cost,unit_price,reorder_level) VALUES
(1,1,'ELEC-001','Wireless Mouse','Ergonomic wireless mouse',350,599,15),
(1,1,'ELEC-002','Mechanical Keyboard','Tenkeyless mechanical keyboard',1600,2499,8),
(1,1,'ELEC-003','USB-C Hub','Six-port USB-C adapter',900,1499,10),
(2,2,'HOME-001','Insulated Bottle','750ml stainless steel bottle',220,449,20),
(2,2,'HOME-002','Mixer Grinder','Three-jar mixer grinder',2100,3299,5),
(3,3,'FASH-001','Cotton T-Shirt','Unisex cotton crew neck',280,599,25),
(3,3,'FASH-002','Everyday Backpack','Water-resistant backpack',650,1199,12),
(4,2,'STAT-001','Notebook Pack','Pack of five ruled notebooks',90,179,30),
(4,2,'STAT-002','Gel Pen Set','Pack of ten blue gel pens',55,119,30);
INSERT INTO inventory(store_id,product_id,quantity_on_hand) VALUES
(1,1,60),(1,2,18),(1,3,9),(1,4,75),(1,5,7),(1,6,90),(1,7,22),(1,8,120),(1,9,200),
(2,1,25),(2,2,6),(2,3,14),(2,4,40),(2,5,3),(2,6,45),(2,7,8),(2,8,70),(2,9,110);
INSERT INTO orders(store_id,customer_id,employee_id,order_number,order_status,subtotal,discount_amount,tax_amount,total_amount,ordered_at) VALUES
(1,1,2,'RP-2026-0001','completed',3098,100,539.64,3537.64,'2026-01-05 10:15:00'),
(1,2,2,'RP-2026-0002','completed',1198,0,215.64,1413.64,'2026-01-18 14:20:00'),
(2,3,3,'RP-2026-0003','completed',3299,200,557.82,3656.82,'2026-02-03 11:05:00'),
(1,1,2,'RP-2026-0004','completed',2499,150,422.82,2771.82,'2026-02-14 16:40:00'),
(2,4,3,'RP-2026-0005','completed',1797,0,323.46,2120.46,'2026-03-02 12:30:00'),
(1,5,2,'RP-2026-0006','pending',1499,0,269.82,1768.82,'2026-03-11 09:45:00');
INSERT INTO order_items(order_id,product_id,quantity,unit_price,unit_cost,line_discount) VALUES
(1,2,1,2499,1600,0),(1,1,1,599,350,100),(2,6,2,599,280,0),(3,5,1,3299,2100,0),
(4,2,1,2499,1600,150),(5,6,3,599,280,0),(6,3,1,1499,900,0);
INSERT INTO payments(order_id,payment_reference,payment_method,payment_status,amount,paid_at) VALUES
(1,'PAY-RP-0001','upi','successful',3537.64,'2026-01-05 10:16:00'),
(2,'PAY-RP-0002','card','successful',1413.64,'2026-01-18 14:21:00'),
(3,'PAY-RP-0003','upi','successful',3656.82,'2026-02-03 11:06:00'),
(4,'PAY-RP-0004','card','successful',2771.82,'2026-02-14 16:41:00'),
(5,'PAY-RP-0005','cash','successful',2120.46,'2026-03-02 12:31:00'),
(6,'PAY-RP-0006','upi','initiated',1768.82,NULL);
