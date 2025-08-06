CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255) NOT NULL,
    category_id INT,
    supplier_id INT,
    price DECIMAL(10, 2),
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);
CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100)
);
CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    stock_quantity INT,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    order_date DATE,
    customer_name VARCHAR(100)
);
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE product_sales_report (
    product_id INT,
    product_name VARCHAR(255),
    category_name VARCHAR(100),
    supplier_name VARCHAR(100),
    total_quantity_sold INT,
    total_sales_amount DECIMAL(12, 2),
    PRIMARY KEY (product_id)
);
INSERT INTO product_sales_report (product_id, product_name, category_name, supplier_name, total_quantity_sold, total_sales_amount)
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    s.supplier_name,
    SUM(oi.quantity) AS total_quantity,
    SUM(oi.quantity * oi.price) AS total_sales
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN suppliers s ON p.supplier_id = s.supplier_id
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id;
CREATE INDEX idx_product_name ON products(product_name);
CREATE INDEX idx_category_id ON products(category_id);
CREATE INDEX idx_supplier_id ON products(supplier_id);
EXPLAIN
SELECT * FROM products
WHERE product_name LIKE 'Laptop%'
  AND category_id = 2
  AND supplier_id = 3;
SELECT product_id, product_name, total_quantity
FROM (
    SELECT p.product_id, p.product_name, SUM(oi.quantity) AS total_quantity
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_id
) AS product_sales
WHERE total_quantity = (
    SELECT MAX(total_quantity)
    FROM (
        SELECT SUM(quantity) AS total_quantity
        FROM order_items
        GROUP BY product_id
    ) AS totals
);
-- WITH INDEX
EXPLAIN
SELECT p.product_name, c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id;

-- DROP INDEX and run again to compare
DROP INDEX idx_category_id ON products;

EXPLAIN
SELECT p.product_name, c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id;
SELECT p.product_name, SUM(oi.quantity) AS total_sold
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id
ORDER BY total_sold DESC
LIMIT 10;
INSERT INTO categories (category_name) VALUES ('Electronics'), ('Books');
INSERT INTO suppliers (supplier_name, contact_email) VALUES ('TechCorp', 'sales@techcorp.com');
INSERT INTO products (product_name, category_id, supplier_id, price) VALUES
('Smartphone X', 1, 1, 699.99),
('Wireless Earbuds', 1, 1, 149.99);

INSERT INTO inventory (product_id, stock_quantity) VALUES (1, 100), (2, 200);
