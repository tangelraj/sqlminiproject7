CREATE VIEW view_account_summary AS
SELECT 
    account_id,
    customer_name,
    account_type,
    balance,
    last_transaction_date
FROM accounts
WHERE is_fraud = FALSE;
DELIMITER $$

CREATE PROCEDURE transfer_funds(IN from_ac INT, IN to_ac INT, IN amt DECIMAL(10,2))
BEGIN
    DECLARE from_balance DECIMAL(10,2);

    START TRANSACTION;

    -- Get balance
    SELECT balance INTO from_balance FROM accounts WHERE account_id = from_ac FOR UPDATE;

    -- Check if balance is sufficient
    IF from_balance < amt THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient funds';
    ELSE
        -- Deduct from sender
        UPDATE accounts SET balance = balance - amt WHERE account_id = from_ac;

        -- Add to receiver
        UPDATE accounts SET balance = balance + amt WHERE account_id = to_ac;

        -- Log transaction (optional)
        INSERT INTO transactions(account_id, transaction_type, amount, description, transaction_date)
        VALUES (from_ac, 'debit', amt, CONCAT('Transfer to ', to_ac), NOW()),
               (to_ac, 'credit', amt, CONCAT('Transfer from ', from_ac), NOW());
    END IF;

    COMMIT;
END$$

DELIMITER ;
DELIMITER $$

CREATE FUNCTION get_transaction_count(acc_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE txn_count INT;
    SELECT COUNT(*) INTO txn_count
    FROM transactions
    WHERE account_id = acc_id;
    RETURN txn_count;
END$$

DELIMITER ;
DELIMITER $$

CREATE TRIGGER before_transfer
BEFORE UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF NEW.balance < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer denied: Overdraft not allowed';
    END IF;
END$$

DELIMITER ;
-- This view hides sensitive fields like full address, fraud flag, etc.
CREATE VIEW teller_account_view AS
SELECT 
    account_id,
    customer_name,
    account_type,
    balance
FROM accounts
WHERE is_fraud = FALSE;

-- Then grant only this view access to teller roles
GRANT SELECT ON teller_account_view TO 'teller_user'@'localhost';
