CREATE DATABASE IF NOT EXISTS retailpro CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE retailpro;

CREATE TABLE stores (
  store_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  store_name VARCHAR(120) NOT NULL,
  email VARCHAR(160) UNIQUE,
  phone VARCHAR(30),
  address VARCHAR(255),
  city VARCHAR(80), state VARCHAR(80), postal_code VARCHAR(20),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE employees (
  employee_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  store_id BIGINT UNSIGNED NOT NULL,
  full_name VARCHAR(140) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin','manager','cashier') NOT NULL DEFAULT 'cashier',
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_employee_store FOREIGN KEY (store_id) REFERENCES stores(store_id)
) ENGINE=InnoDB;

CREATE TABLE customers (
  customer_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  email VARCHAR(160) UNIQUE,
  phone VARCHAR(30),
  city VARCHAR(80),
  joined_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_customer_name(last_name, first_name)
) ENGINE=InnoDB;

CREATE TABLE suppliers (
  supplier_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  supplier_name VARCHAR(140) NOT NULL,
  contact_email VARCHAR(160),
  phone VARCHAR(30),
  city VARCHAR(80),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE categories (
  category_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  category_name VARCHAR(100) NOT NULL UNIQUE,
  description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE products (
  product_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  category_id BIGINT UNSIGNED NOT NULL,
  supplier_id BIGINT UNSIGNED NOT NULL,
  sku VARCHAR(40) NOT NULL UNIQUE,
  product_name VARCHAR(180) NOT NULL,
  description TEXT,
  unit_cost DECIMAL(12,2) NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  reorder_level INT UNSIGNED NOT NULL DEFAULT 10,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_product_cost CHECK(unit_cost >= 0),
  CONSTRAINT chk_product_price CHECK(unit_price >= unit_cost),
  CONSTRAINT fk_product_category FOREIGN KEY(category_id) REFERENCES categories(category_id),
  CONSTRAINT fk_product_supplier FOREIGN KEY(supplier_id) REFERENCES suppliers(supplier_id),
  INDEX idx_product_category(category_id),
  FULLTEXT INDEX ft_product_search(product_name, description)
) ENGINE=InnoDB;

CREATE TABLE inventory (
  store_id BIGINT UNSIGNED NOT NULL,
  product_id BIGINT UNSIGNED NOT NULL,
  quantity_on_hand INT NOT NULL DEFAULT 0,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY(store_id, product_id),
  CONSTRAINT chk_inventory_nonnegative CHECK(quantity_on_hand >= 0),
  CONSTRAINT fk_inventory_store FOREIGN KEY(store_id) REFERENCES stores(store_id),
  CONSTRAINT fk_inventory_product FOREIGN KEY(product_id) REFERENCES products(product_id),
  INDEX idx_inventory_quantity(quantity_on_hand)
) ENGINE=InnoDB;

CREATE TABLE orders (
  order_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  store_id BIGINT UNSIGNED NOT NULL,
  customer_id BIGINT UNSIGNED NOT NULL,
  employee_id BIGINT UNSIGNED NOT NULL,
  order_number VARCHAR(32) NOT NULL UNIQUE,
  order_status ENUM('pending','confirmed','completed','cancelled','refunded') NOT NULL DEFAULT 'pending',
  subtotal DECIMAL(13,2) NOT NULL DEFAULT 0,
  discount_amount DECIMAL(13,2) NOT NULL DEFAULT 0,
  tax_amount DECIMAL(13,2) NOT NULL DEFAULT 0,
  total_amount DECIMAL(13,2) NOT NULL DEFAULT 0,
  ordered_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_store FOREIGN KEY(store_id) REFERENCES stores(store_id),
  CONSTRAINT fk_order_customer FOREIGN KEY(customer_id) REFERENCES customers(customer_id),
  CONSTRAINT fk_order_employee FOREIGN KEY(employee_id) REFERENCES employees(employee_id),
  INDEX idx_orders_date_status(ordered_at, order_status),
  INDEX idx_orders_customer(customer_id, ordered_at)
) ENGINE=InnoDB;

CREATE TABLE order_items (
  order_item_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  product_id BIGINT UNSIGNED NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  unit_cost DECIMAL(12,2) NOT NULL,
  line_discount DECIMAL(12,2) NOT NULL DEFAULT 0,
  line_total DECIMAL(13,2) GENERATED ALWAYS AS ((quantity * unit_price) - line_discount) STORED,
  CONSTRAINT chk_item_quantity CHECK(quantity > 0),
  CONSTRAINT chk_item_discount CHECK(line_discount >= 0 AND line_discount <= quantity * unit_price),
  CONSTRAINT fk_item_order FOREIGN KEY(order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
  CONSTRAINT fk_item_product FOREIGN KEY(product_id) REFERENCES products(product_id),
  INDEX idx_items_product(product_id)
) ENGINE=InnoDB;

CREATE TABLE payments (
  payment_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  payment_reference VARCHAR(80) UNIQUE,
  payment_method ENUM('cash','card','upi','net_banking','wallet') NOT NULL,
  payment_status ENUM('initiated','successful','failed','refunded') NOT NULL DEFAULT 'initiated',
  amount DECIMAL(13,2) NOT NULL,
  paid_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_payment_amount CHECK(amount > 0),
  CONSTRAINT fk_payment_order FOREIGN KEY(order_id) REFERENCES orders(order_id),
  INDEX idx_payment_status_date(payment_status, paid_at)
) ENGINE=InnoDB;

CREATE TABLE inventory_movements (
  movement_id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  store_id BIGINT UNSIGNED NOT NULL,
  product_id BIGINT UNSIGNED NOT NULL,
  employee_id BIGINT UNSIGNED NOT NULL,
  movement_type ENUM('purchase','sale','return','adjustment') NOT NULL,
  quantity_change INT NOT NULL,
  reference_note VARCHAR(255),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_movement_store FOREIGN KEY(store_id) REFERENCES stores(store_id),
  CONSTRAINT fk_movement_product FOREIGN KEY(product_id) REFERENCES products(product_id),
  CONSTRAINT fk_movement_employee FOREIGN KEY(employee_id) REFERENCES employees(employee_id),
  INDEX idx_movement_product_date(product_id, created_at)
) ENGINE=InnoDB;
