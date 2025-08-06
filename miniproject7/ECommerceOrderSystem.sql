CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    discount DECIMAL(5,2) DEFAULT 0.00,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_name VARCHAR(100),
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE order_audit (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    audit_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    action VARCHAR(50)
);
CREATE VIEW view_order_summary AS
SELECT 
    o.order_id,
    c.customer_name,
    (
        SELECT SUM(oi.quantity * oi.price)
        FROM order_items oi
        WHERE oi.order_id = o.order_id
    ) AS total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;
DELIMITER $$

CREATE PROCEDURE place_order(
    IN p_customer_id INT,
    IN p_discount DECIMAL(5,2),
    IN p_items JSON
)
BEGIN
    DECLARE v_order_id INT;

    -- Insert into orders
    INSERT INTO orders (customer_id, discount)
    VALUES (p_customer_id, p_discount);

    SET v_order_id = LAST_INSERT_ID();

    -- Insert items
    DECLARE i INT DEFAULT 0;
    DECLARE j INT DEFAULT JSON_LENGTH(p_items);

    WHILE i < j DO
        INSERT INTO order_items (order_id, product_name, quantity, price)
        VALUES (
            v_order_id,
            JSON_UNQUOTE(JSON_EXTRACT(p_items, CONCAT('$[', i, '].product_name'))),
            JSON_EXTRACT(p_items, CONCAT('$[', i, '].quantity')),
            JSON_EXTRACT(p_items, CONCAT('$[', i, '].price'))
        );
        SET i = i + 1;
    END WHILE;
END $$

DELIMITER ;
[
  {"product_name": "Laptop", "quantity": 1, "price": 65000},
  {"product_name": "Mouse", "quantity": 2, "price": 500}
]
DELIMITER $$

CREATE FUNCTION get_order_total(p_order_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);
    
    SELECT SUM(quantity * price)
    INTO total
    FROM order_items
    WHERE order_id = p_order_id;

    RETURN total;
END $$

DELIMITER ;
DELIMITER $$

CREATE TRIGGER after_order_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO order_audit (order_id, action)
    VALUES (NEW.order_id, 'Order Created');
END $$

DELIMITER ;
-- Read-only customer view
CREATE VIEW view_customers_basic AS
SELECT customer_id, customer_name, email FROM customers;

-- Grant SELECT only to employee role (example)
GRANT SELECT ON view_customers_basic TO 'employee_user'@'%';
REVOKE ALL PRIVILEGES ON customers FROM 'employee_user'@'%';
