CREATE VIEW view_book_availability AS
SELECT 
    book_id,
    title,
    author,
    genre,
    total_copies - issued_copies AS available_copies
FROM books;
DELIMITER //

CREATE PROCEDURE issue_book(IN p_member_id INT, IN p_book_id INT)
BEGIN
    DECLARE v_available INT;

    -- Check availability
    SELECT total_copies - issued_copies INTO v_available
    FROM books WHERE book_id = p_book_id;

    IF v_available > 0 THEN
        -- Insert issue record
        INSERT INTO book_issues(member_id, book_id, issue_date)
        VALUES (p_member_id, p_book_id, CURDATE());

        -- Update issued copies
        UPDATE books
        SET issued_copies = issued_copies + 1
        WHERE book_id = p_book_id;
    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book not available for issue.';
    END IF;
END //

DELIMITER ;
DELIMITER //

CREATE FUNCTION get_due_date(issue_date DATE)
RETURNS DATE
DETERMINISTIC
BEGIN
    RETURN DATE_ADD(issue_date, INTERVAL 14 DAY);
END //

DELIMITER ;
DELIMITER //

CREATE TRIGGER after_issue
AFTER INSERT ON book_issues
FOR EACH ROW
BEGIN
    UPDATE books
    SET issued_copies = issued_copies + 1
    WHERE book_id = NEW.book_id;
END //

DELIMITER ;
-- Admins can query full table `books`
-- Members can only access via view `view_book_availability`

-- Example: Granting view access
GRANT SELECT ON view_book_availability TO 'member_user'@'%';
REVOKE SELECT ON books FROM 'member_user'@'%';
CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(255),
    author VARCHAR(255),
    genre VARCHAR(100),
    total_copies INT,
    issued_copies INT DEFAULT 0,
    supplier_name VARCHAR(255),
    purchase_price DECIMAL(8,2)
);

CREATE TABLE book_issues (
    issue_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT,
    book_id INT,
    issue_date DATE
);
