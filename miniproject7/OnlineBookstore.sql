CREATE DATABASE IF NOT EXISTS bookstore_db;
USE bookstore_db;
CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    author_id INT,
    genre_id INT,
    publisher_id INT,
    price DECIMAL(8,2),
    publication_year INT,
    FOREIGN KEY (author_id) REFERENCES authors(author_id),
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id),
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
);
CREATE TABLE authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL
);
CREATE TABLE genres (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    genre_name VARCHAR(100) NOT NULL
);
CREATE TABLE publishers (
    publisher_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100)
);
CREATE TABLE sales (
    sale_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT,
    sale_date DATE,
    quantity INT,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);
-- Already clustered by default in MySQL/InnoDB on PRIMARY KEY (book_id)
CREATE INDEX idx_title ON books(title);
CREATE INDEX idx_author ON books(author_id);
EXPLAIN
SELECT b.title, a.name
FROM books b
JOIN authors a ON b.author_id = a.author_id
WHERE b.title LIKE 'Harry Potter%'
  AND a.name = 'J.K. Rowling';
SELECT 
    b.title, 
    a.name AS author, 
    g.genre_name, 
    p.name AS publisher
FROM books b
JOIN authors a ON b.author_id = a.author_id
JOIN genres g ON b.genre_id = g.genre_id
JOIN publishers p ON b.publisher_id = p.publisher_id;
CREATE TABLE monthly_sales_summary (
    month YEAR,
    month_name VARCHAR(20),
    book_id INT,
    total_quantity INT,
    total_amount DECIMAL(10,2),
    PRIMARY KEY (month, book_id)
);
INSERT INTO monthly_sales_summary (month, month_name, book_id, total_quantity, total_amount)
SELECT 
    DATE_FORMAT(sale_date, '%Y-%m') AS month,
    MONTHNAME(sale_date) AS month_name,
    book_id,
    SUM(quantity) AS total_quantity,
    SUM(total_amount) AS total_amount
FROM sales
GROUP BY month, book_id;
-- Top-selling books (Page 1, 10 per page)
SELECT b.title, SUM(s.quantity) AS total_sold
FROM books b
JOIN sales s ON b.book_id = s.book_id
GROUP BY b.book_id
ORDER BY total_sold DESC
LIMIT 0, 10;

-- For page 2 (next 10)
INSERT INTO authors (name) VALUES ('J.K. Rowling'), ('George R.R. Martin');
INSERT INTO genres (genre_name) VALUES ('Fantasy'), ('Science Fiction');
INSERT INTO publishers (name, contact_email) VALUES ('Bloomsbury', 'contact@bloomsbury.com');

INSERT INTO books (title, author_id, genre_id, publisher_id, price, publication_year)
VALUES 
('Harry Potter and the Sorcerer\'s Stone', 1, 1, 1, 499.99, 1997),
('A Game of Thrones', 2, 1, 1, 599.99, 1996);
