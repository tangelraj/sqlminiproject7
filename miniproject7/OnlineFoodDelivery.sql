-- 1. Customers
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    address TEXT
);

-- 2. Suppliers
CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    contact_info TEXT
);

-- 3. Menu Items
CREATE TABLE menu_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    description TEXT,
    price DECIMAL(8,2),
    supplier_cost DECIMAL(8,2),
    stock INT,
    supplier_id INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- 4. Orders
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 5. Order Items
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    item_id INT,
    quantity INT,
    item_price DECIMAL(8,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

-- 6. Delivery Queue
CREATE TABLE delivery_queue (
    delivery_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    delivery_status VARCHAR(50) DEFAULT 'Queued',
    expected_delivery_time DATETIME,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
CREATE VIEW view_menu_items AS
SELECT 
    item_id, name, description, price, stock
FROM 
    menu_items;
DELIMITER $$

CREATE PROCEDURE place_food_order(
    IN p_customer_id INT,
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE item_price DECIMAL(8,2);
    DECLARE total DECIMAL(10,2);

    -- Get item price
    SELECT price INTO item_price FROM menu_items WHERE item_id = p_item_id;

    SET total = item_price * p_quantity;

    -- Insert into orders
    INSERT INTO orders(customer_id, total_amount)
    VALUES (p_customer_id, total);

    -- Get last inserted order_id
    SET @last_order_id = LAST_INSERT_ID();

    -- Insert into order_items
    INSERT INTO order_items(order_id, item_id, quantity, item_price)
    VALUES (@last_order_id, p_item_id, p_quantity, item_price);

    -- Deduct stock
    UPDATE menu_items 
    SET stock = stock - p_quantity 
    WHERE item_id = p_item_id;

    -- Return receipt (SELECT from order + order_items)
    SELECT o.order_id, o.order_date, oi.item_id, mi.name, oi.quantity, oi.item_price, o.total_amount
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN menu_items mi ON mi.item_id = oi.item_id
    WHERE o.order_id = @last_order_id;
END $$

DELIMITER ;
DELIMITER $$

CREATE FUNCTION get_delivery_eta(p_order_id INT)
RETURNS DATETIME
DETERMINISTIC
BEGIN
    DECLARE eta DATETIME;
    SELECT expected_delivery_time INTO eta 
    FROM delivery_queue 
    WHERE order_id = p_order_id;
    RETURN eta;
END $$

DELIMITER ;
DELIMITER $$

CREATE TRIGGER after_order_placed
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO delivery_queue(order_id, expected_delivery_time)
    VALUES (NEW.order_id, DATE_ADD(NOW(), INTERVAL 30 MINUTE));
END $$

DELIMITER ;
-- Read-only access example (simplified for MySQL CLI)
GRANT SELECT ON view_menu_items TO 'customer_user'@'%';

-- Admin full access
GRANT ALL ON *.* TO 'admin_user'@'%';
