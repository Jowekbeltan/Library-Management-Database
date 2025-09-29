CREATE DATABASE LibraryManagement;
USE LibraryManagement;

CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    role ENUM('Member', 'Staff') DEFAULT 'Member',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE LibraryCards (
    card_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNIQUE,
    issue_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

CREATE TABLE Authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    nationality VARCHAR(50)
);

CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    category_id INT,
    publication_year YEAR,
    copies_available INT DEFAULT 1,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE BookAuthors (
    book_id INT,
    author_id INT,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id) ON DELETE CASCADE
);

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

CREATE TABLE Reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    book_id INT,
    reservation_date DATE NOT NULL,
    status ENUM('Pending', 'Fulfilled', 'Cancelled') DEFAULT 'Pending',
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE
);

INSERT INTO Users (full_name, email, phone, role) VALUES
('Alice Johnson', 'alice@example.com', '0711111111', 'Member'),
('Bob Smith', 'bob@example.com', '0722222222', 'Member'),
('Clara Adams', 'clara@example.com', '0733333333', 'Staff');

INSERT INTO LibraryCards (user_id, issue_date, expiry_date) VALUES
(1, '2025-01-01', '2026-01-01'),
(2, '2025-02-01', '2026-02-01'),
(3, '2025-03-01', '2026-03-01');

INSERT INTO Authors (name, nationality) VALUES
('George Orwell', 'British'),
('J.K. Rowling', 'British'),
('Chinua Achebe', 'Nigerian'),
('Mark Twain', 'American');

INSERT INTO Categories (name) VALUES
('Fiction'),
('Science'),
('History'),
('Children');

INSERT INTO Books (title, isbn, category_id, publication_year, copies_available) VALUES
('1984', '9780451524935', 1, 1949, 5),
('Harry Potter and the Sorcerer''s Stone', '9780439554930', 4, 1997, 10),
('Things Fall Apart', '9780385474542', 1, 1958, 3),
('Adventures of Huckleberry Finn', '9780486280615', 1, 1884, 2);

INSERT INTO BookAuthors (book_id, author_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4);

INSERT INTO Loans (user_id, book_id, loan_date, due_date, return_date) VALUES
(1, 1, '2025-09-01', '2025-09-15', NULL),
(2, 2, '2025-09-05', '2025-09-19', '2025-09-17');

INSERT INTO Reservations (user_id, book_id, reservation_date, status) VALUES
(1, 3, '2025-09-10', 'Pending'),
(2, 4, '2025-09-12', 'Fulfilled');
