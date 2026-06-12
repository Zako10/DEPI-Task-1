IF DB_ID('BookStoreDB') IS NULL
BEGIN
    EXEC('CREATE DATABASE BookStoreDB');
END;
GO

USE BookStoreDB;
GO

IF OBJECT_ID('dbo.GetCustomerPurchases', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetCustomerPurchases;
GO

IF OBJECT_ID('dbo.vw_BookDetails', 'V') IS NOT NULL
    DROP VIEW dbo.vw_BookDetails;
GO

DROP TABLE IF EXISTS dbo.PurchaseItems;
DROP TABLE IF EXISTS dbo.Purchases;
DROP TABLE IF EXISTS dbo.Books;
DROP TABLE IF EXISTS dbo.Customers;
DROP TABLE IF EXISTS dbo.Authors;
DROP TABLE IF EXISTS dbo.Categories;
GO

CREATE TABLE dbo.Authors (
    author_id INT IDENTITY(1,1) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    bio VARCHAR(500) NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.Categories (
    category_id INT IDENTITY(1,1) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(500) NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.Customers (
    customer_id INT IDENTITY(1,1) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(25) NULL,
    city VARCHAR(100) NOT NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.Books (
    book_id INT IDENTITY(1,1) PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    author_id INT NULL,
    category_id INT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL,
    published_year INT NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT CK_Books_Price_Positive CHECK (price > 0),
    CONSTRAINT CK_Books_Stock_NotNegative CHECK (stock_quantity >= 0),
    CONSTRAINT CK_Books_PublishedYear CHECK (published_year IS NULL OR published_year BETWEEN 1000 AND 2100),
    CONSTRAINT FK_Books_Authors FOREIGN KEY (author_id)
        REFERENCES dbo.Authors(author_id)
        ON DELETE SET NULL,
    CONSTRAINT FK_Books_Categories FOREIGN KEY (category_id)
        REFERENCES dbo.Categories(category_id)
        ON DELETE SET NULL
);

CREATE TABLE dbo.Purchases (
    purchase_id INT IDENTITY(1,1) PRIMARY KEY,
    customer_id INT NULL,
    purchase_date DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    customer_name_at_purchase VARCHAR(101) NOT NULL,
    customer_email_at_purchase VARCHAR(255) NOT NULL,
    CONSTRAINT FK_Purchases_Customers FOREIGN KEY (customer_id)
        REFERENCES dbo.Customers(customer_id)
        ON DELETE SET NULL
);

CREATE TABLE dbo.PurchaseItems (
    purchase_item_id INT IDENTITY(1,1) PRIMARY KEY,
    purchase_id INT NOT NULL,
    book_id INT NULL,
    book_title_at_purchase VARCHAR(200) NOT NULL,
    author_name_at_purchase VARCHAR(101) NOT NULL,
    category_name_at_purchase VARCHAR(100) NOT NULL,
    quantity INT NOT NULL,
    unit_price_at_purchase DECIMAL(10,2) NOT NULL,
    line_total AS (quantity * unit_price_at_purchase) PERSISTED,
    CONSTRAINT CK_PurchaseItems_Quantity_Positive CHECK (quantity > 0),
    CONSTRAINT CK_PurchaseItems_UnitPrice_Positive CHECK (unit_price_at_purchase > 0),
    CONSTRAINT FK_PurchaseItems_Purchases FOREIGN KEY (purchase_id)
        REFERENCES dbo.Purchases(purchase_id)
        ON DELETE CASCADE,
    CONSTRAINT FK_PurchaseItems_Books FOREIGN KEY (book_id)
        REFERENCES dbo.Books(book_id)
        ON DELETE SET NULL
);
GO

SET IDENTITY_INSERT dbo.Authors ON;
INSERT INTO dbo.Authors (author_id, first_name, last_name, bio) VALUES
(1, 'George', 'Orwell', 'British novelist and essayist.'),
(2, 'J.K.', 'Rowling', 'British fantasy author.'),
(3, 'Robert', 'Martin', 'Software engineering author.'),
(4, 'James', 'Clear', 'Habits and productivity author.'),
(5, 'Agatha', 'Christie', 'Mystery novelist.'),
(6, 'Yuval Noah', 'Harari', 'Historian and nonfiction author.');
SET IDENTITY_INSERT dbo.Authors OFF;

SET IDENTITY_INSERT dbo.Categories ON;
INSERT INTO dbo.Categories (category_id, category_name, description) VALUES
(1, 'Fiction', 'Novels and literary fiction.'),
(2, 'Fantasy', 'Fantasy and magical worlds.'),
(3, 'Programming', 'Software development and computer science.'),
(4, 'Self-Help', 'Personal growth and productivity.'),
(5, 'Mystery', 'Crime, detective, and suspense books.'),
(6, 'History', 'History and civilization books.');
SET IDENTITY_INSERT dbo.Categories OFF;

SET IDENTITY_INSERT dbo.Customers ON;
INSERT INTO dbo.Customers (customer_id, first_name, last_name, email, phone, city, created_at) VALUES
(1, 'Mona', 'Ali', 'mona.ali@example.com', '01000000001', 'Cairo', '2026-01-02T10:00:00'),
(2, 'Omar', 'Hassan', 'omar.hassan@example.com', '01000000002', 'Cairo', '2026-01-05T10:00:00'),
(3, 'Laila', 'Samir', 'laila.samir@example.com', '01000000003', 'Alexandria', '2026-01-07T10:00:00'),
(4, 'Youssef', 'Khaled', 'youssef.khaled@example.com', '01000000004', 'Giza', '2026-01-08T10:00:00'),
(5, 'Nour', 'Mahmoud', 'nour.mahmoud@example.com', '01000000005', 'Cairo', '2026-01-10T10:00:00'),
(6, 'Salma', 'Adel', 'salma.adel@example.com', '01000000006', 'Mansoura', '2026-01-12T10:00:00');
SET IDENTITY_INSERT dbo.Customers OFF;

SET IDENTITY_INSERT dbo.Books ON;
INSERT INTO dbo.Books (book_id, title, isbn, author_id, category_id, price, stock_quantity, published_year) VALUES
(1, '1984', '9780451524935', 1, 1, 350.00, 8, 1949),
(2, 'Animal Farm', '9780451526342', 1, 1, 220.00, 3, 1945),
(3, 'Harry Potter and the Sorcerer''s Stone', '9780590353427', 2, 2, 450.00, 12, 1997),
(4, 'Harry Potter and the Chamber of Secrets', '9780439064873', 2, 2, 470.00, 5, 1998),
(5, 'Clean Code', '9780132350884', 3, 3, 900.00, 4, 2008),
(6, 'The Clean Coder', '9780137081073', 3, 3, 760.00, 2, 2011),
(7, 'Atomic Habits', '9780735211292', 4, 4, 520.00, 20, 2018),
(8, 'Murder on the Orient Express', '9780062693662', 5, 5, 300.00, 7, 1934),
(9, 'And Then There Were None', '9780062073488', 5, 5, 330.00, 6, 1939),
(10, 'Sapiens', '9780062316097', 6, 6, 680.00, 9, 2011),
(11, 'Homage to Catalonia', '9780156421171', 1, 1, 280.00, 1, 1938),
(12, 'The Casual Vacancy', '9780316228534', 2, 1, 410.00, 10, 2012),
(13, 'Coming Up for Air', '9780141185699', 1, 1, 260.00, 6, 1939),
(14, 'A Clergyman''s Daughter', '9780156186001', 1, 1, 240.00, 6, 1935),
(15, 'Keep the Aspidistra Flying', '9780156468992', 1, 1, 250.00, 6, 1936);
SET IDENTITY_INSERT dbo.Books OFF;

SET IDENTITY_INSERT dbo.Purchases ON;
INSERT INTO dbo.Purchases (purchase_id, customer_id, purchase_date, customer_name_at_purchase, customer_email_at_purchase) VALUES
(1, 1, '2026-01-15T11:10:00', 'Mona Ali', 'mona.ali@example.com'),
(2, 2, '2026-01-20T14:30:00', 'Omar Hassan', 'omar.hassan@example.com'),
(3, 1, '2026-02-04T09:15:00', 'Mona Ali', 'mona.ali@example.com'),
(4, 3, '2026-02-12T16:45:00', 'Laila Samir', 'laila.samir@example.com'),
(5, 4, '2026-03-02T12:00:00', 'Youssef Khaled', 'youssef.khaled@example.com'),
(6, 2, '2026-03-18T18:20:00', 'Omar Hassan', 'omar.hassan@example.com'),
(7, 5, '2026-03-25T13:05:00', 'Nour Mahmoud', 'nour.mahmoud@example.com');
SET IDENTITY_INSERT dbo.Purchases OFF;

SET IDENTITY_INSERT dbo.PurchaseItems ON;
INSERT INTO dbo.PurchaseItems (
    purchase_item_id,
    purchase_id,
    book_id,
    book_title_at_purchase,
    author_name_at_purchase,
    category_name_at_purchase,
    quantity,
    unit_price_at_purchase
) VALUES
(1, 1, 1, '1984', 'George Orwell', 'Fiction', 2, 350.00),
(2, 1, 7, 'Atomic Habits', 'James Clear', 'Self-Help', 1, 520.00),
(3, 2, 3, 'Harry Potter and the Sorcerer''s Stone', 'J.K. Rowling', 'Fantasy', 3, 450.00),
(4, 2, 8, 'Murder on the Orient Express', 'Agatha Christie', 'Mystery', 1, 300.00),
(5, 3, 5, 'Clean Code', 'Robert Martin', 'Programming', 1, 900.00),
(6, 3, 6, 'The Clean Coder', 'Robert Martin', 'Programming', 2, 760.00),
(7, 4, 3, 'Harry Potter and the Sorcerer''s Stone', 'J.K. Rowling', 'Fantasy', 2, 450.00),
(8, 4, 4, 'Harry Potter and the Chamber of Secrets', 'J.K. Rowling', 'Fantasy', 1, 470.00),
(9, 5, 7, 'Atomic Habits', 'James Clear', 'Self-Help', 4, 520.00),
(10, 5, 10, 'Sapiens', 'Yuval Noah Harari', 'History', 1, 680.00),
(11, 6, 2, 'Animal Farm', 'George Orwell', 'Fiction', 5, 220.00),
(12, 6, 1, '1984', 'George Orwell', 'Fiction', 1, 350.00),
(13, 7, 9, 'And Then There Were None', 'Agatha Christie', 'Mystery', 2, 330.00),
(14, 7, 7, 'Atomic Habits', 'James Clear', 'Self-Help', 1, 520.00);
SET IDENTITY_INSERT dbo.PurchaseItems OFF;
GO

SELECT
    book_id,
    title,
    price,
    stock_quantity
FROM dbo.Books
ORDER BY price DESC;

SELECT
    UPPER(b.title) AS book_title_uppercase,
    LOWER(CONCAT(a.first_name, ' ', a.last_name)) AS author_name_lowercase
FROM dbo.Books AS b
LEFT JOIN dbo.Authors AS a
    ON b.author_id = a.author_id;

SELECT
    b.title,
    c.category_name,
    CONCAT(a.first_name, ' ', a.last_name) AS author_name,
    b.price,
    b.stock_quantity
FROM dbo.Books AS b
LEFT JOIN dbo.Categories AS c
    ON b.category_id = c.category_id
LEFT JOIN dbo.Authors AS a
    ON b.author_id = a.author_id
ORDER BY b.title;

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(p.purchase_id) AS purchase_count
FROM dbo.Customers AS c
LEFT JOIN dbo.Purchases AS p
    ON c.customer_id = p.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email
ORDER BY purchase_count DESC, customer_name;

SELECT TOP (5)
    COALESCE(b.title, pi.book_title_at_purchase) AS book_title,
    SUM(pi.quantity) AS total_quantity_sold,
    SUM(pi.line_total) AS total_sales_amount
FROM dbo.PurchaseItems AS pi
LEFT JOIN dbo.Books AS b
    ON pi.book_id = b.book_id
GROUP BY
    COALESCE(b.title, pi.book_title_at_purchase)
ORDER BY total_quantity_sold DESC, total_sales_amount DESC;

SELECT TOP (1) WITH TIES
    city,
    COUNT(*) AS customer_count
FROM dbo.Customers
GROUP BY city
ORDER BY customer_count DESC;

SELECT
    c.category_name,
    COUNT(b.book_id) AS book_count
FROM dbo.Categories AS c
INNER JOIN dbo.Books AS b
    ON c.category_id = b.category_id
GROUP BY c.category_name
HAVING COUNT(b.book_id) > 5
ORDER BY book_count DESC;

SELECT
    book_id,
    title,
    price
FROM dbo.Books
WHERE price > (
    SELECT AVG(price)
    FROM dbo.Books
)
ORDER BY price DESC;

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.city
FROM dbo.Customers AS c
LEFT JOIN dbo.Purchases AS p
    ON c.customer_id = p.customer_id
WHERE p.purchase_id IS NULL
ORDER BY customer_name;

SELECT
    YEAR(p.purchase_date) AS sales_year,
    MONTH(p.purchase_date) AS sales_month,
    DATENAME(MONTH, p.purchase_date) AS month_name,
    SUM(pi.line_total) AS total_revenue
FROM dbo.Purchases AS p
INNER JOIN dbo.PurchaseItems AS pi
    ON p.purchase_id = pi.purchase_id
GROUP BY
    YEAR(p.purchase_date),
    MONTH(p.purchase_date),
    DATENAME(MONTH, p.purchase_date)
ORDER BY sales_year, sales_month;

GO
CREATE VIEW dbo.vw_BookDetails AS
SELECT
    b.book_id,
    b.title AS book_title,
    c.category_name,
    CONCAT(a.first_name, ' ', a.last_name) AS author_name,
    b.price,
    b.stock_quantity
FROM dbo.Books AS b
LEFT JOIN dbo.Categories AS c
    ON b.category_id = c.category_id
LEFT JOIN dbo.Authors AS a
    ON b.author_id = a.author_id;
GO

SELECT *
FROM dbo.vw_BookDetails
ORDER BY book_title;

GO
CREATE PROCEDURE dbo.GetCustomerPurchases
    @CustomerId INT
AS
BEGIN
    SET NOCOUNT ON;

    WITH PurchaseTotals AS (
        SELECT
            p.purchase_id,
            SUM(pi.line_total) AS purchase_total
        FROM dbo.Purchases AS p
        INNER JOIN dbo.PurchaseItems AS pi
            ON p.purchase_id = pi.purchase_id
        WHERE p.customer_id = @CustomerId
        GROUP BY p.purchase_id
    )
    SELECT
        p.purchase_id,
        p.purchase_date,
        p.customer_name_at_purchase,
        p.customer_email_at_purchase,
        pi.book_title_at_purchase,
        pi.author_name_at_purchase,
        pi.category_name_at_purchase,
        pi.quantity,
        pi.unit_price_at_purchase,
        pi.line_total,
        pt.purchase_total
    FROM dbo.Purchases AS p
    INNER JOIN dbo.PurchaseItems AS pi
        ON p.purchase_id = pi.purchase_id
    INNER JOIN PurchaseTotals AS pt
        ON p.purchase_id = pt.purchase_id
    WHERE p.customer_id = @CustomerId
    ORDER BY p.purchase_date, p.purchase_id, pi.purchase_item_id;
END;
GO

EXEC dbo.GetCustomerPurchases @CustomerId = 1;
GO
