Library Management Database Schema
Entities:

Users – Library members and staff

Books – Each book in the library

Authors – A book may have multiple authors

Categories – Book classification (e.g., Fiction, Science)

Loans – Track which user borrowed which book

Reservations – Users can reserve books

🔑 Relationships:

One-to-Many: A user can borrow many books → Users → Loans

Many-to-Many: A book can have multiple authors, and an author can write multiple books → Books ↔ Authors (via BookAuthors)

One-to-One: Each user has exactly one unique library card → Users → LibraryCards

The code with comments: -- Create Database
CREATE DATABASE LibraryManagement;
USE LibraryManagement;

-- Users Table
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    role ENUM('Member', 'Staff') DEFAULT 'Member',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Library Cards (One-to-One with Users)
CREATE TABLE LibraryCards (
    card_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNIQUE,
    issue_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- Authors Table
CREATE TABLE Authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    nationality VARCHAR(50)
);

-- Categories Table
CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

-- Books Table
CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    category_id INT,
    publication_year YEAR,
    copies_available INT DEFAULT 1,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

-- BookAuthors (Many-to-Many relationship between Books and Authors)
CREATE TABLE BookAuthors (
    book_id INT,
    author_id INT,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id) ON DELETE CASCADE
);

-- Loans Table (One-to-Many: Users -> Loans, Books -> Loans)
CREATE TABLE Loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    book_id INT,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE
);

-- Reservations Table (Users reserve books)
CREATE TABLE Reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    book_id INT,
    reservation_date DATE NOT NULL,
    status ENUM('Pending', 'Fulfilled', 'Cancelled') DEFAULT 'Pending',
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE
);

--------------------------------------------------------
-- INSERT SAMPLE DATA
--------------------------------------------------------

-- Users
INSERT INTO Users (full_name, email, phone, role) VALUES
('Alice Johnson', 'alice@example.com', '0711111111', 'Member'),
('Bob Smith', 'bob@example.com', '0722222222', 'Member'),
('Clara Adams', 'clara@example.com', '0733333333', 'Staff');

-- Library Cards
INSERT INTO LibraryCards (user_id, issue_date, expiry_date) VALUES
(1, '2025-01-01', '2026-01-01'),
(2, '2025-02-01', '2026-02-01'),
(3, '2025-03-01', '2026-03-01');

-- Authors
INSERT INTO Authors (name, nationality) VALUES
('George Orwell', 'British'),
('J.K. Rowling', 'British'),
('Chinua Achebe', 'Nigerian'),
('Mark Twain', 'American');

-- Categories
INSERT INTO Categories (name) VALUES
('Fiction'),
('Science'),
('History'),
('Children');

-- Books
INSERT INTO Books (title, isbn, category_id, publication_year, copies_available) VALUES
('1984', '9780451524935', 1, 1949, 5),
('Harry Potter and the Sorcerer''s Stone', '9780439554930', 4, 1997, 10),
('Things Fall Apart', '9780385474542', 1, 1958, 3),
('Adventures of Huckleberry Finn', '9780486280615', 1, 1884, 2);

-- BookAuthors (linking books with authors)
INSERT INTO BookAuthors (book_id, author_id) VALUES
(1, 1), -- 1984 by George Orwell
(2, 2), -- Harry Potter by J.K. Rowling
(3, 3), -- Things Fall Apart by Chinua Achebe
(4, 4); -- Huckleberry Finn by Mark Twain

-- Loans
INSERT INTO Loans (user_id, book_id, loan_date, due_date, return_date) VALUES
(1, 1, '2025-09-01', '2025-09-15', NULL),
(2, 2, '2025-09-05', '2025-09-19', '2025-09-17');

-- Reservations
INSERT INTO Reservations (user_id, book_id, reservation_date, status) VALUES
(1, 3, '2025-09-10', 'Pending'),
(2, 4, '2025-09-12', 'Fulfilled');

 Example SELECT Queries
1. List all users with their library card details
SELECT u.full_name, u.email, lc.card_id, lc.issue_date, lc.expiry_date
FROM Users u
JOIN LibraryCards lc ON u.user_id = lc.user_id;

2. Show all books with their categories
SELECT b.title, b.isbn, c.name AS category, b.publication_year, b.copies_available
FROM Books b
JOIN Categories c ON b.category_id = c.category_id;

3. Find all authors of each book
SELECT b.title, a.name AS author
FROM Books b
JOIN BookAuthors ba ON b.book_id = ba.book_id
JOIN Authors a ON ba.author_id = a.author_id
ORDER BY b.title;

4. Show all books currently loaned out (not yet returned)
SELECT l.loan_id, u.full_name, b.title, l.loan_date, l.due_date
FROM Loans l
JOIN Users u ON l.user_id = u.user_id
JOIN Books b ON l.book_id = b.book_id
WHERE l.return_date IS NULL;

5. Show all books reserved and their reservation status
SELECT r.reservation_id, u.full_name, b.title, r.reservation_date, r.status
FROM Reservations r
JOIN Users u ON r.user_id = u.user_id
JOIN Books b ON r.book_id = b.book_id;

6. Who borrowed Harry Potter and the Sorcerer’s Stone?
SELECT u.full_name, b.title, l.loan_date, l.due_date, l.return_date
FROM Loans l
JOIN Users u ON l.user_id = u.user_id
JOIN Books b ON l.book_id = b.book_id
WHERE b.title = 'Harry Potter and the Sorcerer''s Stone';

7. Count how many books each user has borrowed
SELECT u.full_name, COUNT(l.loan_id) AS books_borrowed
FROM Users u
LEFT JOIN Loans l ON u.user_id = l.user_id
GROUP BY u.full_name;

8. List categories and how many books are in each
SELECT c.name AS category, COUNT(b.book_id) AS total_books
FROM Categories c
LEFT JOIN Books b ON c.category_id = b.category_id
GROUP BY c.name;


👉 With these queries you can:

Test one-to-one (Users ↔ LibraryCards)

Test one-to-many (Users → Loans, Books → Loans)

Test many-to-many (Books ↔ Authors)

Check aggregates (COUNT, GROUP BY)
