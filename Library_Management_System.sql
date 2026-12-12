-- Library_Management_System.sql
-- MySQL 8.0+

CREATE DATABASE IF NOT EXISTS LibraryManagement;
USE LibraryManagement;

DROP TABLE IF EXISTS Book_Issues;
DROP TABLE IF EXISTS Books;
DROP TABLE IF EXISTS Members;
DROP TABLE IF EXISTS Authors;
DROP TABLE IF EXISTS Categories;

CREATE TABLE Categories(
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE Authors(
  author_id INT AUTO_INCREMENT PRIMARY KEY,
  author_name VARCHAR(100) NOT NULL
);

CREATE TABLE Members(
  member_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE,
  phone VARCHAR(15),
  joined_on DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Books(
  book_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  author_id INT NOT NULL,
  category_id INT NOT NULL,
  isbn VARCHAR(20) UNIQUE,
  available_copies INT NOT NULL DEFAULT 1 CHECK (available_copies>=0),
  FOREIGN KEY(author_id) REFERENCES Authors(author_id),
  FOREIGN KEY(category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Book_Issues(
  issue_id INT AUTO_INCREMENT PRIMARY KEY,
  book_id INT NOT NULL,
  member_id INT NOT NULL,
  issue_date DATE NOT NULL,
  return_date DATE,
  FOREIGN KEY(book_id) REFERENCES Books(book_id),
  FOREIGN KEY(member_id) REFERENCES Members(member_id)
);

INSERT INTO Categories(category_name) VALUES
('Programming'),('Database'),('AI'),('Networking'),('Fiction');

INSERT INTO Authors(author_name) VALUES
('Robert Martin'),('Herbert Schildt'),('Andrew Hunt'),
('Ian Sommerville'),('Thomas Cormen');

INSERT INTO Members(full_name,email,phone) VALUES
('Durga Prasad','durga@example.com','9876543210'),
('Rahul Kumar','rahul@example.com','9123456780'),
('Priya Sharma','priya@example.com','9988776655'),
('Ananya Reddy','ananya@example.com','9871234567'),
('Arjun Singh','arjun@example.com','9012345678');

INSERT INTO Books(title,author_id,category_id,isbn,available_copies) VALUES
('Clean Code',1,1,'9780132350884',4),
('Java Complete Reference',2,1,'9781260440232',3),
('The Pragmatic Programmer',3,1,'9780201616224',5),
('Software Engineering',4,2,'9780133943030',2),
('Introduction to Algorithms',5,2,'9780262046305',6);

INSERT INTO Book_Issues(book_id,member_id,issue_date,return_date) VALUES
(1,1,'2026-08-01',NULL),
(2,2,'2026-08-02',NULL),
(3,3,'2026-07-25','2026-08-01');

-- Sample Queries

-- View all books
SELECT * FROM Books;

-- Available books
SELECT title,available_copies
FROM Books
WHERE available_copies>0;

-- Inner Join
SELECT m.full_name,b.title,i.issue_date
FROM Book_Issues i
JOIN Members m ON i.member_id=m.member_id
JOIN Books b ON i.book_id=b.book_id;

-- Books per category
SELECT c.category_name,COUNT(*) AS total_books
FROM Books b
JOIN Categories c ON b.category_id=c.category_id
GROUP BY c.category_name;

-- Update
UPDATE Books
SET available_copies=available_copies-1
WHERE book_id=1;

-- Delete
DELETE FROM Book_Issues
WHERE issue_id=3;

-- View
CREATE OR REPLACE VIEW Available_Books AS
SELECT book_id,title,available_copies
FROM Books
WHERE available_copies>0;

-- Function
DELIMITER //
CREATE FUNCTION TotalBooks()
RETURNS INT
DETERMINISTIC
BEGIN
  DECLARE total INT;
  SELECT COUNT(*) INTO total FROM Books;
  RETURN total;
END//
DELIMITER ;

-- Stored Procedure
DELIMITER //
CREATE PROCEDURE GetMemberIssues(IN p_member INT)
BEGIN
 SELECT b.title,i.issue_date,i.return_date
 FROM Book_Issues i
 JOIN Books b ON i.book_id=b.book_id
 WHERE i.member_id=p_member;
END//
DELIMITER ;

-- Trigger
DELIMITER //
CREATE TRIGGER trg_reduce_stock
AFTER INSERT ON Book_Issues
FOR EACH ROW
BEGIN
 UPDATE Books
 SET available_copies=available_copies-1
 WHERE book_id=NEW.book_id;
END//
DELIMITER ;

-- Transaction
START TRANSACTION;
UPDATE Books SET available_copies=available_copies+1 WHERE book_id=2;
COMMIT;
