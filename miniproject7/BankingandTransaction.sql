CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    address TEXT
);
CREATE TABLE branches (
    branch_id INT PRIMARY KEY AUTO_INCREMENT,
    branch_name VARCHAR(100),
    location VARCHAR(100)
);
CREATE TABLE accounts (
    account_no INT PRIMARY KEY,
    customer_id INT,
    branch_id INT,
    account_type VARCHAR(20),
    open_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);
CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_no INT,
    transaction_date DATETIME,
    amount DECIMAL(12,2),
    transaction_type ENUM('credit', 'debit'),
    description TEXT,
    FOREIGN KEY (account_no) REFERENCES accounts(account_no)
);
CREATE INDEX idx_account_no ON transactions(account_no);
CREATE INDEX idx_transaction_date ON transactions(transaction_date);
CREATE INDEX idx_branch_id ON accounts(branch_id);
EXPLAIN 
SELECT SUM(CASE 
            WHEN transaction_type = 'credit' THEN amount 
            ELSE -amount 
           END) AS balance
FROM transactions
WHERE account_no = 1001;
SELECT 
    t1.transaction_id,
    t1.transaction_date,
    t1.amount,
    t1.transaction_type,
    (
      SELECT SUM(CASE 
                  WHEN t2.transaction_type = 'credit' THEN t2.amount 
                  ELSE -t2.amount 
                END)
      FROM transactions t2
      WHERE t2.account_no = t1.account_no 
        AND t2.transaction_date <= t1.transaction_date
    ) AS running_balance
FROM transactions t1
WHERE t1.account_no = 1001
ORDER BY t1.transaction_date;
CREATE VIEW account_statement AS
SELECT 
    a.account_no,
    c.name AS customer_name,
    b.branch_name,
    t.transaction_date,
    t.transaction_type,
    t.amount,
    t.description
FROM transactions t
JOIN accounts a ON t.account_no = a.account_no
JOIN customers c ON a.customer_id = c.customer_id
JOIN branches b ON a.branch_id = b.branch_id;
SELECT *
FROM transactions
ORDER BY transaction_date DESC
LIMIT 10;
