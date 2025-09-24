 pions_auto_parts_full.sql
 Full database schema for "Pion's Auto Parts Shop"
CREATE DATABASE pions_auto_parts_full
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;
USE pions_auto_parts_full;

1. Suppliers (many products can have many suppliers via product_suppliers)
CREATE TABLE suppliers (
  supplier_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  contact_name VARCHAR(100),
  phone VARCHAR(30),
  email VARCHAR(100),
  address TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY ux_supplier_name (name)
) ENGINE=InnoDB;

 2. Categories (product categorization - one-to-many)
CREATE TABLE categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY ux_category_name (name)
) ENGINE=InnoDB;

3. Products (one product belongs to one category; many-to-many with suppliers)
CREATE TABLE products (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  sku VARCHAR(80) NOT NULL,
  category_id INT NULL,
  price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  cost DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  stock INT NOT NULL DEFAULT 0,
  reorder_level INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ux_products_sku UNIQUE (sku),
  CONSTRAINT fk_products_category FOREIGN KEY (category_id)
    REFERENCES categories(category_id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

 4. product_suppliers (many-to-many between products and suppliers)
CREATE TABLE product_suppliers (
  product_id INT NOT NULL,
  supplier_id INT NOT NULL,
  supplier_sku VARCHAR(100),
  lead_time_days INT DEFAULT NULL,
  price_from_supplier DECIMAL(12,2) DEFAULT NULL,
  PRIMARY KEY (product_id, supplier_id),
  INDEX idx_ps_supplier (supplier_id),
  CONSTRAINT fk_ps_product FOREIGN KEY (product_id)
    REFERENCES products(product_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_ps_supplier FOREIGN KEY (supplier_id)
    REFERENCES suppliers(supplier_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

 5. Customers
CREATE TABLE customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  email VARCHAR(120),
  phone VARCHAR(30),
  address TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY ux_customers_email (email)
) ENGINE=InnoDB;

 6. Employees
CREATE TABLE employees (
  employee_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  job_title VARCHAR(100),
  email VARCHAR(120),
  phone VARCHAR(30),
  hired_date DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY ux_employees_email (email)
) ENGINE=InnoDB;

7. Orders (sales) - one customer can have many orders
CREATE TABLE orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  order_number VARCHAR(50) NOT NULL,
  customer_id INT NOT NULL,
  employee_id INT DEFAULT NULL,
  order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(30) NOT NULL DEFAULT 'Pending', -- e.g., Pending, Shipped, Cancelled
  total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  notes TEXT,
  CONSTRAINT ux_orders_number UNIQUE (order_number),
  CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_orders_employee FOREIGN KEY (employee_id)
    REFERENCES employees(employee_id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

 8. Order items (one-to-many: order -> order_items)
CREATE TABLE order_items (
  order_item_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  unit_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  line_total DECIMAL(12,2) AS (quantity * unit_price) STORED,
  CONSTRAINT fk_oi_order FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_oi_product FOREIGN KEY (product_id)
    REFERENCES products(product_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

9. Purchase Orders to suppliers (for restocking)
CREATE TABLE purchase_orders (
  po_id INT AUTO_INCREMENT PRIMARY KEY,
  po_number VARCHAR(60) NOT NULL,
  supplier_id INT NOT NULL,
  created_by INT DEFAULT NULL, -- employee who created PO
  order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expected_date DATE DEFAULT NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'Open',
  total_amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  CONSTRAINT ux_po_number UNIQUE (po_number),
  CONSTRAINT fk_po_supplier FOREIGN KEY (supplier_id)
    REFERENCES suppliers(supplier_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_po_employee FOREIGN KEY (created_by)
    REFERENCES employees(employee_id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

10. Purchase order items
CREATE TABLE purchase_order_items (
  po_item_id INT AUTO_INCREMENT PRIMARY KEY,
  po_id INT NOT NULL,
  product_id INT NOT NULL,
  qty_ordered INT NOT NULL DEFAULT 1,
  unit_cost DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  line_total DECIMAL(12,2) AS (qty_ordered * unit_cost) STORED,
  CONSTRAINT fk_poi_po FOREIGN KEY (po_id)
    REFERENCES purchase_orders(po_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_poi_product FOREIGN KEY (product_id)
    REFERENCES products(product_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

11. Inventory movements (track stock changes)
CREATE TABLE inventory_movements (
  movement_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  movement_type ENUM('IN','OUT','ADJUSTMENT','SALE') NOT NULL,
  quantity INT NOT NULL,
  source VARCHAR(120) DEFAULT NULL, -- e.g., PO#123, Order#456
  note TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_inv_product FOREIGN KEY (product_id)
    REFERENCES products(product_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

 12. Audit logs (optional)
CREATE TABLE audit_logs (
  log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  event_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  entity VARCHAR(100),
  entity_id VARCHAR(100),
  action VARCHAR(50),
  user VARCHAR(100),
  details TEXT
) ENGINE=InnoDB;

 13. Useful indexes for performance
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_inventory_product ON inventory_movements(product_id);

14. Example constraints and data integrity notes:
products.sku is unique
 orders.order_number and purchase_orders.po_number are unique
product_suppliers defines many-to-many
order_items and purchase_order_items cascade on order/po deletion

Optional: sample data (commented out). Uncomment to insert example rows.
 INSERT INTO suppliers (name, contact_name, phone, email, address) VALUES ('ACME Auto Supplies','John Doe','0710000000','acme@example.com','Nairobi');
 INSERT INTO categories (name, description) VALUES ('Brakes','Braking system parts'), ('Lubricants','Engine and transmission oils');
 INSERT INTO products (name, sku, category_id, price, cost, stock, reorder_level) VALUES ('Brake Pads','BP-001',1,2500.00,1500.00,50,10);
 INSERT INTO customers (name, email, phone, address) VALUES ('Pion Motors','pion@example.com','0711111111','Nairobi');

 End of schema
